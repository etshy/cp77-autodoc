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
