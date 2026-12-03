module Autodoc

public enum EAutodocPlan {
  InPlace = 0,
  Swap = 1,
  NoMoney = 2,
  Blocked = 3
}

// One paid repair: the screen fades to black (ripperdoc install sound), the car is
// fixed in place or swapped, money is taken, the clock moves on, the screen fades
// back. Money is only taken once the car is actually fixed.
public class AutodocRepairSession extends AutodocSwapListener {
  private let gi: GameInstance;
  private let vehicle: wref<VehicleObject>;
  private let bay: AutodocBay;
  private let price: Int32;
  private let swap: ref<AutodocSwap>;
  private let generation: Int32;
  private let active: Bool;
  private let charged: Bool;
  private let fade: ref<AutodocFade>;

  public static func FadeOutSeconds() -> Float { return 0.8; }
  public static func FadeInSeconds() -> Float { return 1.2; }

  // The vanilla ripperdoc install sound.
  public static func Sound() -> TweakDBID { return t"BaseStatusEffect.CyberwareInstallationAnimationSFX"; }
  public static func NoDriving() -> TweakDBID { return t"GameplayRestriction.NoDriving"; }

  // Longest a session may run before it is force-ended (swap worst case ~23 s).
  public static func WatchdogSeconds() -> Float { return 35.0; }

  // Pure decision, checked again at the moment V confirms.
  public static func Plan(needsSwap: Bool, summonRestricted: Bool, money: Int32, price: Int32) -> EAutodocPlan {
    if needsSwap && summonRestricted { return EAutodocPlan.Blocked; }
    if money < price { return EAutodocPlan.NoMoney; }
    return needsSwap ? EAutodocPlan.Swap : EAutodocPlan.InPlace;
  }

  public func IsActive() -> Bool {
    return this.active;
  }

  // Returns false when the repair can't start (nothing charged).
  public func Begin(gi: GameInstance, vehicle: wref<VehicleObject>, bay: AutodocBay, price: Int32, haggled: Bool) -> Bool {
    let player = GetPlayer(gi);
    if !IsDefined(vehicle) || !IsDefined(player) {
      return false;
    }
    let damage = AutodocDamageScanner.Scan(gi, vehicle);
    let money = GameInstance.GetTransactionSystem(gi).GetItemQuantity(player, MarketSystem.Money());
    let refusal = damage.needsSwap ? AutodocEligibility.SummonRefusal(gi, player, vehicle) : "";
    let due = AutodocSystem.Get(gi).GetSettings().freeRepairs ? 0 : price;
    switch AutodocRepairSession.Plan(damage.needsSwap, NotEquals(refusal, ""), money, due) {
      case EAutodocPlan.Blocked:
        AutodocLog.Info("repair refused: the car needs a swap and the game won't call it: " + refusal);
        AutodocNotify.Show(gi, AutodocText.Get("Autodoc-Msg-Blocked"));
        return false;
      case EAutodocPlan.NoMoney:
        AutodocLog.Info("repair refused: not enough money");
        AutodocNotify.Show(gi, AutodocText.Get("Autodoc-Msg-NoMoney"));
        return false;
      default:
        break;
    }
    this.gi = gi;
    this.vehicle = vehicle;
    this.bay = bay;
    this.price = price;
    this.active = true;
    this.charged = false;
    this.generation += 1;
    AutodocLog.Info("repair start: price " + IntToString(price) + (damage.needsSwap ? ", swap" : ", in place")
      + (haggled ? " (haggled)" : ""));

    if !IsDefined(this.fade) {
      this.fade = new AutodocFade();
    }
    this.fade.Out(AutodocRepairSession.FadeOutSeconds());
    // A save made now would keep V's car away and V unable to drive.
    SaveLocksManager.RequestSaveLockAdd(gi, n"Autodoc");
    StatusEffectHelper.ApplyStatusEffect(player, AutodocRepairSession.Sound());
    StatusEffectHelper.ApplyStatusEffect(player, AutodocRepairSession.NoDriving());
    this.Next(damage.needsSwap ? n"Swap" : n"InPlace", AutodocRepairSession.FadeOutSeconds() + 0.2); // fully black first
    this.Next(n"Watchdog", AutodocRepairSession.WatchdogSeconds());
    return true;
  }

  private func Next(step: CName, seconds: Float) -> Void {
    let tick = new AutodocRepairTick();
    tick.session = this;
    tick.generation = this.generation;
    tick.step = step;
    GameInstance.GetDelaySystem(this.gi).DelayCallback(tick, seconds, false);
  }

