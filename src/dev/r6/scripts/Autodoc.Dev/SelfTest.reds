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
  // A flat tyre comes back after save/load when fixed in place (verified 2026-12-01): swap.
  t.Eq("damage.dentsAndFlat.needsSwap", dentsAndFlat.needsSwap, true);

  let dentsOnly = AutodocDamage.Make(0.6, 0, 0, 0);
  AutodocDamageScanner.Classify(dentsOnly);
  t.Eq("damage.dentsOnly.needsSwap", dentsOnly.needsSwap, false);

  // Broken glass is fixed in place (verified in game), so it never forces a swap.
  let glass = AutodocDamage.Make(1.0, 0, 0, 2);
  AutodocDamageScanner.Classify(glass);
  t.Eq("damage.glass.undamaged", glass.IsUndamaged(), false);
  t.Eq("damage.glass.needsSwap", glass.needsSwap, false);

  t.Eq("damage.isGlassPart.window", AutodocDamageScanner.IsGlassPart(n"window_fr"), true);
  t.Eq("damage.isGlassPart.windowShadow", AutodocDamageScanner.IsGlassPart(n"window_fr_shadow"), false);
  t.Eq("damage.isGlassPart.sticker", AutodocDamageScanner.IsGlassPart(n"window_fr_sticker_01"), false);
  t.Eq("damage.isGlassPart.door", AutodocDamageScanner.IsGlassPart(n"door_fl_a"), false);

  // A detachable part is missing when none of its components is present and on.
  let present: array<CName> = [n"bumper_b_01", n"door_fl_a", n"window_fr"];
  let bumperF: array<CName> = [n"bumper_f_01", n"bumper_f_shadow"];
  let bumperB: array<CName> = [n"bumper_b_01", n"bumper_b_shadow"];
  let noComponents: array<CName>;
  t.Eq("damage.partMissing.gone", AutodocDamageScanner.IsPartMissing(bumperF, present), true);
  t.Eq("damage.partMissing.partlyThere", AutodocDamageScanner.IsPartMissing(bumperB, present), false);
  t.Eq("damage.partMissing.emptyDefinition", AutodocDamageScanner.IsPartMissing(noComponents, present), false);
  // Only parts this car was seen with can count as missing (modded cars reuse
  // records listing parts they never had: the 350Z had police lights listed).
  t.Eq("damage.countsMissing.knownAndGone", AutodocDamageScanner.CountsAsMissing(bumperF, present, true), true);
  t.Eq("damage.countsMissing.neverSeen", AutodocDamageScanner.CountsAsMissing(bumperF, present, false), false);
  t.Eq("damage.countsMissing.knownAndThere", AutodocDamageScanner.CountsAsMissing(bumperB, present, true), false);

}

// Task 4: per-car memory of which detachable parts it has when intact.
public func AutodocSelfTestPartMemory(t: ref<AutodocTest>, system: ref<AutodocSystem>) -> Void {
  let key = AutodocSystem.PartKey(t"Autodoc.Test.car", n"BumperFront");
  system.ForgetPart(key);
  t.Eq("partMemory.unknownAtFirst", system.KnowsPart(key), false);
  system.RememberPart(key);
  system.RememberPart(key);
  t.Eq("partMemory.known", system.KnowsPart(key), true);
  t.Eq("partMemory.otherPartUnknown", system.KnowsPart(AutodocSystem.PartKey(t"Autodoc.Test.car", n"Hood")), false);
  t.Eq("partMemory.otherCarUnknown", system.KnowsPart(AutodocSystem.PartKey(t"Autodoc.Test.other", n"BumperFront")), false);
  system.ForgetPart(key);
  t.Eq("partMemory.forgotten", system.KnowsPart(key), false);
}

