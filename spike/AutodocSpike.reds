// AUTODOC SPIKE — THROWAWAY TEST, NOT THE REAL MOD.
// Question it answers: can a detached door/bumper/hood come back on the SAME car
// (no respawn) using only in-place repair calls?
//
// Use from the CET console while sitting in your car:
//   Game.AutodocProbe()      -> prints health %, door states, flat tyre
//   Game.AutodocBreak()      -> rips every detachable part off (like an explosion), pops a tyre, takes 60% health
//   Game.AutodocRepair()     -> full in-place repair attempt, then probes again
// Output appears in the CET console.

native func LogChannel(channel: CName, text: script_ref<String>);

func AD_Log(msg: String) -> Void {
  let line = "[AutodocSpike] " + msg;
  LogChannel(n"DEBUG", line);
  FTLog(line);
}

func AD_GetCar(gi: GameInstance) -> wref<VehicleObject> {
  let player = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
  let vehicle: wref<VehicleObject>;
  if !IsDefined(player) || !VehicleComponent.GetVehicle(gi, player, vehicle) {
    AD_Log("Not in a vehicle.");
    return null;
  }
  return vehicle;
}

func AD_DoorName(i: Int32) -> String {
  switch i {
    case 0: return "front_left";
    case 1: return "front_right";
    case 2: return "back_left";
    case 3: return "back_right";
    case 4: return "trunk";
    case 5: return "hood";
  }
  return "?";
}

func AD_StateName(s: VehicleDoorState) -> String {
  switch s {
    case VehicleDoorState.Closed: return "Closed";
    case VehicleDoorState.Open: return "Open";
    case VehicleDoorState.Detached: return "DETACHED";
  }
  return "?";
}

func AD_Probe(gi: GameInstance, vehicle: wref<VehicleObject>) -> Void {
  let id = vehicle.GetEntityID();
  let pools = GameInstance.GetStatPoolsSystem(gi);
  let hp = pools.GetStatPoolValue(Cast<StatsObjectID>(id), gamedataStatPoolType.Health, true);
  AD_Log("Vehicle: " + TDBID.ToStringDEBUG(vehicle.GetRecordID()));
  AD_Log("Health: " + FloatToString(hp) + "%");
  let ps = vehicle.GetVehiclePS();
  let i = 0;
  while i < 6 {
    let door = IntEnum<EVehicleDoor>(i);
    AD_Log("  " + AD_DoorName(i) + ": " + AD_StateName(ps.GetDoorState(door)));
    i += 1;
  }
  let wheels = vehicle as WheeledObject;
  if IsDefined(wheels) {
    AD_Log("Flat tyre index: " + IntToString(wheels.GetFlatTireIndex()) + " (-1 = none)");
  }
}

public static exec func AutodocProbe(gi: GameInstance) -> Void {
  let vehicle = AD_GetCar(gi);
  if IsDefined(vehicle) { AD_Probe(gi, vehicle); }
}

public static exec func AutodocBreak(gi: GameInstance) -> Void {
  let vehicle = AD_GetCar(gi);
  if !IsDefined(vehicle) { return; }
  vehicle.DetachAllParts();
  let wheels = vehicle as WheeledObject;
  if IsDefined(wheels) { wheels.ToggleBrokenTire(0u, true); }
  GameInstance.GetStatPoolsSystem(gi).RequestChangingStatPoolValue(
    Cast<StatsObjectID>(vehicle.GetEntityID()), gamedataStatPoolType.Health, -60.0, null, false, true);
  AD_Log("Broke the car. Look at it, then run Game.AutodocProbe()");
}

public static exec func AutodocRepair(gi: GameInstance) -> Void {
  let vehicle = AD_GetCar(gi);
  if !IsDefined(vehicle) { return; }

  // 1. Vanilla repair: health to max, un-destroy, systems back on.
  vehicle.QueueEvent(new VehicleRepairEvent());

  // 2. Body deformation + glass.
  vehicle.DestructionResetGrid();
  vehicle.DestructionResetGlass();

  // 3. Tyres.
  let wheels = vehicle as WheeledObject;
  if IsDefined(wheels) {
    let t = 0u;
    while t < 4u {
      wheels.ToggleBrokenTire(t, false);
      t += 1u;
    }
  }

  // 4. Destruction animation inputs (bumpers/hood/doors bent states).
  let parts: array<CName> = [
    n"hood_destruction", n"trunk_destruction",
    n"bumper_f_destruction", n"bumper_b_destruction",
    n"bumper_f_destruction_side_2", n"bumper_b_destruction_side_2",
    n"door_f_l_destruction", n"door_f_r_destruction",
    n"wheel_f_l_destruction", n"wheel_f_r_destruction"
  ];
  for p in parts {
    AnimationControllerComponent.SetInputFloat(vehicle, p, 0.0);
  }

  // 5. THE ACTUAL QUESTION: force detached doors/hood/trunk back to Closed.
  let ps = vehicle.GetVehiclePS();
  let i = 0;
  while i < 6 {
    let door = IntEnum<EVehicleDoor>(i);
    if Equals(ps.GetDoorState(door), VehicleDoorState.Detached) {
      ps.SetDoorState(door, VehicleDoorState.Closed, true);
    }
    i += 1;
  }

  AD_Log("Repair attempted. Look at the car (doors, bumpers, hood). State now:");
  AD_Probe(gi, vehicle);
}
