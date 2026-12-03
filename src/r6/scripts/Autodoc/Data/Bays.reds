module Autodoc

// One repair spot. Position is where the car stands; yaw is its heading.
public struct AutodocBay {
  let id: TweakDBID;
  let nameKey: String;
  let position: Vector4;
  let yaw: Float;
  let radius: Float;
}

public abstract class AutodocBays {
  public static func DefaultRadius() -> Float {
    return 4.0;
  }

  // Roads stack up in Night City: a car further above or below is on another level.
  public static func MaxHeightGap() -> Float {
    return 5.0;
  }

  // Reads every bay listed in TweakDB flat Autodoc.Bays.list (see r6/tweaks/Autodoc/bays.yaml).
  // Entries with no position or a radius <= 0 are skipped with one log line each.
  public static func Load() -> array<AutodocBay> {
    let bays: array<AutodocBay>;
    let ids = FromVariant<array<TweakDBID>>(TweakDBInterface.GetFlat(t"Autodoc.Bays.list"));
    for id in ids {
      let bay: AutodocBay;
      if AutodocBays.TryRead(id, bay) {
        ArrayPush(bays, bay);
      }
    }
    AutodocLog.Debug("loaded " + IntToString(ArraySize(bays)) + " bays");
    return bays;
  }

  private static func TryRead(id: TweakDBID, out bay: AutodocBay) -> Bool {
    let name = TDBID.ToStringDEBUG(id);
    let posFlat = TweakDBInterface.GetFlat(id + t".position");
    if NotEquals(VariantTypeName(posFlat), n"Vector3") {
      AutodocLog.Info("skipping bay " + name + ": no position");
      return false;
    }
    let radius = AutodocBays.DefaultRadius();
    let radiusFlat = TweakDBInterface.GetFlat(id + t".radius");
    if Equals(VariantTypeName(radiusFlat), n"Float") {
      radius = FromVariant<Float>(radiusFlat);
    }
    if radius <= 0.0 {
      AutodocLog.Info("skipping bay " + name + ": radius must be above 0");
      return false;
    }
    let p = FromVariant<Vector3>(posFlat);
    bay = new AutodocBay(
      id,
      TweakDBInterface.GetString(id + t".nameKey", ""),
      new Vector4(p.X, p.Y, p.Z, 1.0),
      TweakDBInterface.GetFloat(id + t".yaw", 0.0),
      radius
    );
    return true;
  }

  // Index of the nearest bay on pos's level whose flat (2D) distance is within its radius; -1 if none.
  public static func FindAt(bays: array<AutodocBay>, pos: Vector4) -> Int32 {
    let best = -1;
    let bestDist = 0.0;
    let i = 0;
    while i < ArraySize(bays) {
      let d = Vector4.Distance2D(bays[i].position, pos);
      let sameLevel = AbsF(bays[i].position.Z - pos.Z) <= AutodocBays.MaxHeightGap();
      if sameLevel && d <= bays[i].radius && (best == -1 || d < bestDist) {
        best = i;
        bestDist = d;
      }
      i += 1;
    }
    return best;
  }
}