// Task 4: tyre-repair memory (re-applied on load until a real puncture).
public func AutodocSelfTestTyreMemory(t: ref<AutodocTest>, system: ref<AutodocSystem>) -> Void {
  let car = t"Autodoc.Test.car";
  system.ClearTyresRepaired(car);
  t.Eq("tyreMemory.unmarked", system.AreTyresRepaired(car), false);
  system.MarkTyresRepaired(car);
  system.MarkTyresRepaired(car);
  t.Eq("tyreMemory.marked", system.AreTyresRepaired(car), true);
  t.Eq("tyreMemory.otherCar", system.AreTyresRepaired(t"Autodoc.Test.other"), false);
  system.ClearTyresRepaired(car);
  t.Eq("tyreMemory.cleared", system.AreTyresRepaired(car), false);
  // A real puncture comes with a hit; a break event with no recent hit is the game
  // restoring the old flat (seen when walking away, 2026-12-02).
  t.Eq("tyreMemory.puncture.rightAfterHit", AutodocTyres.IsRealPuncture(10.0, 10.5), true);
  t.Eq("tyreMemory.puncture.noRecentHit", AutodocTyres.IsRealPuncture(10.0, 12.0), false);
  t.Eq("tyreMemory.puncture.neverHit", AutodocTyres.IsRealPuncture(0.0, 300.0), false);
}

// Task 5: pricing.
public func AutodocSelfTestPricing(t: ref<AutodocTest>) -> Void {
  t.Eq("price.quote.half", AutodocPricing.Quote(20000, 0.5, 0.75, false, 0.25), 7500);
  t.Eq("price.quote.haggled", AutodocPricing.Quote(20000, 0.5, 0.75, true, 0.25), 5625);
  t.Eq("price.quote.minimum", AutodocPricing.Quote(20000, 0.001, 0.75, false, 0.25), 100);
  t.Eq("price.quote.undamagedFree", AutodocPricing.Quote(20000, 0.0, 0.75, false, 0.25), 0);

  // A car missing only a door is never free.
  t.Eq("price.factor.oneMissingPart", AutodocPricing.DamageFactor(AutodocDamage.Make(1.0, 1, 0, 0)), 0.08);
  t.Eq("price.factor.wreckClamped", AutodocPricing.DamageFactor(AutodocDamage.Make(0.0, 4, 4, 0)), 1.0);
  t.Eq("price.factor.undamaged", AutodocPricing.DamageFactor(AutodocDamage.Make(1.0, 0, 0, 0)), 0.0);

  // Value: user override > vanilla price > Virtual Car Dealer dealerPrice > horsepower estimate > type typical.
  let car = gamedataVehicleType.Car;
  let bike = gamedataVehicleType.Bike;
  t.Eq("value.override", AutodocPricing.ChooseValue(5000, 38000, 70000, 407.0, car), 5000);
  t.Eq("value.vanilla", AutodocPricing.ChooseValue(0, 38000, 70000, 407.0, car), 38000);
  t.Eq("value.dealer", AutodocPricing.ChooseValue(0, 0, 70000, 407.0, car), 70000);
  // The game's PowF/RoundF differ slightly from desktop math (350 hp gave 44400,
  // not 44500), so check "within 100 and a multiple of 100" instead of exact values.
  let hpCar = AutodocPricing.ChooseValue(0, 0, 0, 350.0, car);
  t.Eq("value.hp.car.near", Abs(hpCar - 44500) <= 100, true);
  t.Eq("value.hp.car.rounded", hpCar % 100, 0);
  let hpBike = AutodocPricing.ChooseValue(0, 0, 0, 100.0, bike);
  t.Eq("value.hp.bike.near", Abs(hpBike - 32600) <= 100, true);
  t.Eq("value.hp.bike.rounded", hpBike % 100, 0);
  t.Eq("value.typical.car", AutodocPricing.ChooseValue(0, 0, 0, 0.0, car), 41000);
  t.Eq("value.typical.bike", AutodocPricing.ChooseValue(0, 0, 0, 0.0, bike), 66000);
}

