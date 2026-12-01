// DEV ONLY: Game.AutodocRespawn() — swaps the car V is driving for a fresh garage copy
// (fully repaired) in the same spot, V back in the driver seat. Ported from
// spike/AutodocSwapSpike.reds (mount-first version); the real swap comes in Task 8.
import Autodoc.*

func AD_Log(msg: String) -> Void {
  AutodocLog.Info("respawn: " + msg);
}

class AD_SwapState {
  let gi: GameInstance;
  let oldID: EntityID;
  let recordID: TweakDBID;
  let vehType: gamedataVehicleType;
  let pos: Vector4;
  let rot: EulerAngles;
  let tries: Int32;
  let found: wref<VehicleObject>;
  let listener: ref<AD_SpawnListener>;
}

// Codeware callback: fires when any entity with this car's record streams into the world.
class AD_SpawnListener {
  let s: wref<AD_SwapState>;
  cb func OnAttached(event: ref<EntityLifecycleEvent>) -> Void {
    let car = event.GetEntity() as VehicleObject;
    if IsDefined(car) && IsDefined(this.s) && car.GetRecordID() == this.s.recordID {
      this.s.found = car;
      AD_Log("  (new car entity ID is " + (car.GetEntityID() == this.s.oldID ? "the SAME" : "DIFFERENT") + ")");
      GameInstance.GetCallbackSystem().UnregisterCallback(n"Entity/Attached", this);
    }
  }
}

func AD_Delay(gi: GameInstance, callback: ref<DelayCallback>, seconds: Float) -> Void {
  GameInstance.GetDelaySystem(gi).DelayCallback(callback, seconds, false);
}

func AD_FindPlayerCar(s: ref<AD_SwapState>) -> wref<VehicleObject> {
  if IsDefined(s.found) { return s.found; }
  let e = GameInstance.FindEntityByID(s.gi, s.oldID) as VehicleObject;
  if IsDefined(e) && e.GetRecordID() == s.recordID {
    return e;
  }
  return null;
}

public static exec func AutodocRespawn(gi: GameInstance) -> Void {
  let player = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }

  let s = new AD_SwapState();
  s.gi = gi;
  s.oldID = vehicle.GetEntityID();
  s.recordID = vehicle.GetRecordID();
  s.vehType = vehicle.GetVehicleType();
  s.pos = vehicle.GetWorldPosition();
  s.rot = Quaternion.ToEulerAngles(vehicle.GetWorldOrientation());

  if !GameInstance.GetVehicleSystem(gi).IsVehiclePlayerUnlocked(s.recordID) {
    AD_Log("This car is not in V's garage (stolen/quest car?) — swap impossible. Test with an owned car.");
    return;
  }
  AD_Log("Step 1/5: saved car " + TDBID.ToStringDEBUG(s.recordID) + " at " + ToString(s.pos) + ". Getting V out.");

  // Step 1: get V out instantly and stand them 4 m to the side.
  let info = GameInstance.GetMountingFacility(gi).GetMountingInfoSingleWithObjects(player);
  let unmount = new UnmountingRequest();
  unmount.lowLevelMountingInfo = info;
  unmount.mountData = new MountEventData();
  unmount.mountData.isInstant = true;
  GameInstance.GetMountingFacility(gi).Unmount(unmount);
  let side = vehicle.GetWorldRight();
  let standPos = new Vector4(s.pos.X - side.X * 4.0, s.pos.Y - side.Y * 4.0, s.pos.Z + 0.5, 1.0);
  GameInstance.GetTeleportationFacility(gi).Teleport(player, standPos, s.rot);

  let next = new AD_SwapDespawn();
  next.s = s;
  AD_Delay(gi, next, 0.5);
}

class AD_SwapDespawn extends DelayCallback {
  let s: ref<AD_SwapState>;
  func Call() -> Void {
    AD_Log("Step 2/5: removing the wreck.");
    GameInstance.GetVehicleSystem(this.s.gi).DespawnPlayerVehicle(Cast<GarageVehicleID>(this.s.recordID));
    let next = new AD_SwapSpawn();
    next.s = this.s;
    AD_Delay(this.s.gi, next, 1.0);
  }
}

class AD_SwapSpawn extends DelayCallback {
  let s: ref<AD_SwapState>;
  func Call() -> Void {
    let vs = GameInstance.GetVehicleSystem(this.s.gi);
    let onCooldown = vs.IsPlayerVehicleOnCooldown(this.s.vehType, this.s.recordID);
    this.s.listener = new AD_SpawnListener();
    this.s.listener.s = this.s;
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Entity/Attached", this.s.listener, n"OnAttached")
      .AddTarget(EntityTarget.RecordID(this.s.recordID));
    let ok = vs.SpawnPlayerVehicle(this.s.vehType, this.s.recordID, false);
    AD_Log("Step 3/5: spawn fresh copy -> " + ToString(ok) + " (cooldown was " + ToString(onCooldown) + ")");
    let next = new AD_SwapWaitForCar();
    next.s = this.s;
    AD_Delay(this.s.gi, next, 0.25);
  }
}

