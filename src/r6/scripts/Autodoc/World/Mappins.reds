module Autodoc

// Map and minimap pins for the bays (vanilla "tech" service icon, like a vendor). Script pins
// are not saved, so they are registered again each session.
public abstract class AutodocMappins {
  public static func Variant() -> gamedataMappinVariant {
    return gamedataMappinVariant.ServicePointTechVariant;
  }

  public static func Register(gi: GameInstance, bays: array<AutodocBay>) -> array<NewMappinID> {
    let ids: array<NewMappinID>;
    let mappins = GameInstance.GetMappinSystem(gi);
    if !IsDefined(mappins) {
      return ids;
    }
    for bay in bays {
      let data: MappinData;
      // Same definition as vanilla vendors: map + minimap, no floating icon in the world.
      data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
      data.variant = AutodocMappins.Variant();
      data.active = true;
      data.debugCaption = "Autodoc|" + bay.nameKey;
      data.visibleThroughWalls = true;
      ArrayPush(ids, mappins.RegisterMappin(data, bay.position));
    }
    return ids;
  }

  public static func Unregister(gi: GameInstance, ids: array<NewMappinID>) -> Void {
    let mappins = GameInstance.GetMappinSystem(gi);
    if !IsDefined(mappins) {
      return;
    }
    for id in ids {
      mappins.UnregisterMappin(id);
    }
  }
}