// Task 6: eligibility (first failing check wins, in EAutodocBlock order).
public func AutodocSelfTestEligibility(t: ref<AutodocTest>) -> Void {
  // FromFacts(isDriver, owned, speed, passengers, combat, heat, quest, summonUnavailable, swapNeeded)
  t.Eq("elig.allGood", EnumInt(AutodocEligibility.FromFacts(true, true, 0.0, 0, false, 0, false, false, false)), EnumInt(EAutodocBlock.None));
  t.Eq("elig.notOwned", EnumInt(AutodocEligibility.FromFacts(true, false, 0.0, 0, false, 0, false, false, false)), EnumInt(EAutodocBlock.NotOwned));
  t.Eq("elig.moving", EnumInt(AutodocEligibility.FromFacts(true, true, 2.0, 0, false, 0, false, false, false)), EnumInt(EAutodocBlock.Moving));
  t.Eq("elig.slowEnough", EnumInt(AutodocEligibility.FromFacts(true, true, 0.4, 0, false, 0, false, false, false)), EnumInt(EAutodocBlock.None));
  t.Eq("elig.passengers", EnumInt(AutodocEligibility.FromFacts(true, true, 0.0, 1, false, 0, false, false, false)), EnumInt(EAutodocBlock.Passengers));
  t.Eq("elig.order.driverFirst", EnumInt(AutodocEligibility.FromFacts(false, false, 0.0, 0, false, 0, false, false, false)), EnumInt(EAutodocBlock.NotDriver));
  t.Eq("elig.combat", EnumInt(AutodocEligibility.FromFacts(true, true, 0.0, 0, true, 0, false, false, false)), EnumInt(EAutodocBlock.Combat));
  t.Eq("elig.wanted", EnumInt(AutodocEligibility.FromFacts(true, true, 0.0, 0, false, 1, false, false, false)), EnumInt(EAutodocBlock.Wanted));
  t.Eq("elig.quest", EnumInt(AutodocEligibility.FromFacts(true, true, 0.0, 0, false, 0, true, false, false)), EnumInt(EAutodocBlock.Quest));
  // Summoning blocked only matters when the repair needs a swap.
  t.Eq("elig.summon.swap", EnumInt(AutodocEligibility.FromFacts(true, true, 0.0, 0, false, 0, false, true, true)), EnumInt(EAutodocBlock.SummonRestricted));
  t.Eq("elig.summon.inPlace", EnumInt(AutodocEligibility.FromFacts(true, true, 0.0, 0, false, 0, false, true, false)), EnumInt(EAutodocBlock.None));
  // NotDriver and NotOwned are silent (no prompt, no line).
  t.Eq("elig.silent.notOwned", AutodocEligibility.IsSilent(EAutodocBlock.NotOwned), true);
  t.Eq("elig.silent.combat", AutodocEligibility.IsSilent(EAutodocBlock.Combat), false);
  // Dwell: ready after 1 s of continuous eligibility at 0.5 s ticks.
  t.Eq("dwell.ticks", AutodocBayWatcher.TicksToReady(), 2);
}

// Task 7: which prompt lines show and which are dimmed.
public func AutodocSelfTestPrompt(t: ref<AutodocTest>) -> Void {
  let s: AutodocPromptState;
  s.price = 1000; s.canAfford = true; s.haggleShown = true; s.techOk = true;
  let lines = AutodocPrompt.Lines(s);
  t.Eq("prompt.full.count", ArraySize(lines), 3);
  t.Eq("prompt.full.first", EnumInt(lines[0]), EnumInt(EAutodocChoice.Repair));
  t.Eq("prompt.full.second", EnumInt(lines[1]), EnumInt(EAutodocChoice.Haggle));
  t.Eq("prompt.full.last", EnumInt(lines[2]), EnumInt(EAutodocChoice.Leave));
  s.haggleUsed = true;
  // Keep the result in a local: ArraySize() straight on a call result read 0 in game.
  let haggledLines = AutodocPrompt.Lines(s);
  t.Eq("prompt.haggled.count", ArraySize(haggledLines), 2);
  let n: AutodocPromptState;
  n.nothingToFix = true; n.haggleShown = true;
  let nl = AutodocPrompt.Lines(n);
  t.Eq("prompt.nothing.count", ArraySize(nl), 2);
  t.Eq("prompt.nothing.first", EnumInt(nl[0]), EnumInt(EAutodocChoice.NothingToFix));
  t.Eq("prompt.nothing.dimmed", AutodocPrompt.IsEnabled(n, EAutodocChoice.NothingToFix), false);
  let p: AutodocPromptState;
  p.canAfford = false; p.techOk = false;
  t.Eq("prompt.poor.repairDimmed", AutodocPrompt.IsEnabled(p, EAutodocChoice.Repair), false);
  t.Eq("prompt.notech.haggleDimmed", AutodocPrompt.IsEnabled(p, EAutodocChoice.Haggle), false);
  t.Eq("prompt.leave.alwaysOn", AutodocPrompt.IsEnabled(p, EAutodocChoice.Leave), true);
}

