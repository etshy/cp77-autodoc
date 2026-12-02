module Autodoc

// One line of the repair prompt. NothingToFix is a dimmed, unselectable line.
public enum EAutodocChoice {
  Repair = 0,
  Haggle = 1,
  Leave = 2,
  NothingToFix = 3
}

public struct AutodocPromptState {
  public let price: Int32;
  public let money: Int32;
  public let canAfford: Bool;
  public let nothingToFix: Bool;
  public let haggleShown: Bool;
  public let haggleUsed: Bool;
  public let techRequired: Int32;
  public let techScore: Int32;
  public let techOk: Bool;
}

// The repair choices, drawn by the vanilla dialogue list (same widgets as a
// conversation), with the vanilla payment and skill-check badges. The hub is
// added to the UI's copy of the dialogue data only: the game's own dialogue
// blackboard is never changed, and the prompt stays out of the way of any real
// conversation (it hides while one is on screen).
public class AutodocPrompt {
  private let gi: GameInstance;
  private let shown: Bool;
  private let state: AutodocPromptState;
  private let lines: array<EAutodocChoice>;
  private let selected: Int32;

  public static func ChoiceName(choice: EAutodocChoice) -> String {
    switch choice {
      case EAutodocChoice.Repair: return "Repair";
      case EAutodocChoice.Haggle: return "Haggle";
      case EAutodocChoice.Leave: return "Leave";
      default: return "NothingToFix";
    }
  }

  public static func HubId() -> Int32 {
    return 4207731;
  }

  // Which lines show, top to bottom.
  public static func Lines(state: AutodocPromptState) -> array<EAutodocChoice> {
    let lines: array<EAutodocChoice>;
    if state.nothingToFix {
      ArrayPush(lines, EAutodocChoice.NothingToFix);
    } else {
      ArrayPush(lines, EAutodocChoice.Repair);
      if state.haggleShown && !state.haggleUsed {
        ArrayPush(lines, EAutodocChoice.Haggle);
      }
    }
    ArrayPush(lines, EAutodocChoice.Leave);
    return lines;
  }

  // Dimmed lines can be highlighted but do nothing when chosen (like vanilla).
  public static func IsEnabled(state: AutodocPromptState, choice: EAutodocChoice) -> Bool {
    switch choice {
      case EAutodocChoice.Repair: return state.canAfford;
      case EAutodocChoice.Haggle: return state.techOk;
      case EAutodocChoice.NothingToFix: return false;
      default: return true;
    }
  }

  public static func Show(gi: GameInstance, state: AutodocPromptState) -> Void {
    let system = AutodocSystem.Get(gi);
    if IsDefined(system) {
      system.GetPrompt().Open(gi, state);
    }
  }

  public static func Hide(gi: GameInstance) -> Void {
    let system = AutodocSystem.Get(gi);
    if IsDefined(system) {
      system.GetPrompt().Close();
    }
  }

  public func Open(gi: GameInstance, state: AutodocPromptState) -> Void {
    this.gi = gi;
    this.state = state;
    this.lines = AutodocPrompt.Lines(state);
    this.selected = 0;
    this.shown = true;
    this.Refresh();
  }

  public func Close() -> Void {
    if !this.shown {
      return;
    }
    this.shown = false;
    this.Refresh();
  }

  public func IsShown() -> Bool {
    return this.shown;
  }

  public func GetSelected() -> Int32 {
    return this.selected;
  }

  // On screen right now: shown, and no real conversation is using the list.
  public func IsVisible() -> Bool {
    if !this.shown {
      return false;
    }
    let data = FromVariant<DialogChoiceHubs>(this.Board().GetVariant(GetAllBlackboardDefs().UIInteractions.DialogChoiceHubs));
    return ArraySize(data.choiceHubs) == 0;
  }

  private func Board() -> ref<IBlackboard> {
    return GameInstance.GetBlackboardSystem(this.gi).Get(GetAllBlackboardDefs().UIInteractions);
  }

  // Re-sends the game's own dialogue data so the dialogue UI redraws (and our
  // wrap adds or drops the hub), then pushes our selection.
  private func Refresh() -> Void {
    let board = this.Board();
    let defs = GetAllBlackboardDefs().UIInteractions;
    board.SetVariant(defs.DialogChoiceHubs, board.GetVariant(defs.DialogChoiceHubs), true);
    board.SetInt(defs.ActiveChoiceHubID, board.GetInt(defs.ActiveChoiceHubID), true);
    board.SetInt(defs.SelectedIndex, board.GetInt(defs.SelectedIndex), true);
  }

  public func BuildHub() -> ListChoiceHubData {
    let hub: ListChoiceHubData;
    hub.id = AutodocPrompt.HubId();
    hub.title = AutodocText.Get("Autodoc-Name");
    hub.activityState = EVisualizerActivityState.Active;
    for line in this.lines {
      ArrayPush(hub.choices, this.BuildLine(line));
    }
    return hub;
  }

