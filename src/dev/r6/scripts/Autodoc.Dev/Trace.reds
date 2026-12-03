// DEV ONLY: trace what re-applies damage after the car is rebuilt.
//   Game.AutodocTraceReload()  trace 6 s + run the clear-and-switch-through rebuild
//   Game.AutodocTrace()        trace 60 s, do nothing (crash a part off meanwhile)
//   Game.AutodocTraceDetach()  trace 6 s + knock the hood off with the game's own DetachPart
// While tracing, every damage-related event on that car and every change in its
// part list is logged with a timestamp ("trace +0.35s ...").
import Autodoc.*

@addField(VehicleComponent)
public let autodocTraceUntil: Float;
@addField(VehicleComponent)
public let autodocTraceStart: Float;

@addMethod(VehicleComponent)
public func AutodocTracing() -> Bool {
  return EngineTime.ToFloat(GameInstance.GetSimTime(this.GetVehicle().GetGame())) < this.autodocTraceUntil;
}

@addMethod(VehicleComponent)
public func AutodocTraceLog(what: String) -> Void {
  let t = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetVehicle().GetGame())) - this.autodocTraceStart;
  AutodocLog.Info("trace +" + FloatToStringPrec(t, 2) + "s " + what);
}

// ---- events and functions that touch damage ----

@wrapMethod(VehicleComponent)
protected cb func OnVehicleOnPartDetached(evt: ref<VehicleOnPartDetachedEvent>) -> Bool {
  if this.AutodocTracing() { this.AutodocTraceLog("EVENT PartDetached " + NameToString(evt.partName)); }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponent)
protected cb func OnGridDestruction(evt: ref<VehicleGridDestructionEvent>) -> Bool {
  if this.AutodocTracing() {
    let s = "";
    let i = 0;
    while i < 16 { s += " " + FloatToStringPrec(evt.state[i], 2); i += 1; }
    this.AutodocTraceLog("EVENT GridDestruction state:" + s);
  }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponent)
protected cb func OnVehicleQuestVisualDestructionEvent(evt: ref<VehicleQuestVisualDestructionEvent>) -> Bool {
  if this.AutodocTracing() { this.AutodocTraceLog("EVENT QuestVisualDestruction"); }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponent)
protected cb func OnToggleBrokenTireEvent(evt: ref<VehicleToggleBrokenTireEvent>) -> Bool {
  if this.AutodocTracing() { this.AutodocTraceLog("EVENT ToggleBrokenTire tire=" + ToString(evt.tireIndex) + " on=" + BoolToString(evt.toggle)); }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponent)
private final func ShouldVisualDestructionBeSet() -> Void {
  if this.AutodocTracing() { this.AutodocTraceLog("CALL ShouldVisualDestructionBeSet"); }
  wrappedMethod();
}

@wrapMethod(VehicleComponent)
private final func LoadExplodedState() -> Void {
  if this.AutodocTracing() { this.AutodocTraceLog("CALL LoadExplodedState"); }
  wrappedMethod();
}

@wrapMethod(VehicleComponent)
private final func InitialVehcileSetup() -> Void {
  if this.AutodocTracing() { this.AutodocTraceLog("CALL InitialVehcileSetup"); }
  wrappedMethod();
}

@wrapMethod(VehicleComponentPS)
public final func SetDoorState(door: EVehicleDoor, state: VehicleDoorState, immediate: Bool) -> Void {
  let vehicle = this.GetOwnerEntityWeak() as VehicleObject;
  if IsDefined(vehicle) {
    let c = vehicle.GetVehicleComponent();
    if IsDefined(c) && c.AutodocTracing() {
      c.AutodocTraceLog("CALL SetDoorState " + EnumValueToString("EVehicleDoor", Cast<Int64>(EnumInt(door)))
        + " -> " + EnumValueToString("VehicleDoorState", Cast<Int64>(EnumInt(state))));
    }
  }
  wrappedMethod(door, state, immediate);
}

// ---- part list snapshots every 0.05 s, logged when they change ----

