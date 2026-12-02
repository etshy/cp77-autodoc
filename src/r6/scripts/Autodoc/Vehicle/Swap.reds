module Autodoc

public enum EAutodocSwapResult {
  InBay = 0,    // fresh car in the bay, V driving
  Fallback = 1, // fresh car never accepted the teleport: V drives it where it spawned
  Failed = 2    // fresh car never appeared: V on foot by the bay, car still in V's garage
}

public abstract class AutodocSwapListener {
  public func OnSwapFinished(result: EAutodocSwapResult, vehicle: wref<VehicleObject>) -> Void {}
}

// Replaces V's car with a fresh garage copy (every part, every tyre) in the same
// spot, V back in the driver's seat. Mount-first order: a car V drives is never
// in traffic physics, so the teleport to the bay sticks (spec "Swap recipe").
// One instance per swap; every step re-checks the car after its delay.
public class AutodocSwap {
  private let gi: GameInstance;
  private let recordID: TweakDBID;
  private let vehType: gamedataVehicleType;
  private let target: Vector4;
  private let rot: EulerAngles;
  private let listener: ref<AutodocSwapListener>;
  private let watch: ref<AutodocSwapSpawnWatch>;
  private let found: wref<VehicleObject>;
  private let generation: Int32;
  private let waitTicks: Int32;
  private let attempt: Int32;
  private let turnTries: Int32;
  private let confirmed: Bool;
  private let finished: Bool;

  // Lift like vanilla (+0.25 m), more when refused: attempts 1-3, 4-6, 7-10.
  public static func Lift(attempt: Int32) -> Float {
    if attempt <= 3 { return 0.25; }
    if attempt <= 6 { return 0.5; }
    return 1.0;
  }

  public static func MaxPlaceAttempts() -> Int32 {
    return 10;
  }

  // 60 checks of 0.25 s = 15 s for the fresh car to stream in.
  public static func MaxWaitTicks() -> Int32 {
    return 60;
  }

  // Placed when within 2 m horizontally (a lifted car drops back, height is
  // ignored) and facing the bay's way within 3 degrees.
  public static func IsPlaced(carPos: Vector4, target: Vector4) -> Bool {
    return Vector4.Distance2D(carPos, target) < 2.0;
  }

  // More than 1.5 m below the bay = fell through the floor (2D distance can't see it).
  public static func HasFallen(carZ: Float, targetZ: Float) -> Bool {
    return carZ < targetZ - 1.5;
  }

  public static func IsAligned(carYaw: Float, targetYaw: Float) -> Bool {
    return AutodocSwap.YawDiff(carYaw, targetYaw) < 3.0;
  }

  // Smallest angle between two headings, 0-180 degrees.
  public static func YawDiff(a: Float, b: Float) -> Float {
    let d = AbsF(a - b);
    while d >= 360.0 {
      d -= 360.0;
    }
    return d > 180.0 ? 360.0 - d : d;
  }

  public static func ResultName(result: EAutodocSwapResult) -> String {
    switch result {
      case EAutodocSwapResult.InBay: return "InBay";
      case EAutodocSwapResult.Fallback: return "Fallback";
      default: return "Failed";
    }
  }

  // null = refused up front (not V's car, or the game would refuse to call it).
  public static func Start(gi: GameInstance, vehicle: wref<VehicleObject>, target: Vector4, yaw: Float,
                           listener: ref<AutodocSwapListener>) -> ref<AutodocSwap> {
    let player = GetPlayer(gi);
    if !IsDefined(vehicle) || !IsDefined(player) || !AutodocEligibility.IsOwned(gi, vehicle) {
      AutodocLog.Info("swap refused: not V's car");
      return null;
    }
    if !AutodocSwap.EnsureOwned(gi, vehicle.GetRecordID()) {
      AutodocLog.Info("swap refused: could not put the car back in V's garage");
      return null;
    }
    if AutodocEligibility.IsSummonUnavailable(gi, player, vehicle) {
      AutodocLog.Info("swap refused: the game won't call this car right now");
      return null;
    }
    let swap = new AutodocSwap();
    swap.gi = gi;
    swap.recordID = vehicle.GetRecordID();
    swap.vehType = vehicle.GetVehicleType();
    swap.target = target;
    swap.rot.Yaw = yaw;
    swap.listener = listener;
    swap.Begin(vehicle);
    return swap;
  }

