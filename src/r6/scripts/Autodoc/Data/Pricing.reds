module Autodoc

// Repair prices: vehicle value x damage factor x markup (x haggle discount).
public abstract class AutodocPricing {
  // Typical value when nothing better is known: vanilla median (car 41000, bike 66000).
  public static func TypicalValue(type: gamedataVehicleType) -> Int32 {
    return Equals(type, gamedataVehicleType.Bike) ? 66000 : 41000;
  }

  // Price estimate from horsepower, fitted on vanilla player vehicles
  // (cars: n=34, R² 0.71; bikes: n=5, rough). Rounded to 100.
  public static func EstimateFromHorsepower(hp: Float, type: gamedataVehicleType) -> Int32 {
    let estimate = Equals(type, gamedataVehicleType.Bike)
      ? 79.4 * PowF(hp, 1.307)
      : 809.5 * PowF(hp, 0.684);
    return RoundF(estimate / 100.0) * 100;
  }

  // First known source wins: user override > vanilla price > Virtual Car Dealer
  // dealerPrice > horsepower estimate > typical value. 0 / 0.0 = unknown.
  public static func ChooseValue(userOverride: Int32, vanillaPrice: Int32, dealerPrice: Int32, horsepower: Float, type: gamedataVehicleType) -> Int32 {
    if userOverride > 0 { return userOverride; }
    if vanillaPrice > 0 { return vanillaPrice; }
    if dealerPrice > 0 { return dealerPrice; }
    if horsepower > 0.0 { return AutodocPricing.EstimateFromHorsepower(horsepower, type); }
    return AutodocPricing.TypicalValue(type);
  }

  // Looks up every value source for a vehicle record.
  public static func VehicleValue(recordID: TweakDBID, type: gamedataVehicleType) -> Int32 {
    // Vehicle records print as "Vehicle.<name>"; price records are keyed by <name>.
    let shortName = StrAfterFirst(TDBID.ToStringDEBUG(recordID), ".");
    let userOverride = TweakDBInterface.GetInt(TDBID.Create("Autodoc.Values." + shortName), 0);
    let vanillaPrice = TweakDBInterface.GetInt(TDBID.Create("EconomicAssignment." + shortName + ".overrideValue"), 0);
    let dealerPrice = TweakDBInterface.GetInt(recordID + t".dealerPrice", 0);
    let horsepower = 0.0;
    let record = TweakDBInterface.GetVehicleRecord(recordID);
    if IsDefined(record) && IsDefined(record.VehicleUIData()) {
      horsepower = record.VehicleUIData().Horsepower();
    }
    return AutodocPricing.ChooseValue(userOverride, vanillaPrice, dealerPrice, horsepower, type);
  }

  // 0..1. Health loss, plus a little per missing part, flat tyre and broken window,
  // so a car missing only a door is never free.
  public static func DamageFactor(d: ref<AutodocDamage>) -> Float {
    if d.IsUndamaged() {
      return 0.0;
    }
    let factor = (1.0 - d.health)
      + 0.08 * Cast<Float>(d.detachedParts)
      + 0.03 * Cast<Float>(d.flatTyres)
      + 0.02 * Cast<Float>(d.brokenGlass);
    return ClampF(factor, 0.0, 1.0);
  }

  // Rounded price; at least 100 when anything needs fixing, 0 when nothing does.
  public static func Quote(value: Int32, factor: Float, markup: Float, haggled: Bool, discount: Float) -> Int32 {
    if factor <= 0.0 {
      return 0;
    }
    let price = Cast<Float>(value) * factor * markup;
    if haggled {
      price *= 1.0 - discount;
    }
    return Max(RoundF(price), 100);
  }
}
