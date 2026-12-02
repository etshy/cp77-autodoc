module Autodoc

// User-tunable values, shown on the "Autodoc" page of Mod Settings.
public class AutodocSettings {
  @runtimeProperty("ModSettings.mod", "Autodoc")
  @runtimeProperty("ModSettings.category", "Prices")
  @runtimeProperty("ModSettings.displayName", "Price markup")
  @runtimeProperty("ModSettings.description", "Repair price as a share of the vehicle's value, scaled by damage. 0.5 = a wrecked car costs half its value.")
  @runtimeProperty("ModSettings.step", "0.05")
  @runtimeProperty("ModSettings.min", "0.25")
  @runtimeProperty("ModSettings.max", "2.0")
  public let markup: Float = 0.5;

  @runtimeProperty("ModSettings.mod", "Autodoc")
  @runtimeProperty("ModSettings.category", "Prices")
  @runtimeProperty("ModSettings.displayName", "Haggle discount")
  @runtimeProperty("ModSettings.description", "Share taken off the price when the Technical Ability check passes.")
  @runtimeProperty("ModSettings.step", "0.05")
  @runtimeProperty("ModSettings.min", "0.05")
  @runtimeProperty("ModSettings.max", "0.5")
  public let haggleDiscount: Float = 0.25;

  @runtimeProperty("ModSettings.mod", "Autodoc")
  @runtimeProperty("ModSettings.category", "Prices")
  @runtimeProperty("ModSettings.displayName", "Haggle Technical Ability")
  @runtimeProperty("ModSettings.description", "Technical Ability needed to haggle.")
  @runtimeProperty("ModSettings.step", "1")
  @runtimeProperty("ModSettings.min", "3")
  @runtimeProperty("ModSettings.max", "20")
  public let haggleTechRequired: Int32 = 12;

  @runtimeProperty("ModSettings.mod", "Autodoc")
  @runtimeProperty("ModSettings.category", "Repair")
  @runtimeProperty("ModSettings.displayName", "Hours skipped")
  @runtimeProperty("ModSettings.description", "In-game hours that pass during a repair. 0 = no time skip.")
  @runtimeProperty("ModSettings.step", "1")
  @runtimeProperty("ModSettings.min", "0")
  @runtimeProperty("ModSettings.max", "6")
  public let timeSkipHours: Int32 = 1;

  @runtimeProperty("ModSettings.mod", "Autodoc")
  @runtimeProperty("ModSettings.category", "Map")
  @runtimeProperty("ModSettings.displayName", "Show map pins")
  @runtimeProperty("ModSettings.description", "Show Autodoc garages on the map and minimap.")
  public let showMappins: Bool = true;

  @runtimeProperty("ModSettings.mod", "Autodoc")
  @runtimeProperty("ModSettings.category", "Debug")
  @runtimeProperty("ModSettings.displayName", "Debug logging")
  @runtimeProperty("ModSettings.description", "Write detailed Autodoc logs. Leave off unless reporting a bug.")
  public let debugLogging: Bool = false;

  @runtimeProperty("ModSettings.mod", "Autodoc")
  @runtimeProperty("ModSettings.category", "Debug")
  @runtimeProperty("ModSettings.displayName", "Free repairs (testing)")
  @runtimeProperty("ModSettings.description", "Repairs cost nothing. For testing only.")
  public let freeRepairs: Bool = false;
}