class AD_SwapWaitForCar extends DelayCallback {
  let s: ref<AD_SwapState>;
  func Call() -> Void {
    let car = AD_FindPlayerCar(this.s);
    if !IsDefined(car) {
      this.s.tries += 1;
      if this.s.tries > 60 {
        AD_Log("Step 4/5 FAILED: the fresh car never showed up within 15 s.");
        return;
      }
      let again = new AD_SwapWaitForCar();
      again.s = this.s;
      AD_Delay(this.s.gi, again, 0.25);
      return;
    }
    AD_Log("Step 4/5: fresh car found after " + ToString(this.s.tries) + " checks, " + AD_Dist(car, this.s.pos) + " m from the bay. Letting it settle 1 s, then putting V in FIRST.");
    let next = new AD_SwapMount();
    next.s = this.s;
    AD_Delay(this.s.gi, next, 1.0);
  }
}

// Horizontal distance only: a lifted car drops back to the floor, height doesn't matter.
func AD_Dist(car: wref<VehicleObject>, target: Vector4) -> String {
  return FloatToStringPrec(Vector4.Distance2D(car.GetWorldPosition(), target), 1);
}

func AD_CarState(car: wref<VehicleObject>) -> String {
  return "parked=" + ToString(car.IsVehicleParked())
    + " traffic=" + ToString(car.IsInTrafficPhysicsState())
    + " aiCommand=" + ToString(car.IsExecutingAnyCommand())
    + " speed=" + FloatToStringPrec(Vector4.Length(car.GetLinearVelocity()), 1);
}

// Lift like vanilla does (+0.25 m), then more if refused: attempts 1-3 +0.25, 4-6 +0.5, 7-10 +1.0.
func AD_Lift(attempt: Int32) -> Float {
  if attempt <= 3 { return 0.25; }
  if attempt <= 6 { return 0.5; }
  return 1.0;
}

// Teleport, then check 0.5 s later whether it stuck. Retry up to 10 times, then fallback.
class AD_SwapPlace extends DelayCallback {
  let s: ref<AD_SwapState>;
  let attempt: Int32;
  func Call() -> Void {
    let car = AD_FindPlayerCar(this.s);
    if !IsDefined(car) { AD_Log("Step 4/5 FAILED: car vanished."); return; }
    let dist = Vector4.Distance2D(car.GetWorldPosition(), this.s.pos);
    if this.attempt > 0 && dist < 2.0 {
      AD_Log("Step 5/5 DONE: car + V moved to the bay after " + ToString(this.attempt) + " attempt(s) (lift " + FloatToStringPrec(AD_Lift(this.attempt), 2) + " m): " + AD_Dist(car, this.s.pos) + " m from bay. Check: same spot? whole car? V driving?");
      // The fresh car drives toward V before it is placed and can pick up dents on
      // the way (seen 2026-12-02): finish with an in-place repair.
      AutodocInPlaceRepair.Apply(this.s.gi, car);
      AD_Log("  in-place repair applied to the fresh car.");
      let late = new AD_SwapLateCheck();
      late.s = this.s;
      AD_Delay(this.s.gi, late, 3.0);
      return;
    }
    if this.attempt >= 10 {
      AD_Log("Step 5/5 FALLBACK: teleport refused 10 times even with V inside, car " + AD_Dist(car, this.s.pos) + " m away [" + AD_CarState(car) + "]. V stays in the car where it is.");
      AutodocInPlaceRepair.Apply(this.s.gi, car);
      return;
    }
    if this.attempt > 0 {
      AD_Log("  attempt " + ToString(this.attempt) + " (lift " + FloatToStringPrec(AD_Lift(this.attempt), 2) + " m) did not stick: " + AD_Dist(car, this.s.pos) + " m away [" + AD_CarState(car) + "]");
    }
    let target = this.s.pos;
    target.Z += AD_Lift(this.attempt + 1);
    car.PhysicsWakeUp();
    GameInstance.GetTeleportationFacility(this.s.gi).Teleport(car, target, this.s.rot);
    let again = new AD_SwapPlace();
    again.s = this.s;
    again.attempt = this.attempt + 1;
    AD_Delay(this.s.gi, again, 0.5);
  }
}

class AD_SwapMount extends DelayCallback {
  let s: ref<AD_SwapState>;
  func Call() -> Void {
    let car = AD_FindPlayerCar(this.s);
    if !IsDefined(car) {
      AD_Log("Step 4/5 FAILED: car vanished before V could get in.");
      return;
    }
    let player = GameInstance.GetPlayerSystem(this.s.gi).GetLocalPlayerMainGameObject();
    let req = new MountingRequest();
    let info: MountingInfo;
    info.childId = player.GetEntityID();
    info.parentId = car.GetEntityID();
    info.slotId.id = n"seat_front_left";
    req.lowLevelMountingInfo = info;
    req.mountData = new MountEventData();
    req.mountData.isInstant = true;
    GameInstance.GetMountingFacility(this.s.gi).Mount(req);
    AD_Log("Step 4/5: V put in the driver's seat (car still " + AD_Dist(car, this.s.pos) + " m away). Waiting 0.5 s, then moving car + V to the bay.");
    let place = new AD_SwapPlace();
    place.s = this.s;
    AD_Delay(this.s.gi, place, 0.5);
  }
}

class AD_SwapLateCheck extends DelayCallback {
  let s: ref<AD_SwapState>;
  func Call() -> Void {
    let car = AD_FindPlayerCar(this.s);
    if IsDefined(car) {
      AD_Log("3 s later: car is " + AD_Dist(car, this.s.pos) + " m from bay.");
    }
  }
}
