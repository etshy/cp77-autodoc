// DEV ONLY: Game.AutodocSwapHere() — swaps the car V drives for a fresh garage
// copy in the same spot (the real Task 8 swap). Game.AutodocRespawn() is the old
// name and does the same. Global module so CET sees them.
import Autodoc.*

public class AutodocDevSwapListener extends AutodocSwapListener {
  public func OnSwapFinished(result: EAutodocSwapResult, vehicle: wref<VehicleObject>) -> Void {
    AutodocLog.Info("swapHere: result " + AutodocSwap.ResultName(result)
      + (IsDefined(vehicle) ? " (V driving: " + BoolToString(vehicle.IsPlayerDriver()) + ")" : ""));
  }
}

public static exec func AutodocSwapHere(gi: GameInstance) -> Void {
  let player = GetPlayer(gi);
  let vehicle: wref<VehicleObject>;
  if !VehicleComponent.GetVehicle(gi, player, vehicle) {
    AutodocLog.Info("swapHere: get in one of your cars first");
    return;
  }
  let pos = vehicle.GetWorldPosition();
  let yaw = vehicle.GetWorldYaw(); // same reading the spot scouting helper used
  let swap = AutodocSwap.Start(gi, vehicle, pos, yaw, new AutodocDevSwapListener());
  AutodocLog.Info("swapHere: " + (IsDefined(swap) ? "started" : "refused (see line above)"));
}

public static exec func AutodocRespawn(gi: GameInstance) -> Void {
  AutodocSwapHere(gi);
}