func AutodocDevSnapshot(vehicle: wref<VehicleObject>) -> String {
  let present: array<CName>;
  let all = vehicle.GetComponents();
  for c in all {
    if c.IsEnabled() { ArrayPush(present, c.GetName()); }
  }
  let missing = "";
  let record = TweakDBInterface.GetVehicleRecord(vehicle.GetRecordID());
  if IsDefined(record) && IsDefined(record.Destruction()) {
    let parts: array<wref<VehicleDetachablePart_Record>>;
    record.Destruction().DetachableParts(parts);
    for part in parts {
      if AutodocDamageScanner.IsPartMissing(part.Components(), present) {
        missing += " " + NameToString(part.Name());
      }
    }
  }
  return "comps=" + IntToString(ArraySize(all)) + " on=" + IntToString(ArraySize(present))
    + " app=" + NameToString(vehicle.GetCurrentAppearanceName())
    + " hood=" + EnumValueToString("VehicleDoorState", Cast<Int64>(EnumInt(vehicle.GetVehiclePS().GetDoorState(EVehicleDoor.hood))))
    + " missing:" + missing;
}

class AutodocDevTracePoll extends DelayCallback {
  let vehicle: wref<VehicleObject>;
  let last: String;

  func Call() -> Void {
    if !IsDefined(this.vehicle) { return; }
    let c = this.vehicle.GetVehicleComponent();
    if !IsDefined(c) { return; }
    if !c.AutodocTracing() {
      c.AutodocTraceLog("END " + AutodocDevSnapshot(this.vehicle));
      return;
    }
    let now = AutodocDevSnapshot(this.vehicle);
    if NotEquals(now, this.last) {
      c.AutodocTraceLog("PARTS " + now);
      this.last = now;
    }
    let next = new AutodocDevTracePoll();
    next.vehicle = this.vehicle;
    next.last = this.last;
    GameInstance.GetDelaySystem(this.vehicle.GetGame()).DelayCallback(next, 0.05, false);
  }
}

func AutodocDevStartTrace(gi: GameInstance, vehicle: wref<VehicleObject>, seconds: Float) -> Void {
  let c = vehicle.GetVehicleComponent();
  c.autodocTraceStart = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
  c.autodocTraceUntil = c.autodocTraceStart + seconds;
  c.AutodocTraceLog("START " + AutodocDevSnapshot(vehicle));
  let poll = new AutodocDevTracePoll();
  poll.vehicle = vehicle;
  GameInstance.GetDelaySystem(gi).DelayCallback(poll, 0.05, false);
}

public static exec func AutodocTrace(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  AutodocDevStartTrace(gi, vehicle, 60.0);
}

public static exec func AutodocTraceReload(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  AutodocDevStartTrace(gi, vehicle, 6.0);
  AutodocReloadLook3(gi);
}

public static exec func AutodocTraceDetach(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  AutodocDevStartTrace(gi, vehicle, 6.0);
  vehicle.DetachPart(n"Hood");
}

// Research: parts detach when their dent-grid cells pass a threshold (car .tweak:
// detachableParts[].gridCells/threshold). Earlier rebuilds kept the old dents, so the
// engine knocked the parts off again. Here: in-place repair first (stored dents
// cleared, verified to hold), then the clear-and-switch-through rebuild, traced.
class AutodocDevRebuildAfterRepair extends DelayCallback {
  let gi: GameInstance;
  func Call() -> Void {
    AutodocLog.Info("fullRepairTest: dents cleared, now rebuilding");
    AutodocReloadLook3(this.gi);
  }
}

public static exec func AutodocFullRepairTest(gi: GameInstance) -> Void {
  let vehicle = AutodocDevCar(gi);
  if !IsDefined(vehicle) { return; }
  AutodocDevStartTrace(gi, vehicle, 10.0);
  AutodocInPlaceRepair.Apply(gi, vehicle);
  AutodocLog.Info("fullRepairTest: in-place repair applied, rebuilding in 1.5 s");
  let next = new AutodocDevRebuildAfterRepair();
  next.gi = gi;
  GameInstance.GetDelaySystem(gi).DelayCallback(next, 1.5, false);
}
