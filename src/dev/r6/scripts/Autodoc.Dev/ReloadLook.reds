// DEV ONLY: Game.AutodocReloadLook() — research: does reloading the car's own
// appearance bring detached parts back on the SAME car (no respawn)?
import Autodoc.*

func AutodocDevMissingParts(gi: GameInstance, vehicle: wref<VehicleObject>) -> String {
  let d = AutodocDamageScanner.Scan(gi, vehicle);
  return "detached=" + IntToString(d.detachedParts) + " components=" + IntToString(ArraySize(vehicle.GetComponents()));
}

class AutodocDevReloadCheck extends DelayCallback {
  let gi: GameInstance;
  let vehicle: wref<VehicleObject>;
  let step: Int32;

  func Call() -> Void {
    if !IsDefined(this.vehicle) {
      AutodocLog.Info("reloadLook: car gone");
      return;
    }
    AutodocLog.Info("reloadLook: after " + IntToString(this.step) + "s " + AutodocDevMissingParts(this.gi, this.vehicle)
      + " appearance=" + NameToString(this.vehicle.GetCurrentAppearanceName()));
    if this.step < 3 {
      let next = new AutodocDevReloadCheck();
      next.gi = this.gi;
      next.vehicle = this.vehicle;
      next.step = this.step + 1;
      GameInstance.GetDelaySystem(this.gi).DelayCallback(next, 1.0, false);
    }
  }
}

public static exec func AutodocReloadLook(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  let app = vehicle.GetCurrentAppearanceName();
  AutodocLog.Info("reloadLook: before " + AutodocDevMissingParts(gi, vehicle) + " appearance=" + NameToString(app));
  vehicle.ScheduleAppearanceChange(app);
  let check = new AutodocDevReloadCheck();
  check.gi = gi;
  check.vehicle = vehicle;
  check.step = 1;
  GameInstance.GetDelaySystem(gi).DelayCallback(check, 1.0, false);
}

// Variant 2: switch to another appearance, then back, to force a rebuild.
class AutodocDevSwitchBack extends DelayCallback {
  let gi: GameInstance;
  let vehicle: wref<VehicleObject>;
  let original: CName;

  func Call() -> Void {
    if !IsDefined(this.vehicle) { return; }
    AutodocLog.Info("reloadLook2: switching back to " + NameToString(this.original)
      + " (mid: " + AutodocDevMissingParts(this.gi, this.vehicle) + ")");
    this.vehicle.ScheduleAppearanceChange(this.original);
    let check = new AutodocDevReloadCheck();
    check.gi = this.gi;
    check.vehicle = this.vehicle;
    check.step = 1;
    GameInstance.GetDelaySystem(this.gi).DelayCallback(check, 1.0, false);
  }
}

public static exec func AutodocReloadLook2(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  let original = vehicle.GetCurrentAppearanceName();
  let other = vehicle.GetRecord().DestroyedAppearance();
  if !IsNameValid(other) || Equals(other, original) {
    AutodocLog.Info("reloadLook2: no other appearance to switch through");
    return;
  }
  AutodocLog.Info("reloadLook2: before " + AutodocDevMissingParts(gi, vehicle) + " via " + NameToString(other));
  vehicle.ScheduleAppearanceChange(other);
  let back = new AutodocDevSwitchBack();
  back.gi = gi;
  back.vehicle = vehicle;
  back.original = original;
  GameInstance.GetDelaySystem(gi).DelayCallback(back, 1.5, false);
}

// Variant 3: clear the stored Detached door/hood/trunk state first, then switch through.
public static exec func AutodocReloadLook3(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  let ps = vehicle.GetVehiclePS();
  let cleared = 0;
  let i = 0;
  while i < EnumInt(EVehicleDoor.count) {
    let door = IntEnum<EVehicleDoor>(i);
    if Equals(ps.GetDoorState(door), VehicleDoorState.Detached) {
      ps.SetDoorState(door, VehicleDoorState.Closed, true);
      cleared += 1;
    }
    i += 1;
  }
  ps.ForcePersistentStateChanged();
  AutodocLog.Info("reloadLook3: cleared " + IntToString(cleared) + " detached door states");
  AutodocReloadLook2(gi);
}