  // Persistence mods take parked cars out of V's garage list. Hand the car back
  // the way picking it in the vehicle menu would.
  public static func EnsureOwned(gi: GameInstance, recordID: TweakDBID) -> Bool {
    let vs = GameInstance.GetVehicleSystem(gi);
    if vs.IsVehiclePlayerUnlocked(recordID) {
      return true;
    }
    if AutodocReleaseFromPersistence(gi, recordID) {
      AutodocLog.Debug("swap: car handed back by Improved Vehicle Persistence");
    } else {
      vs.EnablePlayerVehicleID(recordID, true, false);
    }
    return vs.IsVehiclePlayerUnlocked(recordID);
  }

  // Stops all pending steps (session end, load, death). Whatever V is doing stays.
  public func Cancel() -> Void {
    if this.finished {
      return;
    }
    this.finished = true;
    this.generation += 1;
    this.StopWatching();
    AutodocLog.Info("swap cancelled");
  }

  public func IsFinished() -> Bool {
    return this.finished;
  }

  // Step 1: V out instantly. V stays where the game puts them on exit: no extra
  // teleport (a spot beside the car can be inside a wall in an enclosed bay).
  private func Begin(vehicle: wref<VehicleObject>) -> Void {
    let player = GetPlayer(this.gi);
    let mounting = GameInstance.GetMountingFacility(this.gi);
    let unmount = new UnmountingRequest();
    unmount.lowLevelMountingInfo = mounting.GetMountingInfoSingleWithObjects(player);
    unmount.mountData = new MountEventData();
    unmount.mountData.isInstant = true;
    mounting.Unmount(unmount);
    AutodocLog.Debug("swap: V out of " + TDBID.ToStringDEBUG(this.recordID));
    this.Next(n"Despawn", 0.5);
  }

  private func Next(step: CName, seconds: Float) -> Void {
    let tick = new AutodocSwapTick();
    tick.swap = this;
    tick.generation = this.generation;
    tick.step = step;
    GameInstance.GetDelaySystem(this.gi).DelayCallback(tick, seconds, false);
  }

  public func Run(generation: Int32, step: CName) -> Void {
    if this.finished || generation != this.generation {
      return;
    }
    switch step {
      case n"Despawn": this.Despawn(); break;
      case n"Spawn": this.Spawn(); break;
      case n"Wait": this.Wait(); break;
      case n"Mount": this.Mount(); break;
      case n"Place": this.Place(); break;
      default: break;
    }
  }

  // Step 2: the damaged car goes back to the garage.
  private func Despawn() -> Void {
    GameInstance.GetVehicleSystem(this.gi).DespawnPlayerVehicle(Cast<GarageVehicleID>(this.recordID));
    this.Next(n"Spawn", 1.0);
  }

