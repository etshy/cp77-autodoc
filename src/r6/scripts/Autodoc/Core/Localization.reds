module Autodoc
import Codeware.Localization.*

public class AutodocLocalizationProvider extends ModLocalizationProvider {
  public func GetPackage(language: CName) -> ref<ModLocalizationPackage> {
    switch language {
      case n"en-us": return new AutodocEnglish();
      default: return null;
    }
  }

  public func GetFallback() -> CName {
    return n"en-us";
  }
}

// Keys are prefixed "Autodoc-". Later tasks add their own lines here.
public class AutodocEnglish extends ModLocalizationPackage {
  protected func DefineTexts() -> Void {
    this.Text("Autodoc-Name", "Autodoc");
    this.Text("Autodoc-Bay-kabuki_hidden1", "Kabuki Hidden 1");
    this.Text("Autodoc-Bay-northside_hiddencanal", "Northside Hidden Canal");
    this.Text("Autodoc-Bay-northside1", "Northside 1");
    this.Text("Autodoc-Bay-northside2", "Northside 2");
    this.Text("Autodoc-Bay-northside3", "Northside 3");
    this.Text("Autodoc-Bay-northside4", "Northside 4");
    this.Text("Autodoc-Choice-Repair", "Fix her up.");
    this.Text("Autodoc-Choice-Haggle", "Cut me a deal, I know my way around an engine.");
    this.Text("Autodoc-Choice-Leave", "Not today.");
    this.Text("Autodoc-Choice-NothingToFix", "She's running fine. Nothing to fix.");
    this.Text("Autodoc-Msg-NoMoney", "Not enough eddies for the repair.");
    this.Text("Autodoc-Msg-Blocked", "Can't swap the car right now. Try again later.");
    this.Text("Autodoc-Msg-ParkedOutFront", "Parked it out front for you, choom.");
    this.Text("Autodoc-Msg-Failed", "Couldn't get her back, choom. No charge. Call her from your garage.");
  }
}

public abstract class AutodocText {
  public static func Get(key: String) -> String {
    return LocalizationSystem.GetInstance(GetGameInstance()).GetText(key);
  }
}
