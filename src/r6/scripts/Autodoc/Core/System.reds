module Autodoc

// Owns everything Autodoc does in a game session.
public class AutodocSystem extends ScriptableSystem {
  private let settings: ref<AutodocSettings>;

  public static func Get(gi: GameInstance) -> ref<AutodocSystem> {
    return GameInstance.GetScriptableSystemsContainer(gi).Get(n"Autodoc.AutodocSystem") as AutodocSystem;
  }

  private func OnAttach() -> Void {
    this.settings = new AutodocSettings();
    ModSettings.RegisterListenerToClass(this.settings);
    ModSettings.RegisterListenerToModifications(this);
  }

  private func OnDetach() -> Void {
    ModSettings.UnregisterListenerToClass(this.settings);
    ModSettings.UnregisterListenerToModifications(this);
  }

  public func GetSettings() -> ref<AutodocSettings> {
    return this.settings;
  }

  // Called by Mod Settings after the player changes an Autodoc option.
  public func OnModSettingsChange() -> Void {
    AutodocLog.Debug("settings changed");
  }
}
