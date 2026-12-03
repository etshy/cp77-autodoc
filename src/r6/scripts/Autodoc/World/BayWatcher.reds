module Autodoc

// Checks every 0.5 s, only while V drives one of V's cars, whether V has stopped
// in a bay and may be offered a repair. No per-frame work.
public class AutodocBayWatcher {
  private let gi: GameInstance;
  private let vehicle: wref<VehicleObject>;
  private let running: Bool;
  private let generation: Int32;
  private let bayIndex: Int32; // -1 when not in a bay (set in Start/Stop)
  private let goodTicks: Int32;
  private let badTicks: Int32;
  private let ready: Bool;
  private let lastIndex: Int32; // bay and block last logged, to log changes only
  private let lastBlock: EAutodocBlock;

  public static func TickSeconds() -> Float {
    return 0.5;
  }

  // 1 s of continuous eligibility before the prompt (ticks of 0.5 s).
  public static func TicksToReady() -> Int32 {
    return 2;
  }

  // Once ready, 1 s of continuous ineligibility before the offer is withdrawn.
  public static func TicksToLose() -> Int32 {
    return 2;
  }

  public func Start(gi: GameInstance, vehicle: wref<VehicleObject>) -> Void {
    this.Stop("restart");
    this.gi = gi;
    this.vehicle = vehicle;
    this.bayIndex = -1;
    this.lastIndex = -1;
    this.running = true;
    this.generation += 1;
    this.Schedule();
    AutodocLog.Debug("watcher started");
  }

  public func Stop(reason: String) -> Void {
    if this.running {
      AutodocLog.Debug("watcher stopped: " + reason);
    }
    if this.ready {
      this.Lose();
    }
    this.running = false;
    this.generation += 1; // pending ticks from an older run see a stale generation and stop
    this.vehicle = null;
    this.bayIndex = -1;
    this.goodTicks = 0;
    this.badTicks = 0;
  }

  public func IsRunning() -> Bool {
    return this.running;
  }

  private func Schedule() -> Void {
    let tick = new AutodocBayWatcherTick();
    tick.watcher = this;
    tick.generation = this.generation;
    GameInstance.GetDelaySystem(this.gi).DelayCallback(tick, AutodocBayWatcher.TickSeconds(), false);
  }

  public func Tick(generation: Int32) -> Void {
    if !this.running || generation != this.generation {
      return;
    }
    let system = AutodocSystem.Get(this.gi);
    let player = GetPlayer(this.gi);
    if !IsDefined(system) || !IsDefined(player) {
      this.Stop("no game system or player");
      return;
    }
    if !IsDefined(this.vehicle) {
      this.Stop("car gone");
      return;
    }
    if !this.vehicle.IsPlayerMounted() {
      this.Stop("V not in the car");
      return;
    }
    let index = AutodocBays.FindAt(system.GetBays(), this.vehicle.GetWorldPosition());
    if !this.ready {
      system.OnDrivingElsewhere(index);
    }
    // Once the offer is up, a car still rocking on its suspension counts as stopped.
    let maxSpeed = this.ready ? AutodocEligibility.MaxSettledSpeed() : AutodocEligibility.MaxStoppedSpeed();
    let block = index >= 0 ? AutodocEligibility.Evaluate(this.gi, player, this.vehicle, maxSpeed) : EAutodocBlock.NotDriver;
    if index >= 0 && (index != this.lastIndex || !Equals(block, this.lastBlock)) {
      AutodocLog.Debug("in bay " + IntToString(index) + ": " + AutodocEligibility.BlockName(block)
        + ", with V:" + AutodocEligibility.DescribeSeats(this.gi, this.vehicle)
        + ", " + AutodocEligibility.DescribeScene(this.gi, this.vehicle));
    }
    this.lastIndex = index;
    this.lastBlock = block;
    if index < 0 || !Equals(block, EAutodocBlock.None) || (this.ready && index != this.bayIndex) {
      // Once ready, a car settling or rocking on the bay edge must stay bad for
      // 1 s before the offer goes away, or the prompt would flicker.
      if this.ready {
        this.badTicks += 1;
        if this.badTicks < AutodocBayWatcher.TicksToLose() {
          this.Schedule();
          return;
        }
        this.Lose();
      }
      this.badTicks = 0;
      this.goodTicks = 0;
      this.bayIndex = index;
    } else {
      this.badTicks = 0;
      this.bayIndex = index;
      this.goodTicks += 1;
      if !this.ready && this.goodTicks >= AutodocBayWatcher.TicksToReady() {
        this.ready = true;
        system.OnBayReady(index, this.vehicle);
      }
    }
    this.Schedule();
  }

  // One line for bug reports (Game.AutodocStatus()).
  public func Describe() -> String {
    let car = IsDefined(this.vehicle) ? TDBID.ToStringDEBUG(this.vehicle.GetRecordID()) : "none";
    return "watcher " + (this.running ? "running" : "stopped") + ", car " + car + ", bay " + IntToString(this.bayIndex)
      + ", last block " + AutodocEligibility.BlockName(this.lastBlock) + ", ready " + (this.ready ? "yes" : "no");
  }

  private func Lose() -> Void {
    this.ready = false;
    let system = AutodocSystem.Get(this.gi);
    if IsDefined(system) {
      system.OnBayLost();
    }
  }
}

public class AutodocBayWatcherTick extends DelayCallback {
  public let watcher: wref<AutodocBayWatcher>;
  public let generation: Int32;

  public func Call() -> Void {
    if IsDefined(this.watcher) {
      this.watcher.Tick(this.generation);
    }
  }
}

// Start watching when V gets into the driver seat of V's car; stop on leaving.
@wrapMethod(VehicleComponent)
protected cb func OnVehicleFinishedMountingEvent(evt: ref<VehicleFinishedMountingEvent>) -> Bool {
  let result = wrappedMethod(evt);
  let vehicle = this.GetVehicle();
  if !IsDefined(vehicle) {
    return result;
  }
  let gi = vehicle.GetGame();
  let system = AutodocSystem.Get(gi);
  if !IsDefined(system) {
    return result;
  }
  if evt.isMounting {
    if vehicle.IsPlayerMounted() && vehicle.IsPlayerDriver() && AutodocEligibility.IsOwned(gi, vehicle) {
      system.StartWatching(vehicle);
    }
  } else {
    // The event also fires when a passenger gets out: only V leaving stops the watch.
    if IsDefined(evt.character as PlayerPuppet) {
      system.StopWatching("V got out");
    }
  }
  return result;
}
