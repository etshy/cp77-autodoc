// DEV ONLY: console probes for damage research. Global module so CET sees them.
import Autodoc.*

func AutodocDevCar(gi: GameInstance) -> wref<VehicleObject> {
  let player = GetPlayer(gi);
  let vehicle: wref<VehicleObject>;
  if !IsDefined(player) || !VehicleComponent.GetVehicle(gi, player, vehicle) {
    AutodocLog.Info("probe: not in a vehicle");
    return null;
  }
  return vehicle;
}

func AutodocDevSummary(gi: GameInstance, vehicle: wref<VehicleObject>) -> Void {
  let d = AutodocDamageScanner.Scan(gi, vehicle);
  AutodocLog.Info("probe: " + TDBID.ToStringDEBUG(vehicle.GetRecordID())
    + " health=" + FloatToStringPrec(d.health, 3)
    + " detached=" + IntToString(d.detachedParts)
    + " flat=" + IntToString(d.flatTyres)
    + " glass=" + IntToString(d.brokenGlass)
    + " needsSwap=" + BoolToString(d.needsSwap)
    + " undamaged=" + BoolToString(d.IsUndamaged()));
}

// CET console: Game.AutodocProbe() — sit in the car. Dumps everything that might
// reveal a missing bumper or broken glass. Run once on a clean car, once damaged.
public static exec func AutodocProbe(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  AutodocDevSummary(gi, vehicle);

  let ps = vehicle.GetVehiclePS();
  let i = 0;
  while i < EnumInt(EVehicleDoor.count) {
    let door = IntEnum<EVehicleDoor>(i);
    AutodocLog.Info("probe: door " + EnumValueToString("EVehicleDoor", Cast<Int64>(i))
      + " state=" + EnumValueToString("VehicleDoorState", Cast<Int64>(EnumInt(ps.GetDoorState(door))))
      + " window=" + EnumValueToString("EVehicleWindowState", Cast<Int64>(EnumInt(ps.GetWindowState(door)))));
    i += 1;
  }
  let bumpers = "";
  for c in vehicle.GetComponents() {
    let n = NameToString(c.GetName());
    if StrBeginsWith(n, "bumper") && IsDefined(c as PhysicalMeshComponent) {
      bumpers += " " + n + (c.IsEnabled() ? "" : "(off)");
    }
  }
  AutodocLog.Info("probe: bumpers present:" + (StrLen(bumpers) > 0 ? bumpers : " none"));

  // The model's detachable parts (from its destruction record) and their status.
  let present: array<CName>;
  for c in vehicle.GetComponents() {
    if c.IsEnabled() { ArrayPush(present, c.GetName()); }
  }
  let record = TweakDBInterface.GetVehicleRecord(vehicle.GetRecordID());
  if IsDefined(record) && IsDefined(record.Destruction()) {
    let parts: array<wref<VehicleDetachablePart_Record>>;
    record.Destruction().DetachableParts(parts);
    AutodocLog.Info("probe: detachable parts in record: " + IntToString(ArraySize(parts)));
    for part in parts {
      let names = "";
      for n in part.Components() { names += " " + NameToString(n); }
      AutodocLog.Info("probe: part " + NameToString(part.Name())
        + (AutodocDamageScanner.IsPartMissing(part.Components(), present) ? " MISSING" : " ok") + " :" + names);
    }
  } else {
    AutodocLog.Info("probe: no destruction record for this model");
  }
  let wheels = vehicle as WheeledObject;
  if IsDefined(wheels) {
    AutodocLog.Info("probe: flatTireIndex=" + IntToString(wheels.GetFlatTireIndex()));
  }

  // Every component; mesh ones with the fields a broken/missing part could change.
  for c in vehicle.GetComponents() {
    let line = "probe: comp " + NameToString(c.GetName()) + " [" + NameToString(c.GetClassName()) + "] on=" + BoolToString(c.IsEnabled());
    let mesh = c as MeshComponent;
    if IsDefined(mesh) {
      line += " app=" + NameToString(mesh.meshAppearance) + " chunks=" + ToString(mesh.chunkMask)
        + " scale=" + FloatToStringPrec(mesh.visualScale.X, 2);
    }
    AutodocLog.Info(line);
  }
  AutodocLog.Info("probe: end");
}

// CET console: Game.AutodocRepairHere() — in-place repair of the car V sits in.
public static exec func AutodocRepairHere(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  AutodocLog.Info("repair: before");
  AutodocDevSummary(gi, vehicle);
  AutodocInPlaceRepair.Apply(gi, vehicle);
  AutodocLog.Info("repair: applied (health updates a moment later; run Game.AutodocProbe() to recheck)");
}

