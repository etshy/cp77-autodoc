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
    this.Text("Autodoc-Pin-Title", "Autodoc Garage");
    this.Text("Autodoc-Pin-Desc", "Drive in with your own car or bike and stop to get it repaired.");
    this.Text("Autodoc-Bay-kabuki_hidden1", "Kabuki Hidden 1");
    this.Text("Autodoc-Bay-kabuki2", "Kabuki 2");
    this.Text("Autodoc-Bay-northside_hiddencanal", "Northside Hidden Canal");
    this.Text("Autodoc-Bay-northside1", "Northside 1");
    this.Text("Autodoc-Bay-northside2", "Northside 2");
    this.Text("Autodoc-Bay-northside3", "Northside 3");
    this.Text("Autodoc-Bay-littlechina1", "Little China 1");
    this.Text("Autodoc-Bay-littlechina2", "Little China 2");
    this.Text("Autodoc-Bay-japantown1", "Japantown 1");
    this.Text("Autodoc-Bay-japantown2", "Japantown 2");
    this.Text("Autodoc-Bay-downtown1", "Downtown 1");
    this.Text("Autodoc-Bay-downtown2", "Downtown 2");
    this.Text("Autodoc-Bay-downtown3", "Downtown 3");
    this.Text("Autodoc-Bay-glen1", "The Glen 1");
    this.Text("Autodoc-Bay-glen2", "The Glen 2");
    this.Text("Autodoc-Bay-glen3", "The Glen 3");
    this.Text("Autodoc-Bay-vistadelrey1", "Vista del Rey 1");
    this.Text("Autodoc-Bay-vistadelrey2", "Vista del Rey 2");
    this.Text("Autodoc-Bay-wellsprings1", "Wellsprings 1");
    this.Text("Autodoc-Bay-coastview1", "Coastview 1");
    this.Text("Autodoc-Bay-arroyo1", "Arroyo 1");
    this.Text("Autodoc-Bay-arroyo2", "Arroyo 2");
    this.Text("Autodoc-Bay-arroyo3", "Arroyo 3");
    this.Text("Autodoc-Bay-arroyo4", "Arroyo 4");
    this.Text("Autodoc-Bay-ranchocoronado1", "Rancho Coronado 1");
    this.Text("Autodoc-Bay-ranchocoronado2", "Rancho Coronado 2");
    this.Text("Autodoc-Bay-ranchocoronado3", "Rancho Coronado 3");
    this.Text("Autodoc-Bay-badlands1", "Badlands 1");
    this.Text("Autodoc-Bay-badlands2", "Badlands 2");
    this.Text("Autodoc-Bay-badlands3", "Badlands 3");
    this.Text("Autodoc-Choice-Repair", "Fix her up.");
    this.Text("Autodoc-Choice-Haggle", "Cut me a deal, I know my way around an engine.");
    this.Text("Autodoc-Choice-Leave", "Not today.");
    this.Text("Autodoc-Choice-NothingToFix", "She's running fine. Nothing to fix.");
    this.Text("Autodoc-Msg-NoMoney", "Not enough eddies for the repair.");
    this.Text("Autodoc-Msg-Blocked", "This one needs new parts, and I can't get them here right now. Try another garage.");
    this.Text("Autodoc-Msg-ParkedOutFront", "Parked it out front for you, choom.");
    this.Text("Autodoc-Msg-Failed", "Couldn't get her back, choom. No charge. Call her from your garage.");
  }
}

public abstract class AutodocText {
  public static func Get(key: String) -> String {
    return LocalizationSystem.GetInstance(GetGameInstance()).GetText(key);
  }
}