  public func Run(generation: Int32, step: CName) -> Void {
    if !this.active || generation != this.generation {
      return;
    }
    switch step {
      case n"InPlace":
        if !IsDefined(this.vehicle) {
          this.End(EAutodocSwapResult.Failed, null);
          return;
        }
        AutodocInPlaceRepair.Apply(this.gi, this.vehicle);
        this.Next(n"InPlaceDone", 2.0); // let the ripperdoc sound play
        break;
      case n"InPlaceDone":
        this.End(EAutodocSwapResult.InBay, this.vehicle);
        break;
      case n"Swap":
        this.swap = AutodocSwap.Start(this.gi, this.vehicle, this.bay.position, this.bay.yaw, this);
        if !IsDefined(this.swap) {
          this.End(EAutodocSwapResult.Failed, null);
        }
        break;
      case n"Watchdog":
        AutodocLog.Info("repair took too long: ending it");
        this.Abort();
        break;
      default:
        break;
    }
  }

  public func OnSwapFinished(result: EAutodocSwapResult, vehicle: wref<VehicleObject>) -> Void {
    if this.active {
      this.End(result, vehicle);
    }
  }

  // Charges only when the car is fixed (InBay or Fallback), then opens V's eyes.
  private func End(result: EAutodocSwapResult, vehicle: wref<VehicleObject>) -> Void {
    let player = GetPlayer(this.gi);
    let settings = AutodocSystem.Get(this.gi).GetSettings();
    if !Equals(result, EAutodocSwapResult.Failed) && IsDefined(player) {
      if settings.freeRepairs {
        AutodocLog.Info("free repairs on (Mod Settings > Debug): not charging " + IntToString(this.price));
      } else {
        GameInstance.GetTransactionSystem(this.gi).RemoveItem(player, MarketSystem.Money(), this.price);
        this.charged = true;
      }
      AutodocRepairSession.SkipTime(this.gi, settings.timeSkipHours);
    }
    this.Release(false);
    switch result {
      case EAutodocSwapResult.Fallback:
        AutodocNotify.Show(this.gi, AutodocText.Get("Autodoc-Msg-ParkedOutFront"));
        break;
      case EAutodocSwapResult.Failed:
        AutodocNotify.Show(this.gi, AutodocText.Get("Autodoc-Msg-Failed"));
        break;
      default:
        break;
    }
    AutodocLog.Info("repair end: " + AutodocSwap.ResultName(result) + (this.charged ? ", charged " + IntToString(this.price) : ", not charged"));
  }

  // Session end, load, death, or the watchdog: stop everything, never charge.
  public func Abort() -> Void {
    if !this.active {
      return;
    }
    if IsDefined(this.swap) {
      this.swap.Cancel();
    }
    this.Release(true);
    AutodocLog.Info("repair aborted" + (this.charged ? "" : ", not charged"));
  }

  private func Release(instant: Bool) -> Void {
    this.active = false;
    this.generation += 1;
    this.swap = null;
    SaveLocksManager.RequestSaveLockRemove(this.gi, n"Autodoc");
    let player = GetPlayer(this.gi);
    if IsDefined(player) {
      StatusEffectHelper.RemoveStatusEffect(player, AutodocRepairSession.NoDriving());
    }
    if IsDefined(this.fade) {
      if instant {
        this.fade.Clear();
      } else {
        this.fade.In(AutodocRepairSession.FadeInSeconds());
      }
    }
  }

  // Like the vanilla "wait" menu: same minutes and seconds, hours moved on
  // (the game rolls the day over). Health and buffs are left alone.
  public static func SkipTime(gi: GameInstance, hours: Int32) -> Void {
    if hours <= 0 {
      return;
    }
    let time = GameInstance.GetTimeSystem(gi);
    let now = time.GetGameTime();
    time.SetGameTimeByHMS(GameTime.Hours(now) + hours, GameTime.Minutes(now), GameTime.Seconds(now), n"ui_menu_timeskip");
  }
}

public class AutodocRepairTick extends DelayCallback {
  public let session: ref<AutodocRepairSession>;
  public let generation: Int32;
  public let step: CName;

  public func Call() -> Void {
    this.session.Run(this.generation, this.step);
  }
}

// The vanilla on-screen warning line (same as "police lost track" etc.).
public abstract class AutodocNotify {
  public static func Show(gi: GameInstance, text: String) -> Void {
    let message: SimpleScreenMessage;
    message.isShown = true;
    message.duration = 4.0;
    message.message = text;
    message.type = SimpleMessageType.Vehicle;
    GameInstance.GetBlackboardSystem(gi).Get(GetAllBlackboardDefs().UI_Notifications)
      .SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(message), true);
  }
}
