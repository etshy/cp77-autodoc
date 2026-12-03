// DEV ONLY: Game.AutodocGoToBay("1") — moves V (and the car V drives) 15 m in
// front of bay 1, facing it, so V only has to drive in and stop. Bays are
// numbered in Game.AutodocBays() order. Global module so CET sees it.
import Autodoc.*

public static exec func AutodocGoToBay(gi: GameInstance, number: String) -> Void {
  let system = AutodocSystem.Get(gi);
  let bays = system.GetBays();
  let n = StringToInt(number);
  if n < 1 || n > ArraySize(bays) {
    AutodocLog.Info("goToBay: pick 1 to " + IntToString(ArraySize(bays)));
    let i = 0;
    while i < ArraySize(bays) {
      AutodocLog.Info("  " + IntToString(i + 1) + ": " + AutodocText.Get(bays[i].nameKey));
      i += 1;
    }
    return;
  }
  let bay = bays[n - 1];
  // Yaw 0 faces +Y. A bay's yaw faces its exit, so start 15 m out that way, looking in.
  let rad = Deg2Rad(bay.yaw);
  let forward = new Vector4(-SinF(rad), CosF(rad), 0.0, 0.0);
  let start = bay.position + forward * 15.0;
  start.Z += 0.5;
  let rot: EulerAngles;
  rot.Yaw = bay.yaw + 180.0;
  let player = GetPlayer(gi);
  let vehicle: wref<VehicleObject>;
  let target: ref<GameObject> = player;
  if VehicleComponent.GetVehicle(gi, player, vehicle) {
    target = vehicle;
  }
  GameInstance.GetTeleportationFacility(gi).Teleport(target, start, rot);
  AutodocLog.Info("goToBay: moved to 15 m before " + AutodocText.Get(bay.nameKey) + ". Drive forward and stop.");
}
