module Autodoc

// Keeps in-place tyre repairs across save/load. The game restores a flat tyre when
// the car loads (verified 2026-12-01: fixed for the session, flat again after a
// reload, even after ForcePersistentStateChanged). So when a car Autodoc repaired
// loads in, its tyres are fixed again — until a tyre is really punctured.
public abstract class AutodocTyres {
  // Break events within this many seconds of the car loading are the game
  // restoring old damage, not a new puncture.
  public static func LoadGraceSeconds() -> Float {
    return 5.0;
  }

  public static func IsRealPuncture(attachedAt: Float, now: Float) -> Bool {
    return now - attachedAt > AutodocTyres.LoadGraceSeconds();
  }

  public static func Now(gi: GameInstance) -> Float {
    return EngineTime.ToFloat(GameInstance.GetSimTime(gi));
  }

  public static func FixAll(vehicle: wref<VehicleObject>) -> Bool {
    let wheels = vehicle as WheeledObject;
    if !IsDefined(wheels) || wheels.GetFlatTireIndex() == -1 {
      return false;
    }
    let t = 0u;
    while t < 4u {
      wheels.ToggleBrokenTire(t, false);
      t += 1u;
    }
    return true;
  }
}

// Re-applies the tyre fix a moment after load (the flat may be restored late).
public class AutodocTyreReapply extends DelayCallback {
  public let vehicle: wref<VehicleObject>;
  public let attempt: Int32;

  public func Call() -> Void {
    if !IsDefined(this.vehicle) {
      return;
    }
    if AutodocTyres.FixAll(this.vehicle) {
      AutodocLog.Info("tyres: re-applied repair on " + TDBID.ToStringDEBUG(this.vehicle.GetRecordID()));
    }
    if this.attempt < 3 {
      let next = new AutodocTyreReapply();
      next.vehicle = this.vehicle;
      next.attempt = this.attempt + 1;
      GameInstance.GetDelaySystem(this.vehicle.GetGame()).DelayCallback(next, 1.5, false);
    }
  }
}

@addField(VehicleComponent)
public let autodocAttachedAt: Float;

@wrapMethod(VehicleComponent)
private final func OnGameAttach() -> Void {
  wrappedMethod();
  let vehicle = this.GetVehicle();
  if !IsDefined(vehicle) || !vehicle.IsPlayerVehicle() {
    return;
  }
  let gi = vehicle.GetGame();
  this.autodocAttachedAt = AutodocTyres.Now(gi);
  let system = AutodocSystem.Get(gi);
  if IsDefined(system) && system.AreTyresRepaired(vehicle.GetRecordID()) {
    let reapply = new AutodocTyreReapply();
    reapply.vehicle = vehicle;
    reapply.attempt = 1;
    GameInstance.GetDelaySystem(gi).DelayCallback(reapply, 1.0, false);
  }
}

@wrapMethod(VehicleComponent)
protected cb func OnToggleBrokenTireEvent(evt: ref<VehicleToggleBrokenTireEvent>) -> Bool {
  let result = wrappedMethod(evt);
  let vehicle = this.GetVehicle();
  if evt.toggle && IsDefined(vehicle) && vehicle.IsPlayerVehicle() {
    let gi = vehicle.GetGame();
    if AutodocTyres.IsRealPuncture(this.autodocAttachedAt, AutodocTyres.Now(gi)) {
      let system = AutodocSystem.Get(gi);
      if IsDefined(system) && system.AreTyresRepaired(vehicle.GetRecordID()) {
        system.ClearTyresRepaired(vehicle.GetRecordID());
        AutodocLog.Info("tyres: real puncture, stop re-applying on " + TDBID.ToStringDEBUG(vehicle.GetRecordID()));
      }
    }
  }
  return result;
}

// Also re-apply when V gets into a car Autodoc repaired (the flat can come back
// just from walking away, without any load; seen 2026-12-01).
@wrapMethod(VehicleComponent)
protected cb func OnVehicleFinishedMountingEvent(evt: ref<VehicleFinishedMountingEvent>) -> Bool {
  let result = wrappedMethod(evt);
  let vehicle = this.GetVehicle();
  if evt.isMounting && IsDefined(vehicle) && vehicle.IsPlayerVehicle() && vehicle.IsPlayerMounted() {
    let system = AutodocSystem.Get(vehicle.GetGame());
    if IsDefined(system) && system.AreTyresRepaired(vehicle.GetRecordID()) && AutodocTyres.FixAll(vehicle) {
      AutodocLog.Info("tyres: re-applied repair on entering " + TDBID.ToStringDEBUG(vehicle.GetRecordID()));
    }
  }
  return result;
}
