module Autodoc

// Logging for Autodoc. Release builds write to the game log via FTLog;
// the dev build also prints to the CET console.
public abstract class AutodocLog {
  public static func Info(msg: String) -> Void {
    AutodocLog.Sink("[Autodoc] " + msg);
  }

  // Only logs when "Debug logging" is on in Mod Settings.
  public static func Debug(msg: String) -> Void {
    let system = AutodocSystem.Get(GetGameInstance());
    if IsDefined(system) && system.GetSettings().debugLogging {
      AutodocLog.Sink("[Autodoc] [debug] " + msg);
    }
  }

  public static func Sink(line: String) -> Void {
    FTLog(line);
    AutodocSinkExtra(line);
  }
}

// Dev build: also print to the CET console (see src/dev DevLog.reds).
@if(ModuleExists("Autodoc.Dev"))
func AutodocSinkExtra(line: String) -> Void {
  AutodocDevSink(line);
}

@if(!ModuleExists("Autodoc.Dev"))
func AutodocSinkExtra(line: String) -> Void {}
