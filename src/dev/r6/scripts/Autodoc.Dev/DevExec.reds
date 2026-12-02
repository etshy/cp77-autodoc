// DEV ONLY: console commands. No module line on purpose: CET only finds
// exec functions in the global module (Game.<Name>()).
import Autodoc.*
import Autodoc.Dev.*

// CET console: Game.AutodocSelfTest()
public static exec func AutodocSelfTest(gi: GameInstance) -> Void {
  let t = new AutodocTest();
  let s = AutodocSystem.Get(gi).GetSettings();
  t.Eq("settings.markup.default", s.markup, 0.5);
  t.Eq("settings.haggleDiscount.default", s.haggleDiscount, 0.25);
  t.Eq("settings.haggleTechRequired.default", s.haggleTechRequired, 12);
  t.Eq("settings.timeSkipHours.default", s.timeSkipHours, 1);
  t.Eq("settings.showMappins.default", s.showMappins, true);
  t.Eq("settings.debugLogging.default", s.debugLogging, false);
  t.Eq("text.name", AutodocText.Get("Autodoc-Name"), "Autodoc");
  AutodocSelfTestBays(t);
  AutodocSelfTestDamage(t);
  AutodocSelfTestPartMemory(t, AutodocSystem.Get(gi));
  AutodocSelfTestTyreMemory(t, AutodocSystem.Get(gi));
  AutodocSelfTestPricing(t);
  AutodocSelfTestEligibility(t);
  AutodocSelfTestPrompt(t);
  AutodocSelfTestSwap(t);
  AutodocSelfTestSession(t);
  t.Summary();
}

// CET console: Game.AutodocBays() — lists loaded bays and which one V is in.
public static exec func AutodocBays(gi: GameInstance) -> Void {
  let bays = AutodocBays.Load();
  AutodocLog.Info("bays loaded: " + IntToString(ArraySize(bays)));
  for bay in bays {
    AutodocLog.Info("  " + TDBID.ToStringDEBUG(bay.id) + " \"" + AutodocText.Get(bay.nameKey) + "\" at "
      + FloatToStringPrec(bay.position.X, 2) + ", " + FloatToStringPrec(bay.position.Y, 2) + ", " + FloatToStringPrec(bay.position.Z, 2)
      + " yaw " + FloatToStringPrec(bay.yaw, 1) + " radius " + FloatToStringPrec(bay.radius, 1));
  }
  let player = GetPlayer(gi);
  let index = AutodocBays.FindAt(bays, player.GetWorldPosition());
  AutodocLog.Info(index >= 0 ? "V is in bay " + TDBID.ToStringDEBUG(bays[index].id) : "V is not in any bay");
}
