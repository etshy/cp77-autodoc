module Autodoc

// Repairs a vehicle without replacing it: health, dents, glass, tyres, smoke.
// It cannot bring back detached parts (verified); those need a swap.
//
// Plain DestructionResetGrid/ToggleBrokenTire only fix the visuals: dents came back
// after walking away and flats after save/load (verified 2026-12-01). The steps in
// AutodocRepairInPlace also reset the stored destruction data and force the
// persistent state to be saved — the approach Yet Another Repair Garage uses.
public abstract class AutodocInPlaceRepair {
  public static func Apply(gi: GameInstance, vehicle: wref<VehicleObject>) -> Void {
    if !IsDefined(vehicle) {
      return;
    }
    let component = vehicle.GetVehicleComponent();
    if !IsDefined(component) {
      AutodocLog.Info("in-place repair: no vehicle component");
      return;
    }
    component.AutodocRepairInPlace();
    AutodocLog.Debug("in-place repair applied");
  }
}

@addMethod(VehicleComponent)
public func AutodocRepairInPlace() -> Void {
  let vehicle = this.GetVehicle();
  let isBike = IsDefined(vehicle as BikeObject);

  // Damage stage and bumper state only ever escalate in vanilla.
  this.m_damageLevel = 0;
  if !isBike {
    this.m_bumperFrontState = 0;
    this.m_bumperBackState = 0;
    let inputs: array<CName> = [
      n"hood_destruction", n"trunk_destruction",
      n"bumper_f_destruction", n"bumper_b_destruction",
      n"bumper_f_destruction_side_2", n"bumper_b_destruction_side_2",
      n"door_f_l_destruction", n"door_f_r_destruction",
      n"wheel_f_l_destruction", n"wheel_f_r_destruction"
    ];
    for input in inputs {
      AnimationControllerComponent.SetInputFloat(vehicle, input, 0.0);
    }
  }

  let wheels = vehicle as WheeledObject;
  if IsDefined(wheels) {
    if wheels.GetFlatTireIndex() != -1 {
      let system = AutodocSystem.Get(vehicle.GetGame());
      if IsDefined(system) {
        system.MarkTyresRepaired(vehicle.GetRecordID());
      }
    }
    let t = 0u;
    while t < 4u {
      wheels.ToggleBrokenTire(t, false);
      t += 1u;
    }
  }

  vehicle.DestructionResetGrid();
  vehicle.DestructionResetGlass();

  // Engine smoke off (seen lingering on a bike after a plain repair).
  this.BreakAllDamageStageFX(true);
  this.UpdateDamageEngineEffects();
  if IsDefined(this.m_vehicleBlackboard) {
    this.m_vehicleBlackboard.SetInt(GetAllBlackboardDefs().Vehicle.DamageState, 0);
  }

  // Health to max, un-destroy, systems back on.
  this.RepairVehicle();

  // Rewrite the stored destruction grid to the model's factory wear.
  this.VehicleVisualDestructionSetup();

  let ps = this.GetPS() as VehicleComponentPS;
  if IsDefined(ps) {
    // A part falling off switches CrystalCoat off and blocks it "by damage";
    // vanilla never lifts the block. Lift it and put the paint job back.
    if ps.GetIsVehicleVisualCustomizationBlockedByDamage() {
      ps.SetVehicleVisualCustomizationnBlockedByDamage(false);
      if ps.GetIsVehicleVisualCustomizationActive() {
        this.ExecuteVehicleVisualCustomization(true, false, true);
      }
    }
    ps.AutodocCloseAll();
    ps.ForcePersistentStateChanged();
  }
}

@addMethod(VehicleComponentPS)
public func AutodocCloseAll() -> Void {
  this.CloseAllVehDoors(true);
  this.CloseAllVehWindows();
}
