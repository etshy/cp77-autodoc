module Autodoc

// Repairs a vehicle without replacing it: health, dents, glass, tyres.
// Verified in game (spike): it cannot bring back detached parts; those need a swap.
public abstract class AutodocInPlaceRepair {
  public static func Apply(gi: GameInstance, vehicle: wref<VehicleObject>) -> Void {
    if !IsDefined(vehicle) {
      return;
    }
    // Health to max, un-destroy, systems back on.
    vehicle.QueueEvent(new VehicleRepairEvent());

    // Body deformation and glass.
    vehicle.DestructionResetGrid();
    vehicle.DestructionResetGlass();

    let wheels = vehicle as WheeledObject;
    if IsDefined(wheels) {
      let t = 0u;
      while t < 4u {
        wheels.ToggleBrokenTire(t, false);
        t += 1u;
      }
    }

    // Bent-part animation states back to straight.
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
    // Engine smoke: the vanilla repair restores health but keeps the damage stage
    // and its smoke loops running (seen on a bike, 2026-12-01).
    let component = vehicle.GetVehicleComponent();
    if IsDefined(component) {
      component.AutodocResetDamageStage();
    }
    AutodocLog.Debug("in-place repair applied");
  }
}

// Clears the engine damage stage (only ever escalates in vanilla) and stops its smoke.
@addMethod(VehicleComponent)
public func AutodocResetDamageStage() -> Void {
  this.m_damageLevel = 0;
  this.BreakAllDamageStageFX(true);
  if IsDefined(this.m_vehicleBlackboard) {
    this.m_vehicleBlackboard.SetInt(GetAllBlackboardDefs().Vehicle.DamageState, 0);
  }
}
