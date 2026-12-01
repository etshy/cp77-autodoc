module Autodoc

// Logging for Autodoc. Task 2 extends this with Debug and a dev sink.
public abstract class AutodocLog {
  public static func Info(msg: String) -> Void {
    FTLog("[Autodoc] " + msg);
  }
}
