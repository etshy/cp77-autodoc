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
    AutodocLog.Debug("in-place repair applied");
  }
}
