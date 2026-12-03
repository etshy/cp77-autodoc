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
      // The world map only shows it because mappins.yaml adds the wrench to its service filter.
      data.mappinType = t"Mappins.DefaultStaticMappin";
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

// The pin borrows the tech vendor's icon, so the world map would describe it as a "Techie" shop.
@wrapMethod(WorldMapTooltipController)
public func SetData(const data: script_ref<WorldMapTooltipData>, menu: ref<WorldMapMenuGameController>) -> Void {
  wrappedMethod(data, menu);
  let system = AutodocSystem.Get(GetGameInstance());
  if IsDefined(system) && system.IsBayMappin(Deref(data).mappin) {
    inkTextRef.SetText(this.m_titleText, AutodocText.Get("Autodoc-Pin-Title"));
    inkTextRef.SetText(this.m_descText, AutodocText.Get("Autodoc-Pin-Desc"));
  }
}