  private func BuildLine(line: EAutodocChoice) -> ListChoiceData {
    let choice: ListChoiceData;
    choice.inputActionName = n"None";
    let enabled = AutodocPrompt.IsEnabled(this.state, line);
    switch line {
      case EAutodocChoice.Repair:
        choice.localizedName = AutodocText.Get("Autodoc-Choice-Repair");
        let pay = new PaymentBluelinePart();
        pay.m_playerMoney = this.state.money;
        pay.m_paymentMoney = this.state.price;
        pay.passed = enabled;
        pay.captionIconRecordId = t"ChoiceCaptionParts.OpenVendorIcon";
        choice.captionParts = AutodocPrompt.Badge(pay);
        break;
      case EAutodocChoice.Haggle:
        choice.localizedName = AutodocText.Get("Autodoc-Choice-Haggle");
        let check = new BuildBluelinePart();
        check.m_record = TweakDBInterface.GetPlayerBuildRecord(t"PlayerBuilds.Techie");
        check.m_lhsValue = this.state.techScore;
        check.m_rhsValue = this.state.techRequired;
        check.m_comparisonOperator = ECompareOp.CO_GreaterEq;
        check.passed = enabled;
        check.captionIconRecordId = check.m_record.CaptionIcon().GetID();
        choice.captionParts = AutodocPrompt.Badge(check);
        break;
      case EAutodocChoice.NothingToFix:
        choice.localizedName = AutodocText.Get("Autodoc-Choice-NothingToFix");
        break;
      default:
        choice.localizedName = AutodocText.Get("Autodoc-Choice-Leave");
    }
    if !enabled {
      ChoiceTypeWrapper.SetType(choice.type, Equals(line, EAutodocChoice.NothingToFix)
        ? gameinteractionsChoiceType.Inactive : gameinteractionsChoiceType.CheckFailed);
    }
    return choice;
  }

  // A caption holding one vanilla "blueline" badge (payment or skill check).
  private static func Badge(part: ref<BluelinePart>) -> InteractionChoiceCaption {
    let description = new BluelineDescription();
    ArrayPush(description.parts, part);
    let holder = new InteractionChoiceCaptionBluelinePart();
    holder.blueline = description;
    let caption: InteractionChoiceCaption;
    ArrayPush(caption.parts, holder);
    return caption;
  }

  // Up/down moves the highlight (wrapping), confirm picks the line.
  // Returns true when the input was ours.
  public func HandleAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    if !ListenerAction.IsButtonJustPressed(action) || !this.IsVisible() {
      return false;
    }
    let count = ArraySize(this.lines);
    switch ListenerAction.GetName(action) {
      case n"ChoiceScrollUp":
        this.selected = (this.selected + count - 1) % count;
        break;
      case n"ChoiceScrollDown":
        this.selected = (this.selected + 1) % count;
        break;
      case n"ChoiceApply":
        let line = this.lines[this.selected];
        ListenerActionConsumer.Consume(consumer);
        if AutodocPrompt.IsEnabled(this.state, line) {
          AutodocSystem.Get(this.gi).OnChoice(line);
        }
        return true;
      default:
        return false;
    }
    ListenerActionConsumer.Consume(consumer);
    this.Board().SetInt(GetAllBlackboardDefs().UIInteractions.SelectedIndex, this.selected, true);
    return true;
  }
}

private func AutodocPromptFor(controller: ref<inkGameController>) -> ref<AutodocPrompt> {
  let owner = controller.GetPlayerControlledObject();
  if !IsDefined(owner) {
    return null;
  }
  let system = AutodocSystem.Get(owner.GetGame());
  return IsDefined(system) ? system.GetPrompt() : null;
}

// The dialogue UI gets our hub appended while the prompt is visible.
@wrapMethod(InteractionUIBase)
protected cb func OnDialogsData(value: Variant) -> Bool {
  let prompt = AutodocPromptFor(this);
  if IsDefined(prompt) && prompt.IsShown() {
    let data = FromVariant<DialogChoiceHubs>(value);
    if ArraySize(data.choiceHubs) == 0 {
      ArrayPush(data.choiceHubs, prompt.BuildHub());
      return wrappedMethod(ToVariant(data));
    }
  }
  return wrappedMethod(value);
}

// While visible, the highlight is ours: the game's hub id and index are replaced.
@wrapMethod(dialogWidgetGameController)
protected cb func OnDialogsActivateHub(activeHubId: Int32) -> Bool {
  let prompt = AutodocPromptFor(this);
  if IsDefined(prompt) && prompt.IsVisible() {
    return wrappedMethod(AutodocPrompt.HubId());
  }
  return wrappedMethod(activeHubId);
}

@wrapMethod(dialogWidgetGameController)
protected cb func OnDialogsSelectIndex(index: Int32) -> Bool {
  let prompt = AutodocPromptFor(this);
  if IsDefined(prompt) && prompt.IsVisible() {
    return wrappedMethod(prompt.GetSelected());
  }
  return wrappedMethod(index);
}

@wrapMethod(PlayerPuppet)
protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
  let system = AutodocSystem.Get(this.GetGame());
  if IsDefined(system) {
    system.GetPrompt().HandleAction(action, consumer);
  }
  return wrappedMethod(action, consumer);
}