// Task 8: swap placement rules.
public func AutodocSelfTestSwap(t: ref<AutodocTest>) -> Void {
  t.Eq("swap.lift.first", AutodocSwap.Lift(1), 0.25);
  t.Eq("swap.lift.fourth", AutodocSwap.Lift(4), 0.5);
  t.Eq("swap.lift.tenth", AutodocSwap.Lift(10), 1.0);
  t.Eq("swap.maxAttempts", AutodocSwap.MaxPlaceAttempts(), 10);
  t.Eq("swap.maxWait15s", AutodocSwap.MaxWaitTicks(), 60);
  let bay = new Vector4(100.0, 200.0, 10.0, 1.0);
  t.Eq("swap.placed.close", AutodocSwap.IsPlaced(new Vector4(101.0, 201.0, 11.0, 1.0), bay), true);
  t.Eq("swap.placed.heightIgnored", AutodocSwap.IsPlaced(new Vector4(100.0, 200.0, 30.0, 1.0), bay), true);
  t.Eq("swap.yaw.wrap", AutodocSwap.YawDiff(179.0, -179.0), 2.0);
  t.Eq("swap.yaw.aligned", AutodocSwap.IsAligned(90.0, 92.0), true);
  t.Eq("swap.yaw.turned", AutodocSwap.IsAligned(90.0, 96.0), false);
  t.Eq("swap.fallen.below", AutodocSwap.HasFallen(5.0, 10.0), true);
  t.Eq("swap.fallen.lifted", AutodocSwap.HasFallen(10.5, 10.0), false);
  t.Eq("swap.fallen.smallDip", AutodocSwap.HasFallen(9.0, 10.0), false);
  t.Eq("swap.placed.far", AutodocSwap.IsPlaced(new Vector4(103.0, 200.0, 10.0, 1.0), bay), false);
}

// Task 9: what a confirmed repair does.
public func AutodocSelfTestSession(t: ref<AutodocTest>) -> Void {
  t.Eq("plan.inPlace", EnumInt(AutodocRepairSession.Plan(false, false, 1000, 500)), EnumInt(EAutodocPlan.InPlace));
  t.Eq("plan.swap", EnumInt(AutodocRepairSession.Plan(true, false, 1000, 500)), EnumInt(EAutodocPlan.Swap));
  t.Eq("plan.blocked", EnumInt(AutodocRepairSession.Plan(true, true, 1000, 500)), EnumInt(EAutodocPlan.Blocked));
  t.Eq("plan.noMoney", EnumInt(AutodocRepairSession.Plan(false, false, 100, 500)), EnumInt(EAutodocPlan.NoMoney));
  t.Eq("plan.exactMoney", EnumInt(AutodocRepairSession.Plan(false, false, 500, 500)), EnumInt(EAutodocPlan.InPlace));
  t.Eq("plan.restrictedButInPlace", EnumInt(AutodocRepairSession.Plan(false, true, 1000, 500)), EnumInt(EAutodocPlan.InPlace));
}
