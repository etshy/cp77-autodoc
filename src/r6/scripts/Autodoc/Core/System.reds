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
  private let prompt: ref<AutodocPrompt>;
  // The offer on screen: which car, which bay, and whether V already haggled.
  private let offerVehicle: wref<VehicleObject>;
  private let offerBay: Int32;
  private let offerHaggled: Bool;
  private let offerPrice: Int32;
  private let session: ref<AutodocRepairSession>;
  // Bay just repaired in (or left with "Not today"): no new offer there until V drives out.
  private let quietBay: Int32;
  private let heartbeat: Int32; // bumped on load and session end, so old heartbeats stop
  private let mappinIds: array<NewMappinID>;

  private func OnAttach() -> Void {
    this.settings = new AutodocSettings();
    ModSettings.RegisterListenerToClass(this.settings);
    ModSettings.RegisterListenerToModifications(this);
    this.bays = AutodocBays.Load();
    this.watcher = new AutodocBayWatcher();
    this.prompt = new AutodocPrompt();
    this.session = new AutodocRepairSession();
    this.quietBay = -1;
  }

  private func OnDetach() -> Void {
    this.heartbeat += 1;
    this.session.Abort();
    this.HideMappins();
    this.watcher.Stop("session end");
    this.prompt.Close();
    ModSettings.UnregisterListenerToClass(this.settings);
    ModSettings.UnregisterListenerToModifications(this);
  }

  public func GetSettings() -> ref<AutodocSettings> {
    return this.settings;
  }

  public func GetPrompt() -> ref<AutodocPrompt> {
    return this.prompt;
  }

  public func GetBays() -> array<AutodocBay> {
    return this.bays;
  }

  public func StartWatching(vehicle: wref<VehicleObject>) -> Void {
    this.watcher.Start(this.GetGameInstance(), vehicle);
  }

  public func StopWatching(reason: String) -> Void {
    this.watcher.Stop(reason);
  }

  // One status line in the log, for bug reports (CET console: Game.AutodocStatus()).
  public func LogStatus() -> Void {
    let gi = this.GetGameInstance();
    let player = GetPlayer(gi);
    let vehicle: wref<VehicleObject>;
    // Short lines: the game log cuts long ones.
    AutodocLog.Info("status: " + this.watcher.Describe());
    AutodocLog.Info("status: session " + (this.session.IsActive() ? "active" : "idle") + ", quiet bay " + IntToString(this.quietBay));
    if IsDefined(player) && VehicleComponent.GetVehicle(gi, player, vehicle) {
      AutodocLog.Info("status: V in " + TDBID.ToStringDEBUG(vehicle.GetRecordID()) + (vehicle.IsPlayerDriver() ? " (driver)" : "")
        + ", owned " + (AutodocEligibility.IsOwned(gi, vehicle) ? "yes" : "no"));
      AutodocLog.Info("status: now " + AutodocEligibility.BlockName(AutodocEligibility.Evaluate(gi, player, vehicle, AutodocEligibility.MaxStoppedSpeed()))
        + ", seats taken " + IntToString(VehicleComponent.GetNumberOfOccupiedSlots(gi, vehicle))
        + ", passengers " + IntToString(AutodocEligibility.CountPassengers(gi, vehicle))
        + ", bay here " + IntToString(AutodocBays.FindAt(this.bays, vehicle.GetWorldPosition())));
    } else {
      AutodocLog.Info("status: V on foot");
    }
  }

  // A save loaded with V already driving sends no "mounted" event: check shortly after.
  private func OnPlayerAttach(request: ref<PlayerAttachRequest>) -> Void {
    this.RefreshMappins();
    this.heartbeat += 1;
    let check = new AutodocWatchOnLoad();
    check.gi = this.GetGameInstance();
    check.heartbeat = this.heartbeat;
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(check, 2.0, false);
  }

  // Safety net: some scenes (police stops, cutscenes) move V in and out of the car
  // without the usual "mounted" event, which would leave the bays dead until a reload.
  public static func HeartbeatSeconds() -> Float { return 3.0; }

  public func IsHeartbeat(token: Int32) -> Bool {
    return token == this.heartbeat;
  }

  public func WatchIfDriving() -> Void {
    let gi = this.GetGameInstance();
    let player = GetPlayer(gi);
    let vehicle: wref<VehicleObject>;
    if IsDefined(player) && VehicleComponent.GetVehicle(gi, player, vehicle)
       && vehicle.IsPlayerDriver() && AutodocEligibility.IsOwned(gi, vehicle) && !this.watcher.IsRunning() {
      AutodocLog.Debug("V is driving with no watcher: starting it");
      this.StartWatching(vehicle);
    }
  }

  // V has stopped in a bay for 1 s: offer the repair.
  public func OnBayReady(bayIndex: Int32, vehicle: wref<VehicleObject>) -> Void {
    AutodocLog.Info("bay ready " + AutodocText.Get(this.bays[bayIndex].nameKey));
    if this.session.IsActive() || bayIndex == this.quietBay {
      return;
    }
    this.Offer(vehicle, bayIndex);
  }

  // Opens the prompt for this car (bayIndex -1 = dev test outside a bay).
  public func Offer(vehicle: wref<VehicleObject>, bayIndex: Int32) -> Void {
    this.offerVehicle = vehicle;
    this.offerBay = bayIndex;
    this.offerHaggled = false;
    this.ShowOffer();
  }

  // V drove off, got out, or became ineligible.
  public func OnBayLost() -> Void {
    AutodocLog.Info("bay lost");
    this.prompt.Close();
    if !this.session.IsActive() {
      // A swap gets V out of the car (watcher stops): only a real drive-off clears it.
      this.quietBay = -1;
      this.offerVehicle = null;
    }
  }

  // Fresh quote, money and Technical Ability every time the prompt opens.
  public func BuildOffer(vehicle: wref<VehicleObject>, haggled: Bool) -> AutodocPromptState {
    let gi = this.GetGameInstance();
    let player = GetPlayer(gi);
    let damage = AutodocDamageScanner.Scan(gi, vehicle);
    let type = IsDefined(vehicle as BikeObject) ? gamedataVehicleType.Bike : gamedataVehicleType.Car;
    let value = AutodocPricing.VehicleValue(vehicle.GetRecordID(), type);
    let state: AutodocPromptState;
    state.price = AutodocPricing.Quote(value, AutodocPricing.DamageFactor(damage), this.settings.markup, haggled, this.settings.haggleDiscount);
    state.money = GameInstance.GetTransactionSystem(gi).GetItemQuantity(player, MarketSystem.Money());
    state.nothingToFix = state.price <= 0;
    state.canAfford = state.money >= state.price;
    state.haggleShown = true;
    state.haggleUsed = haggled;
    state.techRequired = this.settings.haggleTechRequired;
    state.techScore = RPGManager.GetBuildScore(player, TweakDBInterface.GetPlayerBuildRecord(t"PlayerBuilds.Techie"));
    state.techOk = state.techScore >= state.techRequired;
    return state;
  }

  private func ShowOffer() -> Void {
    if !IsDefined(this.offerVehicle) {
      return;
    }
    let state = this.BuildOffer(this.offerVehicle, this.offerHaggled);
    AutodocLog.Debug("offer price=" + IntToString(state.price) + " money=" + IntToString(state.money)
      + " tech=" + IntToString(state.techScore) + "/" + IntToString(state.techRequired) + " haggled=" + BoolToString(state.haggleUsed));
    this.offerPrice = state.price;
    this.prompt.Open(this.GetGameInstance(), state);
  }

  // A line was picked in the prompt.
  public func OnChoice(choice: EAutodocChoice) -> Void {
    AutodocLog.Info("choice " + AutodocPrompt.ChoiceName(choice));
    switch choice {
      case EAutodocChoice.Haggle:
        this.offerHaggled = true;
        this.ShowOffer();
        break;
      case EAutodocChoice.Repair:
        this.StartRepair();
        break;
      default:
        // Leave: hidden until V drives out of the bay and back in.
        this.quietBay = this.offerBay;
        this.prompt.Close();
    }
  }

  // Price and money are checked again now: if the price went up since the prompt
  // opened (more damage), the prompt is refreshed instead of charging more.
  private func StartRepair() -> Void {
    let vehicle = this.offerVehicle;
    if !IsDefined(vehicle) {
      this.prompt.Close();
      return;
    }
    let fresh = this.BuildOffer(vehicle, this.offerHaggled);
    if fresh.price > this.offerPrice {
      AutodocLog.Info("price changed " + IntToString(this.offerPrice) + " -> " + IntToString(fresh.price) + ": showing the new one");
      this.ShowOffer();
      return;
    }
    let bay: AutodocBay;
    if this.offerBay >= 0 {
      bay = this.bays[this.offerBay];
    } else {
      // Dev test outside a bay: the car's own spot.
      bay.position = vehicle.GetWorldPosition();
      bay.yaw = vehicle.GetWorldYaw();
    }
    this.prompt.Close();
    if fresh.nothingToFix {
      return;
    }
    if this.session.Begin(this.GetGameInstance(), vehicle, bay, fresh.price, this.offerHaggled) {
      this.quietBay = this.offerBay;
    }
  }

  // Called by Mod Settings after the player changes an Autodoc option.
  public func OnModSettingsChange() -> Void {
    AutodocLog.Debug("settings changed");
    this.RefreshMappins();
  }

  // Pins follow the "Show map pins" setting; never registered twice.
  public func RefreshMappins() -> Void {
    this.HideMappins();
    if this.settings.showMappins {
      this.mappinIds = AutodocMappins.Register(this.GetGameInstance(), this.bays);
      AutodocLog.Debug("map pins: " + IntToString(ArraySize(this.mappinIds)));
    }
  }

  private func HideMappins() -> Void {
    if ArraySize(this.mappinIds) > 0 {
      AutodocMappins.Unregister(this.GetGameInstance(), this.mappinIds);
      ArrayClear(this.mappinIds);
    }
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
  public let heartbeat: Int32;

  public func Call() -> Void {
    let system = AutodocSystem.Get(this.gi);
    if IsDefined(system) && system.IsHeartbeat(this.heartbeat) {
      system.WatchIfDriving();
      GameInstance.GetDelaySystem(this.gi).DelayCallback(this, AutodocSystem.HeartbeatSeconds(), false);
    }
  }
}
