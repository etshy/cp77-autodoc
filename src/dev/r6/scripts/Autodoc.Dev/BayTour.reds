// DEV ONLY: Game.AutodocBayTour() — takes V (on foot) to every bay and logs whether the
// game would allow a car swap there, then brings V back. About 9 s per bay. V can't be
// hurt and saving is blocked meanwhile. Global module so CET sees it.
import Autodoc.*

class AutodocDevBayTour extends DelayCallback {
  let gi: GameInstance;
  let home: Vector4;
  let homeYaw: Float;
  let index: Int32;
  let ticks: Int32;
  let refused: Int32;

  func Move(pos: Vector4, yaw: Float) -> Void {
    let rot: EulerAngles;
    rot.Yaw = yaw;
    GameInstance.GetTeleportationFacility(this.gi).Teleport(GetPlayer(this.gi), pos, rot);
  }

  func Call() -> Void {
    let player = GetPlayer(this.gi);
    let system = AutodocSystem.Get(this.gi);
    if !IsDefined(player) || !IsDefined(system) {
      return;
    }
    let bays = system.GetBays();
    if this.index >= ArraySize(bays) {
      this.Move(this.home, this.homeYaw);
      GameInstance.GetGodModeSystem(this.gi).RemoveGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"AutodocTour");
      SaveLocksManager.RequestSaveLockRemove(this.gi, n"AutodocTour");
      AutodocLog.Info("tour: done, " + IntToString(this.refused) + " of " + IntToString(ArraySize(bays)) + " bays refuse");
      return;
    }
    let bay = bays[this.index];
    if this.ticks < 14 {
      // Held in place for 7 s, so V doesn't fall while the area loads.
      let pos = bay.position;
      pos.Z += 0.5;
      this.Move(pos, bay.yaw);
    }
    this.ticks += 1;
    if this.ticks > 17 {
      let refusal = AutodocEligibility.SummonRefusal(this.gi, player, null);
      let tier = PlayerPuppet.GetSceneTier(player);
      let at = player.GetWorldPosition(); // a local: .Z straight on the call read garbage in game
      let ok = Equals(refusal, "") && tier <= AutodocEligibility.MaxSceneTier();
      if !ok {
        this.refused += 1;
      }
      AutodocLog.Info("tour: " + AutodocText.Get(bay.nameKey) + (ok ? " ok" : " REFUSED " + refusal)
        + ", scene tier " + IntToString(tier)
        + ", height off " + FloatToStringPrec(at.Z - bay.position.Z, 1));
      this.index += 1;
      this.ticks = 0;
    }
    GameInstance.GetDelaySystem(this.gi).DelayCallback(this, 0.5, false);
  }
}

public static exec func AutodocBayTour(gi: GameInstance) -> Void {
  let player = GetPlayer(gi);
  let vehicle: wref<VehicleObject>;
  if VehicleComponent.GetVehicle(gi, player, vehicle) {
    AutodocLog.Info("tour: get out of the car first");
    return;
  }
  let tour = new AutodocDevBayTour();
  tour.gi = gi;
  tour.home = player.GetWorldPosition();
  tour.homeYaw = player.GetWorldYaw();
  GameInstance.GetGodModeSystem(gi).AddGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"AutodocTour");
  SaveLocksManager.RequestSaveLockAdd(gi, n"AutodocTour");
  AutodocLog.Info("tour: started");
  GameInstance.GetDelaySystem(gi).DelayCallback(tour, 0.1, false);
}
