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

// Task 3: nearest-bay lookup, built in code (no TweakDB).
public func AutodocSelfTestBays(t: ref<AutodocTest>) -> Void {
  let a = new AutodocBay(t"Autodoc.Test.a", "", new Vector4(0.0, 0.0, 0.0, 1.0), 0.0, 4.0);
  let b = new AutodocBay(t"Autodoc.Test.b", "", new Vector4(4.0, 0.0, 0.0, 1.0), 0.0, 4.0);
  let one: array<AutodocBay>;
  ArrayPush(one, a);
  t.Eq("bays.find.centre", AutodocBays.FindAt(one, new Vector4(0.0, 0.0, 0.0, 1.0)), 0);
  t.Eq("bays.find.inside", AutodocBays.FindAt(one, new Vector4(3.0, 0.0, 0.0, 1.0)), 0);
  t.Eq("bays.find.outside", AutodocBays.FindAt(one, new Vector4(5.0, 0.0, 0.0, 1.0)), -1);
  t.Eq("bays.find.heightIgnored", AutodocBays.FindAt(one, new Vector4(0.0, 0.0, 3.0, 1.0)), 0);
  let two: array<AutodocBay>;
  ArrayPush(two, a);
  ArrayPush(two, b);
  // 3 m from A, 1 m from B: nearest wins.
  t.Eq("bays.find.nearestOfOverlap", AutodocBays.FindAt(two, new Vector4(3.0, 0.0, 0.0, 1.0)), 1);
  let none: array<AutodocBay>;
  t.Eq("bays.find.empty", AutodocBays.FindAt(none, new Vector4(0.0, 0.0, 0.0, 1.0)), -1);
}

// Task 4: damage classification (hand-built, no vehicle).
public func AutodocSelfTestDamage(t: ref<AutodocTest>) -> Void {
  let clean = AutodocDamage.Make(1.0, 0, 0, 0);
  AutodocDamageScanner.Classify(clean);
  t.Eq("damage.clean.undamaged", clean.IsUndamaged(), true);
  t.Eq("damage.clean.needsSwap", clean.needsSwap, false);

  let missingPart = AutodocDamage.Make(1.0, 1, 0, 0);
  AutodocDamageScanner.Classify(missingPart);
  t.Eq("damage.missingPart.undamaged", missingPart.IsUndamaged(), false);
  t.Eq("damage.missingPart.needsSwap", missingPart.needsSwap, true);

  let dentsAndFlat = AutodocDamage.Make(0.6, 0, 1, 0);
  AutodocDamageScanner.Classify(dentsAndFlat);
  t.Eq("damage.dentsAndFlat.undamaged", dentsAndFlat.IsUndamaged(), false);
  t.Eq("damage.dentsAndFlat.needsSwap", dentsAndFlat.needsSwap, false);

  // Broken glass is fixed in place (verified in game), so it never forces a swap.
  let glass = AutodocDamage.Make(1.0, 0, 0, 2);
  AutodocDamageScanner.Classify(glass);
  t.Eq("damage.glass.undamaged", glass.IsUndamaged(), false);
  t.Eq("damage.glass.needsSwap", glass.needsSwap, false);

  t.Eq("damage.isGlassPart.window", AutodocDamageScanner.IsGlassPart(n"window_fr"), true);
  t.Eq("damage.isGlassPart.windowShadow", AutodocDamageScanner.IsGlassPart(n"window_fr_shadow"), false);
  t.Eq("damage.isGlassPart.sticker", AutodocDamageScanner.IsGlassPart(n"window_fr_sticker_01"), false);
  t.Eq("damage.isGlassPart.door", AutodocDamageScanner.IsGlassPart(n"door_fl_a"), false);
}
