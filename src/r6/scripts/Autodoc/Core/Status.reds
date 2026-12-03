// CET console: Game.AutodocStatus() writes a few status lines to the game log
// (bin\x64\plugins\cyber_engine_tweaks\gamelog.log), for bug reports.
import Autodoc.*

public static exec func AutodocStatus(gi: GameInstance) -> Void {
  let system = AutodocSystem.Get(gi);
  if IsDefined(system) {
    system.LogStatus();
  } else {
    FTLog("[Autodoc] status: system not running");
  }
}
