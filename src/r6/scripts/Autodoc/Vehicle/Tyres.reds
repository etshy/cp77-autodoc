module Autodoc

// Keeps in-place tyre repairs. The game restores a flat on its own: after a reload
// (even after ForcePersistentStateChanged) and when the car streams back in after
// V walks away (verified 2026-12-01/02; flatTireIndex really returns, not just the
// mesh). Autodoc remembers cars whose tyres it fixed and fixes them again on load,
// on entering, and whenever the game restores a flat — until a real puncture.
public abstract class AutodocTyres {
  // A tyre break within this many seconds of a hit on the car is a real puncture.
  public static func HitWindowSeconds() -> Float {
    return 1.0;
  }

  // The game also restores an old flat on its own (on load, or when the car streams
  // back in after V walks away) and sends the same break event, with no hit.
  public static func IsRealPuncture(lastHitAt: Float, now: Float) -> Bool {
    return lastHitAt > 0.0 && now - lastHitAt <= AutodocTyres.HitWindowSeconds();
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
public let autodocLastHitAt: Float;

// Re-fixes a flat the game restored by itself, a frame later.
public class AutodocTyreRefix extends DelayCallback {
  public let vehicle: wref<VehicleObject>;

  public func Call() -> Void {
    if IsDefined(this.vehicle) && AutodocTyres.FixAll(this.vehicle) {
      AutodocLog.Info("tyres: game restored a flat, re-fixed on " + TDBID.ToStringDEBUG(this.vehicle.GetRecordID()));
    }
  }
}

@wrapMethod(VehicleObject)
protected cb func OnDamageReceived(evt: ref<gameDamageReceivedEvent>) -> Bool {
  let component = this.GetVehicleComponent();
  if IsDefined(component) {
    component.autodocLastHitAt = AutodocTyres.Now(this.GetGame());
  }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponent)
protected cb func OnGridDestruction(evt: ref<VehicleGridDestructionEvent>) -> Bool {
  this.autodocLastHitAt = AutodocTyres.Now(this.GetVehicle().GetGame());
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponent)
private final func OnGameAttach() -> Void {
  wrappedMethod();
  let vehicle = this.GetVehicle();
  if !IsDefined(vehicle) || !vehicle.IsPlayerVehicle() {
    return;
  }
  let gi = vehicle.GetGame();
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
    let system = AutodocSystem.Get(gi);
    if IsDefined(system) && system.AreTyresRepaired(vehicle.GetRecordID()) {
      if AutodocTyres.IsRealPuncture(this.autodocLastHitAt, AutodocTyres.Now(gi)) {
        system.ClearTyresRepaired(vehicle.GetRecordID());
        AutodocLog.Info("tyres: real puncture, stop re-applying on " + TDBID.ToStringDEBUG(vehicle.GetRecordID()));
      } else {
        let refix = new AutodocTyreRefix();
        refix.vehicle = vehicle;
        GameInstance.GetDelaySystem(gi).DelayCallback(refix, 0.1, false);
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
