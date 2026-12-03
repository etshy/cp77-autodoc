module Autodoc

// Why the repair prompt can't show right now. Order = check order.
public enum EAutodocBlock {
  None = 0,
  NotDriver = 1,
  NotOwned = 2,
  Moving = 3,
  Passengers = 4,
  Combat = 5,
  Wanted = 6,
  Quest = 7,
  SummonRestricted = 8
}

public abstract class AutodocEligibility {
  public static func MaxStoppedSpeed() -> Float {
    return 0.5; // m/s
  }

  // While the offer is shown: rocking or creeping below this keeps it.
  public static func MaxSettledSpeed() -> Float {
    return 2.0; // m/s
  }

  // Tier 2 (staged gameplay) still leaves V in control, and some places seem to set it
  // just for being there. From tier 3 on, a scene is in charge.
  public static func MaxSceneTier() -> Int32 {
    return 2;
  }

  // Pure decision: first failing check wins.
  public static func FromFacts(isDriver: Bool, owned: Bool, moving: Bool, passengers: Int32, combat: Bool,
                               heat: Int32, inQuest: Bool) -> EAutodocBlock {
    if !isDriver { return EAutodocBlock.NotDriver; }
    if !owned { return EAutodocBlock.NotOwned; }
    if moving { return EAutodocBlock.Moving; }
    if passengers > 0 { return EAutodocBlock.Passengers; }
    if combat { return EAutodocBlock.Combat; }
    if heat > 0 { return EAutodocBlock.Wanted; }
    if inQuest { return EAutodocBlock.Quest; }
    return EAutodocBlock.None;
  }

  // EnumValueToString() returns "" for script enums in game: name them by hand.
  public static func BlockName(block: EAutodocBlock) -> String {
    switch block {
      case EAutodocBlock.None: return "None";
      case EAutodocBlock.NotDriver: return "NotDriver";
      case EAutodocBlock.NotOwned: return "NotOwned";
      case EAutodocBlock.Moving: return "Moving";
      case EAutodocBlock.Passengers: return "Passengers";
      case EAutodocBlock.Combat: return "Combat";
      case EAutodocBlock.Wanted: return "Wanted";
      case EAutodocBlock.Quest: return "Quest";
      default: return "SummonRestricted";
    }
  }

  // V's car: in the garage list, or flagged as V's by the game. Persistence mods
  // (Improved Vehicle Persistence) remove cars from the garage list but keep the flag.
  public static func IsOwned(gi: GameInstance, vehicle: wref<VehicleObject>) -> Bool {
    return GameInstance.GetVehicleSystem(gi).IsVehiclePlayerUnlocked(vehicle.GetRecordID()) || vehicle.IsPlayerVehicle();
  }

  // Whether the game would refuse to call this car right now. Not vanilla
  // IsSummoningVehiclesRestricted(): that one is always true while V is in a car.
  public static func IsSummonUnavailable(gi: GameInstance, player: ref<PlayerPuppet>, vehicle: wref<VehicleObject>) -> Bool {
    if GameInstance.GetQuestsSystem(gi).GetFact(n"unlock_car_hud_dpad") == 0 {
      return true;
    }
    let summonData = GameInstance.GetBlackboardSystem(gi).Get(GetAllBlackboardDefs().VehicleSummonData);
    let garageState = IntEnum<vehicleGarageState>(summonData.GetUint(GetAllBlackboardDefs().VehicleSummonData.GarageState));
    if !Equals(garageState, vehicleGarageState.SummonAvailable) {
      return true;
    }
    let restrictions = GameInstance.GetVehicleSystem(gi).GetVehicleRestrictions();
    if ArraySize(restrictions) > 0 && StatusEffectSystem.ObjectHasStatusEffectWithTags(player, restrictions) {
      return true;
    }
    let type = IsDefined(vehicle as BikeObject) ? gamedataVehicleType.Bike : gamedataVehicleType.Car;
    return GameInstance.GetVehicleSystem(gi).IsPlayerVehicleOnCooldown(type, vehicle.GetRecordID());
  }

  // Who rides along with V. Johnny doesn't count: the game seats him next to V at
  // random, and he isn't really there. Neither does anything that isn't a person.
  public static func IsPassenger(mounted: wref<GameObject>) -> Bool {
    let puppet = mounted as ScriptedPuppet;
    return IsDefined(puppet) && !puppet.IsPlayer() && puppet.GetRecordID() != t"Character.Silverhand";
  }

  public static func CountPassengers(gi: GameInstance, vehicle: wref<VehicleObject>) -> Int32 {
    let mounted: array<wref<GameObject>>;
    VehicleComponent.GetAllPassengers(gi, vehicle.GetEntityID(), false, mounted);
    let count = 0;
    for m in mounted {
      if AutodocEligibility.IsPassenger(m) {
        count += 1;
      }
    }
    return count;
  }

  // What the quest check sees, for the log.
  public static func DescribeScene(gi: GameInstance, vehicle: wref<VehicleObject>) -> String {
    return "scene tier " + IntToString(PlayerPuppet.GetSceneTier(GetPlayer(gi)))
      + ", car held by a scene " + (vehicle.IsInQuestOrScenePhysicsState() ? "yes" : "no");
  }

  // Everything seated in the car except V, for the log.
  public static func DescribeSeats(gi: GameInstance, vehicle: wref<VehicleObject>) -> String {
    let mounted: array<wref<GameObject>>;
    VehicleComponent.GetAllPassengers(gi, vehicle.GetEntityID(), false, mounted);
    let text = "";
    for m in mounted {
      if IsDefined(m) && !m.IsPlayer() {
        let puppet = m as ScriptedPuppet;
        text += " " + (IsDefined(puppet) ? TDBID.ToStringDEBUG(puppet.GetRecordID()) : NameToString(m.GetClassName()));
      }
    }
    return Equals(text, "") ? " nobody" : text;
  }

  // Gathers the facts from the game and decides.
  public static func Evaluate(gi: GameInstance, player: ref<PlayerPuppet>, vehicle: wref<VehicleObject>, maxSpeed: Float) -> EAutodocBlock {
    if !IsDefined(player) || !IsDefined(vehicle) {
      return EAutodocBlock.NotDriver;
    }
    let passengers = AutodocEligibility.CountPassengers(gi, vehicle);
    let heat = Cast<Int32>(player.GetPreventionSystem().GetHeatStageAsInt());
    let inQuest = vehicle.IsInQuestOrScenePhysicsState() || PlayerPuppet.GetSceneTier(player) > AutodocEligibility.MaxSceneTier();
    let moving = AbsF(vehicle.GetCurrentSpeed()) > maxSpeed;
    let block = AutodocEligibility.FromFacts(vehicle.IsPlayerDriver(), AutodocEligibility.IsOwned(gi, vehicle),
      moving, passengers, player.IsInCombat(), heat, inQuest);
    if !Equals(block, EAutodocBlock.None) {
      return block;
    }
    // Only a swap calls the car, so blocked summoning doesn't stop an in-place repair.
    if AutodocEligibility.IsSummonUnavailable(gi, player, vehicle)
       && AutodocDamageScanner.Scan(gi, vehicle).needsSwap {
      return EAutodocBlock.SummonRestricted;
    }
    return EAutodocBlock.None;
  }
}
