module Autodoc

// Owns everything Autodoc does in a game session.
public class AutodocSystem extends ScriptableSystem {
  private let settings: ref<AutodocSettings>;
  // "<record>|<part>" for every detachable part seen on V's cars while present.
  // A part counts as missing only if it was seen before (modded cars reuse
  // records listing parts they never had). Saved with the game.
  private persistent let knownParts: array<CName>;
  // Cars whose flat tyres Autodoc fixed in place. The game restores flats on load,
  // so the fix is re-applied when these cars load in, until a real puncture.
  private persistent let repairedTyres: array<CName>;

  public static func Get(gi: GameInstance) -> ref<AutodocSystem> {
    return GameInstance.GetScriptableSystemsContainer(gi).Get(n"Autodoc.AutodocSystem") as AutodocSystem;
  }

  private let bays: array<AutodocBay>;
  private let watcher: ref<AutodocBayWatcher>;

  private func OnAttach() -> Void {
    this.settings = new AutodocSettings();
    ModSettings.RegisterListenerToClass(this.settings);
    ModSettings.RegisterListenerToModifications(this);
    this.bays = AutodocBays.Load();
    this.watcher = new AutodocBayWatcher();
  }

  private func OnDetach() -> Void {
    this.watcher.Stop();
    ModSettings.UnregisterListenerToClass(this.settings);
    ModSettings.UnregisterListenerToModifications(this);
  }

  public func GetSettings() -> ref<AutodocSettings> {
    return this.settings;
  }

  public func GetBays() -> array<AutodocBay> {
    return this.bays;
  }

  public func StartWatching(vehicle: wref<VehicleObject>) -> Void {
    this.watcher.Start(this.GetGameInstance(), vehicle);
  }

  public func StopWatching() -> Void {
    this.watcher.Stop();
  }

  // A save loaded with V already driving sends no "mounted" event: check shortly after.
  private func OnPlayerAttach(request: ref<PlayerAttachRequest>) -> Void {
    let check = new AutodocWatchOnLoad();
    check.gi = this.GetGameInstance();
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(check, 2.0, false);
  }

  public func WatchIfDriving() -> Void {
    let gi = this.GetGameInstance();
    let player = GetPlayer(gi);
    let vehicle: wref<VehicleObject>;
    if IsDefined(player) && VehicleComponent.GetVehicle(gi, player, vehicle)
       && vehicle.IsPlayerDriver() && AutodocEligibility.IsOwned(gi, vehicle) && !this.watcher.IsRunning() {
      this.StartWatching(vehicle);
    }
  }

  // V has stopped in a bay for 1 s and may be offered a repair (Task 7 shows the prompt).
  public func OnBayReady(bayIndex: Int32, vehicle: wref<VehicleObject>) -> Void {
    AutodocLog.Info("bay ready " + AutodocText.Get(this.bays[bayIndex].nameKey));
  }

  // V drove off, got out, or became ineligible.
  public func OnBayLost() -> Void {
    AutodocLog.Info("bay lost");
  }

  // Called by Mod Settings after the player changes an Autodoc option.
  public func OnModSettingsChange() -> Void {
    AutodocLog.Debug("settings changed");
  }

  public static func PartKey(recordID: TweakDBID, partName: CName) -> CName {
    return StringToName(TDBID.ToStringDEBUG(recordID) + "|" + NameToString(partName));
  }

  public func RememberPart(key: CName) -> Void {
    if !ArrayContains(this.knownParts, key) {
      ArrayPush(this.knownParts, key);
    }
  }

  public func KnowsPart(key: CName) -> Bool {
    return ArrayContains(this.knownParts, key);
  }

  public func ForgetPart(key: CName) -> Void {
    ArrayRemove(this.knownParts, key);
  }

  private static func CarKey(recordID: TweakDBID) -> CName {
    return StringToName(TDBID.ToStringDEBUG(recordID));
  }

  public func MarkTyresRepaired(recordID: TweakDBID) -> Void {
    let key = AutodocSystem.CarKey(recordID);
    if !ArrayContains(this.repairedTyres, key) {
      ArrayPush(this.repairedTyres, key);
    }
  }

  public func ClearTyresRepaired(recordID: TweakDBID) -> Void {
    ArrayRemove(this.repairedTyres, AutodocSystem.CarKey(recordID));
  }

  public func AreTyresRepaired(recordID: TweakDBID) -> Bool {
    return ArrayContains(this.repairedTyres, AutodocSystem.CarKey(recordID));
  }
}

public class AutodocWatchOnLoad extends DelayCallback {
  public let gi: GameInstance;

  public func Call() -> Void {
    let system = AutodocSystem.Get(this.gi);
    if IsDefined(system) {
      system.WatchIfDriving();
    }
  }
}
