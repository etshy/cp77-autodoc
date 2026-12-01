module Autodoc.Dev
import Autodoc.*

// Dev-only assertion helper. One instance per self-test run.
public class AutodocTest {
  public let passed: Int32;
  public let failed: Int32;

  private func Report(name: String, ok: Bool, actual: String, expected: String) -> Void {
    if ok {
      this.passed += 1;
    } else {
      this.failed += 1;
      AutodocLog.Info("SELFTEST FAIL " + name + ": expected " + expected + " got " + actual);
    }
  }

  public func Eq(name: String, actual: Int32, expected: Int32) -> Void {
    this.Report(name, actual == expected, IntToString(actual), IntToString(expected));
  }

  public func Eq(name: String, actual: Float, expected: Float) -> Void {
    this.Report(name, AbsF(actual - expected) < 0.0001, FloatToString(actual), FloatToString(expected));
  }

  public func Eq(name: String, actual: Bool, expected: Bool) -> Void {
    this.Report(name, Equals(actual, expected), BoolToString(actual), BoolToString(expected));
  }

  public func Eq(name: String, actual: String, expected: String) -> Void {
    this.Report(name, Equals(actual, expected), actual, expected);
  }

  public func Summary() -> Void {
    if this.failed == 0 {
      AutodocLog.Info("SELFTEST PASS " + IntToString(this.passed));
    } else {
      AutodocLog.Info("SELFTEST FAIL " + IntToString(this.failed) + " of " + IntToString(this.passed + this.failed));
    }
  }
}

// CET console: Game.AutodocSelfTest()
public static exec func AutodocSelfTest(gi: GameInstance) -> Void {
  let t = new AutodocTest();
  let s = AutodocSystem.Get(gi).GetSettings();
  t.Eq("settings.markup.default", s.markup, 0.75);
  t.Eq("settings.haggleDiscount.default", s.haggleDiscount, 0.25);
  t.Eq("settings.haggleTechRequired.default", s.haggleTechRequired, 10);
  t.Eq("settings.timeSkipHours.default", s.timeSkipHours, 1);
  t.Eq("settings.showMappins.default", s.showMappins, true);
  t.Eq("settings.debugLogging.default", s.debugLogging, false);
  t.Eq("text.name", AutodocText.Get("Autodoc-Name"), "Autodoc");
  t.Summary();
}
