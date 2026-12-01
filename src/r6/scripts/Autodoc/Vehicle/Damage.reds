module Autodoc

// What is wrong with a vehicle. health is 0..1 (1 = full).
public class AutodocDamage {
  public let health: Float;
  public let detachedParts: Int32;
  public let flatTyres: Int32;
  public let brokenGlass: Int32;
  // True when parts are missing: only a fresh garage copy fixes that.
  public let needsSwap: Bool;

  public static func Make(health: Float, detachedParts: Int32, flatTyres: Int32, brokenGlass: Int32) -> ref<AutodocDamage> {
    let d = new AutodocDamage();
    d.health = health;
    d.detachedParts = detachedParts;
    d.flatTyres = flatTyres;
    d.brokenGlass = brokenGlass;
    return d;
  }

  public func IsUndamaged() -> Bool {
    return this.health >= 0.999 && this.detachedParts == 0 && this.flatTyres == 0 && this.brokenGlass == 0;
  }
}

public abstract class AutodocDamageScanner {
  public static func Scan(gi: GameInstance, vehicle: wref<VehicleObject>) -> ref<AutodocDamage> {
    let d = new AutodocDamage();
    if !IsDefined(vehicle) {
      return d;
    }
    // GetStatPoolValue with perc=true returns 0..100.
    let hp = GameInstance.GetStatPoolsSystem(gi).GetStatPoolValue(Cast<StatsObjectID>(vehicle.GetEntityID()), gamedataStatPoolType.Health, true);
    d.health = ClampF(hp / 100.0, 0.0, 1.0);

    // Doors, trunk and hood report Detached when torn off. Bikes have none.
    if !IsDefined(vehicle as BikeObject) {
      let ps = vehicle.GetVehiclePS();
      let i = 0;
      while i < EnumInt(EVehicleDoor.count) {
        if Equals(ps.GetDoorState(IntEnum<EVehicleDoor>(i)), VehicleDoorState.Detached) {
          d.detachedParts += 1;
        }
        i += 1;
      }
    }

    // The game only exposes one flat tyre index, so this is 0 or 1.
    let wheels = vehicle as WheeledObject;
    if IsDefined(wheels) && wheels.GetFlatTireIndex() != -1 {
      d.flatTyres = 1;
    }

    // Broken glass: the window's physical mesh is switched off (verified in game).
    // DestructionResetGlass switches it back on, so glass never needs a swap.
    for c in vehicle.GetComponents() {
      if !c.IsEnabled() && IsDefined(c as PhysicalMeshComponent) && AutodocDamageScanner.IsGlassPart(c.GetName()) {
        d.brokenGlass += 1;
      }
    }

    // Bumpers: no confirmed signal yet (Task 4 research, see spec).
    AutodocDamageScanner.Classify(d);
    return d;
  }

  // Window glass parts are named window_*; their shadows and stickers are not glass.
  public static func IsGlassPart(name: CName) -> Bool {
    let s = NameToString(name);
    return StrBeginsWith(s, "window") && !StrContains(s, "shadow") && !StrContains(s, "sticker");
  }

  public static func Classify(d: ref<AutodocDamage>) -> Void {
    d.needsSwap = d.detachedParts > 0;
  }
}
