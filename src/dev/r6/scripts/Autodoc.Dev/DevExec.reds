// DEV ONLY: console commands. No module line on purpose: CET only finds
// exec functions in the global module (Game.<Name>()).
import Autodoc.*
import Autodoc.Dev.*

// CET console: Game.AutodocSelfTest()
public static exec func AutodocSelfTest(gi: GameInstance) -> Void {
  let t = new AutodocTest();
  let s = AutodocSystem.Get(gi).GetSettings();
  t.Eq("settings.markup.default", s.markup, 0.75);
  t.Eq("settings.haggleDiscount.default", s.haggleDiscount, 0.25);
  t.Eq("settings.haggleTechRequired.default", s.haggleTechRequired, 12);
  t.Eq("settings.timeSkipHours.default", s.timeSkipHours, 1);
  t.Eq("settings.showMappins.default", s.showMappins, true);
  t.Eq("settings.debugLogging.default", s.debugLogging, false);
  t.Eq("text.name", AutodocText.Get("Autodoc-Name"), "Autodoc");
  t.Summary();
}