// CET console: Game.AutodocTyres() — tyre state: physics flat index + each wheel's
// flat/intact meshes from the model's record. Run it outside the car too
// (Game.AutodocTyresNear() targets the last repaired/driven car within 30 m).
func AutodocDevTyreDump(vehicle: wref<VehicleObject>) -> Void {
  let wheels = vehicle as WheeledObject;
  AutodocLog.Info("tyres-probe: " + TDBID.ToStringDEBUG(vehicle.GetRecordID())
    + " flatTireIndex=" + (IsDefined(wheels) ? IntToString(wheels.GetFlatTireIndex()) : "n/a"));
  let present: array<CName>;
  let enabled: array<Bool>;
  for c in vehicle.GetComponents() {
    ArrayPush(present, c.GetName());
    ArrayPush(enabled, c.IsEnabled());
  }
  let record = TweakDBInterface.GetVehicleRecord(vehicle.GetRecordID());
  if !IsDefined(record) || !IsDefined(record.Destruction()) {
    AutodocLog.Info("tyres-probe: no destruction record");
    return;
  }
  let list: array<wref<VehicleDestructibleWheel_Record>>;
  record.Destruction().Wheels(list);
  for w in list {
    let fi = ArrayFindFirst(present, w.Flat());
    let ii = ArrayFindFirst(present, w.Intact());
    AutodocLog.Info("tyres-probe: wheel " + NameToString(w.Name())
      + " flat=" + NameToString(w.Flat()) + (fi >= 0 ? (enabled[fi] ? "(on)" : "(off)") : "(absent)")
      + " intact=" + NameToString(w.Intact()) + (ii >= 0 ? (enabled[ii] ? "(on)" : "(off)") : "(absent)"));
  }
}

func AutodocDevNearestOwnCar(gi: GameInstance) -> wref<VehicleObject> {
  let vehicle = AutodocDevCar(gi);
  if IsDefined(vehicle) { return vehicle; }
  let target = GameInstance.GetTargetingSystem(gi).GetLookAtObject(GetPlayer(gi), false, false) as VehicleObject;
  if IsDefined(target) { return target; }
  AutodocLog.Info("tyres-probe: sit in the car or look at it");
  return null;
}

public static exec func AutodocTyres(gi: GameInstance) -> Void {
  let vehicle = AutodocDevNearestOwnCar(gi);
  if IsDefined(vehicle) { AutodocDevTyreDump(vehicle); }
}

// Experimental: switch each wheel's meshes to intact by hand, then dump.
public static exec func AutodocTyreMeshFix(gi: GameInstance) -> Void {
  let vehicle = AutodocDevNearestOwnCar(gi);
  if !IsDefined(vehicle) { return; }
  let record = TweakDBInterface.GetVehicleRecord(vehicle.GetRecordID());
  if !IsDefined(record) || !IsDefined(record.Destruction()) { return; }
  let list: array<wref<VehicleDestructibleWheel_Record>>;
  record.Destruction().Wheels(list);
  for c in vehicle.GetComponents() {
    for w in list {
      if Equals(c.GetName(), w.Flat()) { c.Toggle(false); }
      if Equals(c.GetName(), w.Intact()) { c.Toggle(true); }
    }
  }
  let wheels = vehicle as WheeledObject;
  let t = 0u;
  while IsDefined(wheels) && t < 4u {
    wheels.ToggleBrokenTire(t, false);
    t += 1u;
  }
  AutodocLog.Info("tyres-probe: mesh fix applied");
  AutodocDevTyreDump(vehicle);
}

// CET console: Game.AutodocQuote() — value sources and repair price for the car
// V sits in or looks at.
public static exec func AutodocQuote(gi: GameInstance) -> Void {
  let vehicle = AutodocDevNearestOwnCar(gi);
  if !IsDefined(vehicle) { return; }
  let id = vehicle.GetRecordID();
  let type = IsDefined(vehicle as BikeObject) ? gamedataVehicleType.Bike : gamedataVehicleType.Car;
  let shortName = StrAfterFirst(TDBID.ToStringDEBUG(id), ".");
  let record = TweakDBInterface.GetVehicleRecord(id);
  let hp = IsDefined(record) && IsDefined(record.VehicleUIData()) ? record.VehicleUIData().Horsepower() : 0.0;
  AutodocLog.Info("quote: " + shortName
    + " override=" + IntToString(TweakDBInterface.GetInt(TDBID.Create("Autodoc.Values." + shortName), 0))
    + " vanilla=" + IntToString(TweakDBInterface.GetInt(TDBID.Create("EconomicAssignment." + shortName + ".overrideValue"), 0))
    + " dealerPrice=" + IntToString(TweakDBInterface.GetInt(id + t".dealerPrice", 0))
    + " hp=" + FloatToStringPrec(hp, 0));
  let value = AutodocPricing.VehicleValue(id, type);
  let d = AutodocDamageScanner.Scan(gi, vehicle);
  let factor = AutodocPricing.DamageFactor(d);
  let s = AutodocSystem.Get(gi).GetSettings();
  AutodocLog.Info("quote: value=" + IntToString(value) + " damageFactor=" + FloatToStringPrec(factor, 3)
    + " (health=" + FloatToStringPrec(d.health, 2) + " missing=" + IntToString(d.detachedParts)
    + " flat=" + IntToString(d.flatTyres) + " glass=" + IntToString(d.brokenGlass) + " swap=" + BoolToString(d.needsSwap) + ")"
    + " price=" + IntToString(AutodocPricing.Quote(value, factor, s.markup, false, s.haggleDiscount))
    + " haggled=" + IntToString(AutodocPricing.Quote(value, factor, s.markup, true, s.haggleDiscount)));
}
