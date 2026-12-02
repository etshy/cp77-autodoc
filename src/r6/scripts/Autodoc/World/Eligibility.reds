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

  // Pure decision: first failing check wins. summonUnavailable only matters when
  // the repair needs a swap (an in-place repair never calls the car).
  public static func FromFacts(isDriver: Bool, owned: Bool, speed: Float, passengers: Int32, combat: Bool,
                               heat: Int32, inQuest: Bool, summonUnavailable: Bool, swapNeeded: Bool) -> EAutodocBlock {
    if !isDriver { return EAutodocBlock.NotDriver; }
    if !owned { return EAutodocBlock.NotOwned; }
    if speed > AutodocEligibility.MaxStoppedSpeed() { return EAutodocBlock.Moving; }
    if passengers > 0 { return EAutodocBlock.Passengers; }
    if combat { return EAutodocBlock.Combat; }
    if heat > 0 { return EAutodocBlock.Wanted; }
    if inQuest { return EAutodocBlock.Quest; }
    if summonUnavailable && swapNeeded { return EAutodocBlock.SummonRestricted; }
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

  // Silent blocks: no prompt and no line at all (someone else's car, not driving).
  public static func IsSilent(block: EAutodocBlock) -> Bool {
    return Equals(block, EAutodocBlock.NotDriver) || Equals(block, EAutodocBlock.NotOwned);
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

  // People in the car other than V. Not GetNumberOfOccupiedSlots(): it counted a
  // seat as taken with V alone in the car (seen in game), e.g. a body in the trunk.
  public static func CountPassengers(gi: GameInstance, vehicle: wref<VehicleObject>) -> Int32 {
    let passengers: array<wref<GameObject>>;
    VehicleComponent.GetAllPassengers(gi, vehicle.GetEntityID(), false, passengers);
    let count = 0;
    for passenger in passengers {
      if IsDefined(passenger) && !passenger.IsPlayer() {
        count += 1;
      }
    }
    return count;
  }

  // Gathers the facts from the game and decides.
  public static func Evaluate(gi: GameInstance, player: ref<PlayerPuppet>, vehicle: wref<VehicleObject>, maxSpeed: Float) -> EAutodocBlock {
    if !IsDefined(player) || !IsDefined(vehicle) {
      return EAutodocBlock.NotDriver;
    }
    let passengers = AutodocEligibility.CountPassengers(gi, vehicle);
    let heat = Cast<Int32>(player.GetPreventionSystem().GetHeatStageAsInt());
    let inQuest = vehicle.IsInQuestOrScenePhysicsState() || PlayerPuppet.GetSceneTier(player) > 1;
    let speed = AbsF(vehicle.GetCurrentSpeed());
    if speed <= maxSpeed {
      speed = 0.0;
    }
    let block = AutodocEligibility.FromFacts(vehicle.IsPlayerDriver(), AutodocEligibility.IsOwned(gi, vehicle),
      speed, passengers, player.IsInCombat(), heat, inQuest, false, false);
    if !Equals(block, EAutodocBlock.None) {
      return block;
    }
    // Only scan the damage when summoning is blocked (it decides whether that matters).
    if AutodocEligibility.IsSummonUnavailable(gi, player, vehicle)
       && AutodocDamageScanner.Scan(gi, vehicle).needsSwap {
      return EAutodocBlock.SummonRestricted;
    }
    return EAutodocBlock.None;
  }
}
