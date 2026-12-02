// DEV ONLY: repair prompt tests. Global module so CET sees them.
import Autodoc.*

// Game.AutodocPromptTest("")       real offer for the car V drives (real price, money, Technical Ability)
// Game.AutodocPromptTest("poor")   Repair greyed (can't afford)
// Game.AutodocPromptTest("notech") Haggle greyed (Technical Ability too low)
// Game.AutodocPromptTest("nothing") "Nothing to fix" + Leave
// Game.AutodocPromptTest("hide")   hides it
public static exec func AutodocPromptTest(gi: GameInstance, mode: String) -> Void {
  let system = AutodocSystem.Get(gi);
  if Equals(mode, "hide") {
    AutodocPrompt.Hide(gi);
    AutodocLog.Info("promptTest: hidden");
    return;
  }
  if Equals(mode, "") {
    let player = GetPlayer(gi);
    let vehicle: wref<VehicleObject>;
    if !VehicleComponent.GetVehicle(gi, player, vehicle) {
      AutodocLog.Info("promptTest: get in a car first (or pass poor / notech / nothing)");
      return;
    }
    system.Offer(vehicle, -1);
    AutodocLog.Info("promptTest: real offer shown. Scroll + confirm; picks are logged as 'choice ...'.");
    return;
  }
  let state: AutodocPromptState;
  state.price = 12500;
  state.money = 50000;
  state.canAfford = true;
  state.haggleShown = true;
  state.techRequired = 12;
  state.techScore = 15;
  state.techOk = true;
  if Equals(mode, "poor") { state.money = 900; state.canAfford = false; }
  if Equals(mode, "notech") { state.techScore = 5; state.techOk = false; }
  if Equals(mode, "nothing") { state.price = 0; state.nothingToFix = true; }
  AutodocPrompt.Show(gi, state);
  AutodocLog.Info("promptTest: '" + mode + "' shown. Scroll + confirm; picks are logged as 'choice ...'.");
}
