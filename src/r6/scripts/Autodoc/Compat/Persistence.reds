module Autodoc

// Improved Vehicle Persistence keeps parked cars out of V's garage list. Its
// ReleaseForSelection() hands a car back exactly as picking it in the vehicle
// menu does. Compiled only when IVP is installed.

@if(ModuleExists("VehiclePersistence.System"))
import VehiclePersistence.System.*

@if(ModuleExists("VehiclePersistence.System"))
public func AutodocReleaseFromPersistence(gi: GameInstance, recordID: TweakDBID) -> Bool {
  let ivp = PersistentVehicleSystem.GetInstance(gi);
  return IsDefined(ivp) && ivp.ReleaseForSelection(recordID);
}

@if(!ModuleExists("VehiclePersistence.System"))
public func AutodocReleaseFromPersistence(gi: GameInstance, recordID: TweakDBID) -> Bool {
  return false;
}