  // Step 3: call a fresh copy and catch it as it streams in (it gets a new EntityID).
  private func Spawn() -> Void {
    this.watch = new AutodocSwapSpawnWatch();
    this.watch.swap = this;
    this.watch.recordID = this.recordID;
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this.watch, n"OnAttached")
      .AddTarget(EntityTarget.RecordID(this.recordID));
    // Returns false even when the car does come: the wait below decides.
    GameInstance.GetVehicleSystem(this.gi).SpawnPlayerVehicle(this.vehType, this.recordID, false);
    this.Next(n"Wait", 0.25);
  }

  public func OnFreshCar(car: wref<VehicleObject>) -> Void {
    this.found = car;
    this.StopWatching();
  }

  private func StopWatching() -> Void {
    if IsDefined(this.watch) {
      GameInstance.GetCallbackSystem().UnregisterCallback(n"Entity/Attached", this.watch);
      this.watch = null;
    }
  }

  private func Wait() -> Void {
    if IsDefined(this.found) {
      this.Next(n"Mount", 1.0); // let it settle before V gets in
      return;
    }
    this.waitTicks += 1;
    if this.waitTicks > AutodocSwap.MaxWaitTicks() {
      AutodocLog.Info("swap failed: the fresh car never showed up");
      this.Finish(EAutodocSwapResult.Failed, null);
      return;
    }
    this.Next(n"Wait", 0.25);
  }

  // Step 4: V into the driver's seat first (cars and bikes share the slot name).
  private func Mount() -> Void {
    let car = this.found;
    if !IsDefined(car) {
      AutodocLog.Info("swap failed: the fresh car vanished before V got in");
      this.Finish(EAutodocSwapResult.Failed, null);
      return;
    }
    let request = new MountingRequest();
    let info: MountingInfo;
    info.childId = GetPlayer(this.gi).GetEntityID();
    info.parentId = car.GetEntityID();
    info.slotId = VehicleComponent.GetDriverSlotID();
    request.lowLevelMountingInfo = info;
    request.mountData = new MountEventData();
    request.mountData.isInstant = true;
    GameInstance.GetMountingFacility(this.gi).Mount(request);
    this.Next(n"Place", 1.0); // let the mount finish before the car moves
  }

  // Step 5: car + V to the bay; check 0.5 s later whether it stuck, retry lifted.
  private func Place() -> Void {
    let car = this.found;
    if !IsDefined(car) {
      AutodocLog.Info("swap failed: the fresh car vanished");
      this.Finish(EAutodocSwapResult.Failed, null);
      return;
    }
    // GetWorldYaw(): converting GetWorldOrientation() read 0 for every vehicle.
    let carYaw = car.GetWorldYaw();
    let pos = car.GetWorldPosition();
    let dist = Vector4.Distance2D(pos, this.target);
    let fallen = AutodocSwap.HasFallen(pos.Z, this.target.Z);
    AutodocLog.Info("swap: attempt " + IntToString(this.attempt) + " car " + FloatToStringPrec(dist, 1) + " m away, "
      + FloatToStringPrec(pos.Z - this.target.Z, 1) + " m height, yaw " + FloatToStringPrec(carYaw, 1)
      + " (bay " + FloatToStringPrec(this.rot.Yaw, 1) + ")" + (this.confirmed ? " [re-check]" : ""));
    // Success is the position (and not fallen through the floor), confirmed again
    // 1 s later. A wrong heading gets one more try, never a loop.
    if this.attempt > 0 && AutodocSwap.IsPlaced(pos, this.target) && !fallen {
      if !AutodocSwap.IsAligned(carYaw, this.rot.Yaw) && this.turnTries < 1 {
        this.turnTries += 1;
        this.confirmed = false;
        let again = this.target;
        again.Z += AutodocSwap.Lift(1);
        GameInstance.GetTeleportationFacility(this.gi).Teleport(car, again, this.rot);
        this.Next(n"Place", 0.5);
        return;
      }
      if !this.confirmed {
        this.confirmed = true;
        this.Next(n"Place", 1.0);
        return;
      }
      this.Finish(EAutodocSwapResult.InBay, car);
      return;
    }
    if fallen {
      AutodocLog.Info("swap: car fell below the bay, placing it again");
    }
    this.confirmed = false;
    if this.attempt >= AutodocSwap.MaxPlaceAttempts() {
      AutodocLog.Info("swap fallback: teleport refused " + IntToString(this.attempt) + " times, V keeps the car where it is");
      this.Finish(EAutodocSwapResult.Fallback, car);
      return;
    }
    this.attempt += 1;
    let lifted = this.target;
    lifted.Z += AutodocSwap.Lift(this.attempt);
    car.PhysicsWakeUp();
    GameInstance.GetTeleportationFacility(this.gi).Teleport(car, lifted, this.rot);
    this.Next(n"Place", 0.5);
  }

  private func Finish(result: EAutodocSwapResult, car: wref<VehicleObject>) -> Void {
    this.finished = true;
    this.generation += 1;
    this.StopWatching();
    // The fresh car drives toward V before it is placed and can pick up dents.
    if IsDefined(car) {
      AutodocInPlaceRepair.Apply(this.gi, car);
    }
    AutodocLog.Info("swap finished: " + AutodocSwap.ResultName(result));
    if IsDefined(this.listener) {
      this.listener.OnSwapFinished(result, car);
    }
  }
}

public class AutodocSwapTick extends DelayCallback {
  public let swap: ref<AutodocSwap>;
  public let generation: Int32;
  public let step: CName;

  public func Call() -> Void {
    this.swap.Run(this.generation, this.step);
  }
}

// Codeware callback: any entity with this car's record streaming into the world.
public class AutodocSwapSpawnWatch {
  public let swap: wref<AutodocSwap>;
  public let recordID: TweakDBID;

  protected cb func OnAttached(event: ref<EntityLifecycleEvent>) -> Void {
    let car = event.GetEntity() as VehicleObject;
    if IsDefined(car) && IsDefined(this.swap) && car.GetRecordID() == this.recordID {
      this.swap.OnFreshCar(car);
    }
  }
}
