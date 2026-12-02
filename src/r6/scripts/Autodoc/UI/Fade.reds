module Autodoc

// A black full-screen overlay on the HUD layer that fades in and out smoothly
// (the vanilla ripperdoc blackout is an instant cut). Widgets are not saved, so a
// load always starts without it.
public class AutodocFade {
  private let overlay: wref<inkRectangle>;

  public func Out(seconds: Float) -> Void {
    this.Animate(0.0, 1.0, seconds);
  }

  public func In(seconds: Float) -> Void {
    this.Animate(1.0, 0.0, seconds);
  }

  public func Clear() -> Void {
    if IsDefined(this.overlay) {
      this.overlay.SetOpacity(0.0);
      this.overlay.SetVisible(false);
    }
  }

  private func Animate(from: Float, to: Float, seconds: Float) -> Void {
    let rect = this.Ensure();
    if !IsDefined(rect) {
      return;
    }
    rect.SetVisible(true);
    rect.SetOpacity(from);
    let def = new inkAnimDef();
    let fade = new inkAnimTransparency();
    fade.SetStartTransparency(from);
    fade.SetEndTransparency(to);
    fade.SetDuration(seconds);
    def.AddInterpolator(fade);
    rect.PlayAnimation(def);
  }

  private func Ensure() -> wref<inkRectangle> {
    if IsDefined(this.overlay) {
      return this.overlay;
    }
    let ink = GameInstance.GetInkSystem();
    if !IsDefined(ink) {
      return null;
    }
    let layer = ink.GetLayer(n"inkHUDLayer");
    if !IsDefined(layer) {
      return null;
    }
    let window = layer.GetVirtualWindow();
    if !IsDefined(window) {
      return null;
    }
    let rect = new inkRectangle();
    rect.SetName(n"AutodocFade");
    rect.SetAnchor(inkEAnchor.Fill);
    rect.SetSize(new Vector2(10000.0, 10000.0));
    rect.SetTintColor(new HDRColor(0.0, 0.0, 0.0, 1.0));
    rect.SetOpacity(0.0);
    rect.Reparent(window);
    this.overlay = rect;
    return rect;
  }
}
