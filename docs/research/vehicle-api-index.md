# Vehicle script API index

Generated 2026-12-02 from the game's REDmod script sources (`<game>/tools/redmod/scripts/core`). Every function/event in the vehicle scripts, grouped by keyword. `import` = implemented in the engine (C++), callable from redscript. `private`/`protected` ones are still reachable from an `@addMethod` / `@wrapMethod` on the same class.

Damage-relevant findings and what Autodoc uses are in the design doc (`docs/superpowers/specs/2026-11-30-autodoc-design.md`, sections *Vehicle API survey*, *Repair research results*, *REDmod data findings*).

## `vehicleComponent.script` (354 entries)

### Damage, destruction & repair

- `VehicleComponent.OnGameDetach()` — private function, line 94
- `VehicleComponent.IsDestroyed(gi : GameInstance, vehicleID : EntityID) : Bool` — public function, line 108
- `VehicleComponent.HasFlatTire(gi : GameInstance, vehicleID : EntityID) : Bool` — public function, line 119
- `VehicleComponent.ToggleVehicleWindow(gi : GameInstance, vehicle : weak< VehicleObject >, slotID : MountingSlotId, toggle : Bool, optional speed : CName) : Bool` — public function, line 1507
- `VehicleComponent.OnExplodeEvent(evt : VehicleExplodeEvent)` — protected event, line 2437
- `VehicleComponent.DamagePassengerInCollision(passenger : weak< GameObject >, instigator : weak< GameObject >, hitDirection : Vector4)` — private function, line 2464
- `VehicleComponent.OnToggleBrokenTireEvent(evt : VehicleToggleBrokenTireEvent)` — protected event, line 2525
- `VehicleComponent.ShouldVisualDestructionBeSet()` — private function, line 2552
- `VehicleComponent.VehicleVisualDestructionSetup()` — private function, line 2562
- `VehicleComponent.OnVehicleQuestVisualDestructionEvent(evt : VehicleQuestVisualDestructionEvent)` — protected event, line 2591
- `VehicleComponent.LoadExplodedState()` — private function, line 2771
- `VehicleComponent.SetupThrusterFX()` — private function, line 2789
- `VehicleComponent.ExplodeVehicle(instigator : weak< GameObject >)` — private function, line 3108
- `VehicleComponent.SendExplodedAIEvent()` — private function, line 3176
- `VehicleComponent.OnVehicleExternalWindowRequestEvent(evt : VehicleExternalWindowRequestEvent)` — protected event, line 3816
- `VehicleComponent.OnVehicleWindowOpen(evt : VehicleWindowOpen)` — protected event, line 3838
- `VehicleComponent.OnVehicleWindowClose(evt : VehicleWindowClose)` — protected event, line 3843
- `VehicleComponent.EvaluateWindowReaction(doorID : CName, speed : CName)` — protected function, line 3848
- `VehicleComponent.SetWindowAnimFeatureData(door : EVehicleDoor, state : EVehicleWindowState)` — protected function, line 3894
- `VehicleComponent.PlaySummonArrivalSFX()` — private function, line 4155
- `VehicleComponent.OnGridDestruction(evt : VehicleGridDestructionEvent)` — protected event, line 4245
- `VehicleComponent.ForceAboutToExplodeState()` — public function, line 4532
- `VehicleComponent.UpdateDamageEngineEffects()` — private function, line 4548
- `VehicleComponent.RepairVehicle()` — private function, line 4623
- `VehicleComponent.OnVehicleRepairEvent(re : VehicleRepairEvent)` — protected event, line 4635
- `VehicleComponent.DestroyRandomWindow()` — private function, line 4656
- `VehicleComponent.TutorialCarDamageFact()` — private function, line 4670
- `VehicleComponent.BreakAllDamageStageFX(optional auxillaryFX : Bool)` — private function, line 4680
- `VehicleComponent.SendDestructionDataToGraph(gridID : Int32, gridState : Float)` — private function, line 4695
- `VehicleComponent.DetermineAdditionalEngineFX(gridID : Int32, gridState : Float)` — private function, line 4756
- `VehicleComponent.EvaluateDamageLevel(destruction : Float) : Int32` — private function, line 4786
- `VehicleComponent.OnVehicleDamageStageTurnOffEvent(evt : VehicleDamageStageTurnOffEvent)` — protected event, line 4810
- `VehicleComponent.OnVehicleOnPartDetached(evt : VehicleOnPartDetachedEvent)` — protected event, line 4834
- `VehicleComponent.DestroyMappin()` — public function, line 5066
- `VehicleComponent.SignalDamageToVehicleVisualCustomization()` — private function, line 5690
- `VehicleComponent.CheckAboutToExplodeStateOnFlip()` — private function, line 6025
- `VehicleComponent.ApplyVehicleDOT(optional type : CName)` — protected function, line 6053
- `VehicleComponent.RemoveVehicleDOT()` — protected function, line 6074
- `VehicleComponent.OnVehicleQuestWindowDestructionEvent(evt : VehicleQuestWindowDestructionEvent)` — protected event, line 6093
- `VehicleComponent.DestroyObjectActionsCallbackController()` — private function, line 6182
- `VehicleComponent.DestroyQuickHackMappin()` — private function, line 6313

### Doors, windows & interactions

- `VehicleComponent.IsDriverSeatOccupiedByDeadNPC(gi : GameInstance, vehicleID : EntityID) : Bool` — public function, line 468
- `VehicleComponent.IsMountedToVehicleWithDriverSeatOccupiedByDeadNPC(gi : GameInstance, passengerID : EntityID) : Bool` — public function, line 475
- `VehicleComponent.GetSeats(gi : GameInstance, vehicle : weak< VehicleObject >, out seats : array< weak< VehicleSeat_Record > >) : Bool` — public function, line 1393
- `VehicleComponent.GetSeatsStatus(gi : GameInstance, vehicle : weak< VehicleObject >, out totalSeatSlots : Int32, out occupiedSeatSlots : Int32, out reservedSlots : Int32)` — public function, line 1439
- `VehicleComponent.OpenDoor(vehicle : weak< VehicleObject >, vehicleSlotID : MountingSlotId, optional delay : Float) : Bool` — public function, line 1550
- `VehicleComponent.CloseDoor(vehicle : weak< VehicleObject >, vehicleSlotID : MountingSlotId) : Bool` — public function, line 1580
- `VehicleComponent.OnVehicleSeatReservationEvent(evt : VehicleSeatReservationEvent)` — protected event, line 1949
- `VehicleComponent.DetermineInteractionState()` — protected function, line 1956
- `VehicleComponent.DetermineInteractionState(layerName : CName)` — protected function, line 1974
- `VehicleComponent.EvaluateInteractions()` — private function, line 2618
- `VehicleComponent.ToggleInitialVehDoorInteractions()` — private function, line 2628
- `VehicleComponent.EvaluateTrunkAndHoodInteractions()` — private function, line 2642
- `VehicleComponent.EvaluateTrunkInteractions()` — private function, line 2651
- `VehicleComponent.EvaluateHoodInteractions()` — private function, line 2656
- `VehicleComponent.ToggleVehReadyInteractions(toggle : Bool, optional layer : CName)` — protected function, line 2661
- `VehicleComponent.EvaluateDoorState()` — private function, line 2677
- `VehicleComponent.SetDoorAnimFeatureData(door : EVehicleDoor, state : VehicleDoorState)` — protected function, line 2690
- `VehicleComponent.OnInteractionActivated(evt : InteractionActivationEvent)` — protected event, line 2920
- `VehicleComponent.OnInteractionUsed(evt : InteractionChoiceEvent)` — protected event, line 2952
- `VehicleComponent.EvaluatePanzerInteractions()` — protected function, line 2958
- `VehicleComponent.GetAnyDoorAvailable(optional checkOccupied : Bool) : Bool` — private function, line 3032
- `VehicleComponent.ToggleInteraction(layer : CName, toggle : Bool)` — private function, line 3090
- `VehicleComponent.OnVehicleQuestDoorLocked(evt : VehicleQuestDoorLocked)` — protected event, line 3672
- `VehicleComponent.OnVehicleDoorInteraction(evt : VehicleDoorInteraction)` — protected event, line 3674
- `VehicleComponent.OnVehicleDoorOpen(evt : VehicleDoorOpen)` — protected event, line 3685
- `VehicleComponent.OnVehicleDoorClose(evt : VehicleDoorClose)` — protected event, line 3704
- `VehicleComponent.GetVehicleDoorEnum(out door : EVehicleDoor, doorName : CName) : Bool` — protected function, line 3709
- `VehicleComponent.OnVehicleDoorInteractionStateChange(evt : VehicleDoorInteractionStateChange)` — protected event, line 3721
- `VehicleComponent.EvaluateDoorReaction(doorID : CName, immediate : Bool, doorState : VehicleDoorState)` — protected function, line 3728
- `VehicleComponent.OnVehicleExternalDoorRequestEvent(evt : VehicleExternalDoorRequestEvent)` — protected event, line 3806
- `VehicleComponent.EvaluateWindowState()` — private function, line 3881
- `VehicleComponent.OnToggleDoorInteractionEvent(evt : ToggleDoorInteractionEvent)` — protected event, line 3907
- `VehicleComponent.CloseSelectedDoors(const doors : ref< array< CName > >)` — private function, line 5325
- `VehicleComponent.VisualCustomizationBlockedNotification(message : String, optional messageType : SimpleMessageType)` — public function, line 5957
- `VehicleComponent.ToggleRaceClock(toggle : Bool)` — private function, line 6143
- `VehicleComponent.OnVehicleRaceClockUpdateEvent(evt : VehicleRaceClockUpdateEvent)` — protected event, line 6159
- `VehicleComponent.OnSetIgnoreAutoDoorCloseEvent(evt : SetIgnoreAutoDoorCloseEvent)` — protected event, line 6216

### Visual customization (CrystalCoat) & appearance

- `VehicleComponent.OnVehicleLightQuestChangeColorEvent(evt : VehicleLightQuestChangeColorEvent)` — protected event, line 4996
- `VehicleComponent.GetIsVehicleVisualCustomizationEnabled() : Bool` — public function, line 5631
- `VehicleComponent.GetIsVehicleVisualCustomizationTeaser() : Bool` — public function, line 5653
- `VehicleComponent.GetVisualCustomizationUpdateRequired() : Bool` — public function, line 5663
- `VehicleComponent.GetVisualCustomizationUpToDate() : Bool` — public function, line 5673
- `VehicleComponent.PlayVehicleVisialCustomisationCollisionGlitch()` — private function, line 5680
- `VehicleComponent.EnableCustomizableAppearance(val : Bool)` — public function, line 5701
- `VehicleComponent.OnExecuteVehicleVisualCustomizationEvent(evt : ExecuteVehicleVisualCustomizationEvent)` — protected event, line 5739
- `VehicleComponent.ExecuteVehicleVisualCustomization(set : Bool, reset : Bool, instant : Bool)` — private function, line 5748
- `VehicleComponent.DisableCurrentCustomization()` — public function, line 5778
- `VehicleComponent.PlayVehicleVisualCustomizationShader(play : Bool, optional instant : Bool, optional affectRims : Bool)` — public function, line 5789
- `VehicleComponent.OnNewVehicleVisualCustomization(evt : NewVehicleVisualCustomizationTemplateEvent)` — protected event, line 5821
- `VehicleComponent.ApplyVehicleVisualCustomizationTemplate(template : VehicleVisualCustomizationTemplate, isInstant : Bool)` — protected function, line 5830
- `VehicleComponent.PackColorForEffect(color : Color) : Float` — public function, line 5882
- `VehicleComponent.ProcessHeatLevelOnVisualCustomization(previousTemplate : VehicleVisualCustomizationTemplate, newTemplate : VehicleVisualCustomizationTemplate)` — public function, line 5898
- `VehicleComponent.IsColorChangeLargeEnoughForPolice(colorA : Color, colorB : Color) : Bool` — private function, line 5939
- `VehicleComponent.GetCurrentAppearanceColorTemplate() : VehicleVisualCustomizationTemplate` — public function, line 5970
- `VehicleComponent.CanApplyTemplateOnVehicle(template : VehicleVisualCustomizationTemplate, optional ignoreAlreadyApplied : Bool) : Bool` — public function, line 6002

### Spawn, summon, ownership & garage

- `VehicleComponent.GetOwnerVehicleSpeed(gi : GameInstance, owner : weak< GameObject >) : Float` — public function, line 218
- `VehicleComponent.PlayerPassengerHasGodModeFromCheatSystem(gi : GameInstance, vehicleID : EntityID, gmType : gameGodModeType) : Bool` — public function, line 515
- `VehicleComponent.HasPassengersWithThreatOnPlayer(gi : GameInstance, vehicleID : EntityID) : Bool` — public function, line 685
- `VehicleComponent.TogglePlayerHitShapesForPanzer(mountedPlayer : PlayerPuppet, enable : Bool)` — private function, line 3551
- `VehicleComponent.MountBodyToPlayer(npcBody : weak< GameObject >)` — private function, line 4034
- `VehicleComponent.OnVehiclePlayerTrunk(evt : VehiclePlayerTrunk)` — protected event, line 4087
- `VehicleComponent.OnSummonStartedEvent(evt : SummonStartedEvent)` — protected event, line 4128
- `VehicleComponent.OnSummonFinishedEvent(evt : SummonFinishedEvent)` — protected event, line 4144
- `VehicleComponent.IsPlayerVehicle()` — private function, line 4199
- `VehicleComponent.SendPoliceJustLostPlayerSearchCommand(vehicle : weak< WheeledObject >)` — private function, line 6233

### Mounting & passengers

- `VehicleComponent.GetPassengersSlotNames(slotNames : ref< array< CName > >)` — public function, line 156
- `VehicleComponent.IsDriverSlot(slotId : CName) : Bool` — public function, line 165
- `VehicleComponent.GetDriverSlotID() : MountingSlotId` — public function, line 190
- `VehicleComponent.GetFrontPassengerSlotID() : MountingSlotId` — public function, line 197
- `VehicleComponent.GetBackLeftPassengerSlotID() : MountingSlotId` — public function, line 204
- `VehicleComponent.GetBackRightPassengerSlotID() : MountingSlotId` — public function, line 211
- `VehicleComponent.IsMountedToVehicle(gi : GameInstance, owner : weak< GameObject >) : Bool` — public function, line 236
- `VehicleComponent.IsMountedToVehicle(gi : GameInstance, ownerID : EntityID) : Bool` — public function, line 245
- `VehicleComponent.IsMountedToProvidedVehicle(gi : GameInstance, ownerID : EntityID, vehicle : weak< VehicleObject >) : Bool` — public function, line 259
- `VehicleComponent.IsDriver(gi : GameInstance, owner : weak< GameObject >) : Bool` — public function, line 279
- `VehicleComponent.IsDriver(gi : GameInstance, ownerID : EntityID) : Bool` — public function, line 288
- `VehicleComponent.GetDriver(gi : GameInstance, vehicle : weak< VehicleObject >, vehicleID : EntityID) : weak< GameObject >` — public function, line 448
- `VehicleComponent.GetDriverMounted(gi : GameInstance, vehicleID : EntityID) : weak< GameObject >` — public function, line 496
- `VehicleComponent.HasActiveDriver(gi : GameInstance, vehicle : weak< VehicleObject >, vehicleID : EntityID) : Bool` — public function, line 589
- `VehicleComponent.HasActiveDriverMounted(gi : GameInstance, vehicleID : EntityID) : Bool` — public function, line 600
- `VehicleComponent.QueueEventToAllPassengersRandomly(gi : GameInstance, id : EntityID, evt : Event, min : Float, max : Float) : Bool` — public function, line 611
- `VehicleComponent.QueueEventToPassenger(gi : GameInstance, vehicleID : EntityID, slotID : MountingSlotId, evt : Event, optional delay : Float, optional randomDelay : Bool) : Bool` — public function, line 638
- `VehicleComponent.QueueEventToPassenger(gi : GameInstance, vehicle : weak< VehicleObject >, slotID : MountingSlotId, evt : Event, optional delay : Float, optional randomDelay : Bool) : Bool` — public function, line 676
- `VehicleComponent.GetAllPassengers(gi : GameInstance, vehicleID : EntityID, includeTrunkBody : Bool, passengers : ref< array< weak< GameObject > > >)` — public function, line 703
- `VehicleComponent.QueueEventToAllPassengers(gi : GameInstance, vehicleID : EntityID, evt : Event, optional delay : Float, optional randomDelay : Bool) : Bool` — public function, line 731
- `VehicleComponent.QueueEventToAllPassengers(gi : GameInstance, vehicle : weak< VehicleObject >, evt : Event, optional delay : Float, optional randomDelay : Bool) : Bool` — public function, line 769
- `VehicleComponent.QueueEventToAllNonFriendlyAggressivePassengers(gi : GameInstance, vehicleID : EntityID, evt : Event, optional delay : Float) : Bool` — public function, line 778
- `VehicleComponent.QueueEventToPassengers(gi : GameInstance, vehicleID : EntityID, evt : Event, const passengers : ref< array< weak< GameObject > > >, optional delay : Bool, optional maxDelayAmount : Float) : Bool` — public function, line 810
- `VehicleComponent.QueueExitEventToAllNonFriendlyActivePassengers(gi : GameInstance, vehicleID : EntityID, executionOwner : GameObject, optional broadcastHijack : Bool, optional delay : Bool) : Bool` — public function, line 842
- `VehicleComponent.QueueHijackExitEventToInactiveDriver(gi : GameInstance, vehicle : weak< VehicleObject >) : Bool` — public function, line 908
- `VehicleComponent.CheckIfPassengersCanLeaveCar(gi : GameInstance, vehicleID : EntityID, passengersCanLeaveCar : ref< array< weak< GameObject > > >, passengersCantLeaveCar : ref< array< weak< GameObject > > >)` — public function, line 925
- `VehicleComponent.IsAnyPassengerCrowd(gi : GameInstance, vehicle : weak< VehicleObject >) : Bool` — public function, line 952
- `VehicleComponent.IsSlotOccupiedByActivePassenger(gi : GameInstance, vehicleID : EntityID, slotName : CName) : Bool` — public function, line 1035
- `VehicleComponent.IsSlotOccupiedByActivePassenger(gi : GameInstance, vehicleID : EntityID, vehicleSlotID : MountingSlotId) : Bool` — public function, line 1050
- `VehicleComponent.HasOnlyOneActivePassenger(gi : GameInstance, vehicleID : EntityID) : Bool` — public function, line 1071
- `VehicleComponent.GetNumberOfActivePassengers(gi : GameInstance, vehicleID : EntityID, out activePassangers : Int32) : Bool` — public function, line 1085
- `VehicleComponent.HasAnyPreventionPassengers(vehicle : weak< VehicleObject >) : Bool` — public function, line 1106
- `VehicleComponent.HasAnyActivePassengers(gi : GameInstance, vehicleID : EntityID) : Bool` — public function, line 1120
- `VehicleComponent.SetAnimsetOverrideForPassenger(passenger : weak< GameObject >, value : Float) : array< CName >` — public function, line 1186
- `VehicleComponent.SetAnimsetOverrideForPassenger(passenger : weak< GameObject >, vehicleID : EntityID, slotName : CName, value : Float) : array< CName >` — public function, line 1202
- `VehicleComponent.GetAttitudeOfPassenger(gi : GameInstance, ownerID : EntityID, slotID : MountingSlotId, out attitude : EAIAttitude) : Bool` — public function, line 1285
- `VehicleComponent.PushVehicleNPCDataToAllPassengers(gi : GameInstance, id : EntityID)` — private function, line 1335
- `VehicleComponent.GetMountedSlotName(gi : GameInstance, owner : weak< GameObject >, out slotName : CName) : Bool` — public function, line 1381
- `VehicleComponent.OnMountingEvent(evt : MountingEvent)` — protected event, line 1615
- `VehicleComponent.OnUnmountingEvent(evt : UnmountingEvent)` — protected event, line 1734
- `VehicleComponent.OnPreventionPassengerDeath(deadEntityID : EntityID)` — public function, line 1828
- `VehicleComponent.OnVehicleFinishedMountingEvent(evt : VehicleFinishedMountingEvent)` — protected event, line 1838
- `VehicleComponent.OnVehicleStartedUnmountingEvent(evt : VehicleStartedUnmountingEvent)` — protected event, line 1868
- `VehicleComponent.OnVehicleStartedMountingEvent(evt : VehicleStartedMountingEvent)` — protected event, line 1891
- `VehicleComponent.SendVehicleStartedUnmountingEventToPS(isMounting : Bool, slotID : CName, character : GameObject)` — protected function, line 1909
- `VehicleComponent.GetIsMounted() : Bool` — protected function, line 1992
- `VehicleComponent.OnVehicleNotifyPassengersOfCollision(evt : VehicleNotifyPassengersOfCollision)` — protected event, line 2444
- `VehicleComponent.KillPassengers(instigator : weak< GameObject >)` — protected function, line 3184
- `VehicleComponent.HasPreventionPassenger() : Bool` — public function, line 3584
- `VehicleComponent.UnregisterPreventionPassengerCallbacks(gi : GameInstance, vehicleID : EntityID)` — private function, line 3623
- `VehicleComponent.OnVehicleForceOccupantOut(evt : VehicleForceOccupantOut)` — protected event, line 3657
- `VehicleComponent.MountNpcBodyToTrunk()` — public function, line 3979
- `VehicleComponent.MountEntityToSlot(parentID : EntityID, childId : EntityID, slot : CName)` — protected function, line 4048
- `VehicleComponent.UnmountTrunkBody()` — private function, line 4069
- `VehicleComponent.QueueLethalVehicleImpactToAllNonFriendlyAggressivePassengers(sourceName : CName) : Bool` — private function, line 5592
- `VehicleComponent.OnVehicleForceDriverReadyEvent(evt : VehicleForceDriverReadyEvent)` — protected event, line 6135

### Lights, radio, sound

- `VehicleComponent.OnVehicleLightSetupEvent(evt : VehicleLightSetupEvent)` — protected event, line 2703
- `VehicleComponent.EnableRadio()` — private function, line 4640
- `VehicleComponent.DisableRadio()` — private function, line 4648
- `VehicleComponent.OnVehicleRadioStationInitialized(evt : VehicleRadioStationInitialized)` — protected event, line 4882
- `VehicleComponent.OnRadioToggleEvent(evt : RadioToggleEvent)` — protected event, line 4889
- `VehicleComponent.OnVehicleRadioEvent(evt : VehicleRadioEvent)` — protected event, line 4916
- `VehicleComponent.OnVehicleRadioTierEvent(evt : VehicleRadioTierEvent)` — protected event, line 4969
- `VehicleComponent.OnVehicleLightQuestToggleEvent(evt : VehicleLightQuestToggleEvent)` — protected event, line 4985
- `VehicleComponent.OnVehicleCycleHeadLightsEvent(evt : VehicleCycleLightsEvent)` — protected event, line 5003
- `VehicleComponent.OnVehicleQuestSirenEvent(evt : VehicleQuestSirenEvent)` — protected event, line 5008
- `VehicleComponent.IsRadioEnabled(game : GameInstance) : Bool` — protected function, line 5474
- `VehicleComponent.OnVehicleQuestHornEvent(evt : VehicleQuestHornEvent)` — protected event, line 5494
- `VehicleComponent.OnVehicleDelayedQuestHornEvent(evt : VehicleQuestDelayedHornEvent)` — protected event, line 5509
- `VehicleComponent.OnVehicleHornProbEvent(evt : VehicleHornProbsEvent)` — protected event, line 5519
- `VehicleComponent.OnVehicleHornOffDelayEvent(evt : VehicleHornOffDelayEvent)` — protected event, line 5541
- `VehicleComponent.ToggleVehicleHorn(state : Bool, optional isPolice : Bool)` — private function, line 5547
- `VehicleComponent.ToggleLightsAndSirens(lights : Bool, sirens : Bool)` — public function, line 5552
- `VehicleComponent.ToggleSiren(lights : Bool, sounds : Bool)` — protected function, line 5557
- `VehicleComponent.OnVehicleSirenDelayEvent(evt : VehicleSirenDelayEvent)` — protected event, line 5587

### Physics, movement & state

- `VehicleComponent.CanBeDriven(gi : GameInstance, ownerID : EntityID) : Bool` — public function, line 542
- `VehicleComponent.CanBeDriven(gi : GameInstance, vehicle : weak< VehicleObject >) : Bool` — public function, line 552
- `VehicleComponent.IsSlotAvailable(gi : GameInstance, vehicle : weak< VehicleObject >, slotName : CName) : Bool` — public function, line 973
- `VehicleComponent.IsVehicleParked() : Bool` — public function, line 1181
- `VehicleComponent.GetFirstAvailableSlot(gi : GameInstance, vehicle : weak< VehicleObject >, out slotName : CName) : Bool` — public function, line 1420
- `VehicleComponent.SendAIEvent(eventName : CName)` — private function, line 1808
- `VehicleComponent.SetSteeringLimitAnimFeature(limit : Int32)` — protected function, line 1919
- `VehicleComponent.VehicleDefaultStateSetup()` — private function, line 2014
- `VehicleComponent.CreateAndSendDefaultStateEvent(door : EVehicleDoor, state : EQuestVehicleDoorState)` — private function, line 2346
- `VehicleComponent.OnForceBrakesQuickhackEvent(evt : VehicleForceBrakesQuickhackEvent)` — protected event, line 2385
- `VehicleComponent.NotifyAutodriveOfQuickhackChange()` — private function, line 2401
- `VehicleComponent.OnAIVehicleDisabledEvent(evt : AIVehicleDisabledEvent)` — protected event, line 2542
- `VehicleComponent.GetVehicleStateForScanner() : String` — public function, line 2993
- `VehicleComponent.GetAnySlotAvailable(optional checkOccupied : Bool) : Bool` — private function, line 3010
- `VehicleComponent.OnChangeState(evt : vehicleChangeStateEvent)` — protected event, line 3317
- `VehicleComponent.OnActionEngineering(evt : ActionEngineering)` — protected event, line 3667
- `VehicleComponent.SendParkEvent(park : Bool)` — private function, line 4974
- `VehicleComponent.SetupVehicleSpeedBBListener()` — protected function, line 5211
- `VehicleComponent.UnregisterVehicleSpeedBBListener()` — protected function, line 5221
- `VehicleComponent.OnVehicleSpeedChange(speed : Float)` — protected function, line 5263
- `VehicleComponent.OnVehicleQuestToggleEngineEvent(evt : VehicleQuestToggleEngineEvent)` — protected event, line 6197

### Other

- `VehicleComponent.OnGameAttach()` — private function, line 68
- `VehicleComponent.IsSameSlot(slotId1 : CName, slotId2 : CName) : Bool` — public function, line 174
- `VehicleComponent.GetVehicle(gi : GameInstance, owner : weak< GameObject >, out vehicle : weak< GameObject >) : Bool` — public function, line 316
- `VehicleComponent.GetVehicle(gi : GameInstance, owner : weak< GameObject >, out vehicle : weak< VehicleObject >) : Bool` — public function, line 331
- `VehicleComponent.GetVehicle(gi : GameInstance, ownerID : EntityID, out vehicle : weak< VehicleObject >) : Bool` — public function, line 340
- `VehicleComponent.GetVehicleFromID(gi : GameInstance, vehicleID : EntityID, out vehicle : weak< VehicleObject >) : Bool` — public function, line 357
- `VehicleComponent.GetVehicleID(gi : GameInstance, owner : weak< GameObject >, out vehicleID : EntityID) : Bool` — public function, line 371
- `VehicleComponent.GetVehicleID(gi : GameInstance, ownerID : EntityID, out vehicleID : EntityID) : Bool` — public function, line 380
- `VehicleComponent.GetVehicleRecord(gi : GameInstance, owner : weak< GameObject >, out vehicleRecord : Vehicle_Record) : Bool` — public function, line 395
- `VehicleComponent.GetVehicleRecord(gi : GameInstance, ownerID : EntityID, out vehicleRecord : Vehicle_Record) : Bool` — public function, line 404
- `VehicleComponent.GetVehicleRecord(vehicle : weak< VehicleObject >, out vehicleRecord : Vehicle_Record) : Bool` — public function, line 419
- `VehicleComponent.GetVehicleRecordFromID(gi : GameInstance, vehicleID : EntityID, out vehicleRecord : Vehicle_Record) : Bool` — public function, line 433
- `VehicleComponent.HasActiveAutopilot(gi : GameInstance, vehicle : weak< VehicleObject >) : Bool` — public function, line 561
- `VehicleComponent.HasActiveAutopilot(gi : GameInstance, ownerID : EntityID) : Bool` — public function, line 570
- `VehicleComponent.IsExecutingAnyCommand(gi : GameInstance, vehicle : weak< VehicleObject >) : Bool` — public function, line 580
- `VehicleComponent.IsSlotOccupied(gi : GameInstance, vehicleID : EntityID, slotName : CName) : Bool` — public function, line 990
- `VehicleComponent.IsSlotOccupied(gi : GameInstance, vehicleID : EntityID, vehicleSlotID : MountingSlotId) : Bool` — public function, line 1005
- `VehicleComponent.IsSlotOccupiedByOtherEntity(gi : GameInstance, vehicleID : EntityID, vehicleSlotID : MountingSlotId, expectedEntity : EntityID) : Bool` — public function, line 1020
- `VehicleComponent.IsVehicleOccupied(gi : GameInstance, vehicle : weak< VehicleObject >) : Bool` — public function, line 1141
- `VehicleComponent.IsVehicleOccupiedByHostile(vehicleID : EntityID, passenger : weak< GameObject >) : Bool` — public function, line 1152
- `VehicleComponent.CheckVehicleDesiredTag(vehicle : weak< VehicleObject >, desiredTag : CName) : Bool` — public function, line 1242
- `VehicleComponent.CheckVehicleDesiredTag(gi : GameInstance, owner : weak< GameObject >, desiredTag : CName) : Bool` — public function, line 1258
- `VehicleComponent.GetVehicleType(gi : GameInstance, owner : weak< GameObject >, type : ref< String >) : Bool` — public function, line 1272
- `VehicleComponent.GetVehicleNPCData(gi : GameInstance, owner : GameObject, out vehicleNPCData : AnimFeature_VehicleNPCData) : Bool` — private function, line 1299
- `VehicleComponent.PushVehicleNPCData(gi : GameInstance, passenger : weak< GameObject >)` — private function, line 1355
- `VehicleComponent.HasSlot(gi : GameInstance, vehicle : weak< VehicleObject >, slotName : CName) : Bool` — public function, line 1363
- `VehicleComponent.GetNumberOfOccupiedSlots(gi : GameInstance, vehicle : weak< VehicleObject >) : Int32` — public function, line 1463
- `VehicleComponent.GetVehicleDataPackage(gi : GameInstance, vehicle : weak< VehicleObject >, out vehDataPackage : weak< VehicleDataPackage_Record >) : Bool` — public function, line 1484
- `VehicleComponent.GetVehicleAllowsCombat(gi : GameInstance, vehicle : weak< VehicleObject >) : Bool` — public function, line 1496
- `VehicleComponent.GetVehicle() : weak< VehicleObject >` — protected function, line 1522
- `VehicleComponent.GetVehicleController() : vehicleController` — private function, line 1527
- `VehicleComponent.GetVehicleControllerPS() : vehicleControllerPS` — private function, line 1536
- `VehicleComponent.OnWeaponShootEvent(evt : VehicleMountedWeaponShootEvent)` — protected event, line 1602
- `VehicleComponent.OnCurrentWantedLevelChanged(value : Int32)` — protected event, line 1820
- `VehicleComponent.OnVehicleQuestNodeActivateRemoteVehicleControl(evt : VehicleQuestNodeSetVehicleRemoteControlled)` — protected event, line 1870
- `VehicleComponent.OnTriggerVehicleRemoteControlEvent(evt : TriggerVehicleRemoteControlEvent)` — protected event, line 1880
- `VehicleComponent.ManageAdditionalAnimFeatures(object : GameObject, value : Bool)` — protected function, line 1927
- `VehicleComponent.OnVehicleBodyDisposalPerformedEvent(evt : VehicleBodyDisposalPerformedEvent)` — protected event, line 1951
- `VehicleComponent.InitialVehcileSetup()` — private function, line 1997
- `VehicleComponent.OnRemoteControlEvent(evt : VehicleRemoteControlEvent)` — protected event, line 2356
- `VehicleComponent.OnAccelerateQuickhackEvent(evt : VehicleAccelerateQuickhackEvent)` — protected event, line 2395
- `VehicleComponent.QueueVehicleImpactLethalHitEvent(target : weak< GameObject >, instigator : weak< GameObject >, sourceName : CName)` — private function, line 2410
- `VehicleComponent.OnRemoteControlCameraToggleEvent(evt : VehicleRemoteControlCameraToggleEvent)` — protected event, line 2520
- `VehicleComponent.RegisterInputListener()` — private function, line 2751
- `VehicleComponent.UnregisterInputListener()` — private function, line 2761
- `VehicleComponent.ToggleScanningComponent(toggle : Bool)` — protected function, line 2803
- `VehicleComponent.EnableTargetingComponents()` — private function, line 2808
- `VehicleComponent.DisableTargetingComponents()` — private function, line 2813
- `VehicleComponent.ToggleTargetingComponents(on : Bool)` — private function, line 2818
- `VehicleComponent.BroadcastEnvironmentalHazardStimuli()` — private function, line 2852
- `VehicleComponent.RemoveEnvironmentalHazardStimuli()` — private function, line 2863
- `VehicleComponent.RemoveQuickhackQueue()` — private function, line 2874
- `VehicleComponent.OnDeath(evt : gameDeathEvent)` — protected event, line 2881
- `VehicleComponent.OnVehicleWaterEvent(evt : VehicleWaterEvent)` — protected event, line 2900
- `VehicleComponent.RegisterToHUDManager(shouldRegister : Bool)` — private function, line 2968
- `VehicleComponent.OnHUDInstruction(evt : HUDInstruction)` — protected event, line 2981
- `VehicleComponent.SetVehicleScannerDirty()` — public function, line 3051
- `VehicleComponent.OnQuickSlotCommandUsed(evt : QuickSlotCommandUsed)` — protected event, line 3056
- `VehicleComponent.ExecuteAction(const choice : ref< InteractionChoice >, executor : weak< GameObject >)` — private function, line 3061
- `VehicleComponent.ExecuteAction(action : DeviceAction, optional executor : weak< GameObject >)` — private function, line 3075
- `VehicleComponent.ProcessExplosionEffects()` — private function, line 3099
- `VehicleComponent.SetImmortalityMode()` — private function, line 3222
- `VehicleComponent.ClearImmortalityMode()` — private function, line 3245
- `VehicleComponent.StealVehicle(optional slotID : MountingSlotId)` — private function, line 3250
- `VehicleComponent.ToggleVehicleSystems(toggle : Bool, vehicle : Bool, engine : Bool, optional lockState : VehicleQuestEngineLockState)` — protected function, line 3270
- `VehicleComponent.SetDelayDisableCarAlarm(evtActivationTime : Float)` — public function, line 3294
- `VehicleComponent.OnForceCarAlarm(evt : ForceCarAlarm)` — protected event, line 3306
- `VehicleComponent.OnDisableAlarm(evt : DisableAlarmEvent)` — protected event, line 3311
- `VehicleComponent.OnVehicleQuestCrystalDomeEvent(evt : VehicleQuestCrystalDomeEvent)` — protected event, line 3368
- `VehicleComponent.DrivingStimuli(broadcast : Bool)` — private function, line 3375
- `VehicleComponent.OnRepeatDirectEnvironmentalHazardStimuli(evt : RepeatDirectEnvironmentalHazardStimEvent)` — protected event, line 3395
- `VehicleComponent.SendDirectEnvironmentalHazardStimuli(target : GameObject)` — private function, line 3404
- `VehicleComponent.SetupCrystalDome()` — private function, line 3414
- `VehicleComponent.ToggleCrystalDome(toggle : Bool, optional force : Bool, optional instant : Bool, optional instantDelay : Float, optional meshVisibilityDelay : Float, optional fastStop : Bool)` — private function, line 3422
- `VehicleComponent.TogglePanzerShadowMeshes(toggle : Bool)` — private function, line 3490
- `VehicleComponent.OnVehicleCrystalDomeOffDelayEvent(evt : VehicleCrystalDomeOffDelayEvent)` — protected event, line 3501
- `VehicleComponent.OnVehicleCrystalDomeOnDelayEvent(evt : VehicleCrystalDomeOnDelayEvent)` — protected event, line 3510
- `VehicleComponent.OnVehicleCrystalDomeMeshVisibilityDelayEvent(evt : VehicleCrystalDomeMeshVisibilityDelayEvent)` — protected event, line 3515
- `VehicleComponent.ToggleTargetingSystemForPanzer(mountedPlayer : PlayerPuppet, enable : Bool)` — private function, line 3524
- `VehicleComponent.DoPanzerCleanup()` — private function, line 3572
- `VehicleComponent.RegisterWantedLevelListener()` — private function, line 3589
- `VehicleComponent.DoPreventionVehicleCleanup()` — private function, line 3601
- `VehicleComponent.UnregisterWantedLevelListener()` — private function, line 3611
- `VehicleComponent.InjectThreat(instigator : weak< GameObject >)` — public function, line 3638
- `VehicleComponent.OnActionDemolition(evt : ActionDemolition)` — protected event, line 3662
- `VehicleComponent.GetAnimEventName(doorState : VehicleDoorState, door : EVehicleDoor) : CName` — private function, line 3757
- `VehicleComponent.OnOpenTrunk(evt : VehicleOpenTrunk)` — protected event, line 3912
- `VehicleComponent.OnCloseTrunk(evt : VehicleCloseTrunk)` — protected event, line 3929
- `VehicleComponent.OnVehicleDumpBody(evt : VehicleDumpBody)` — protected event, line 3941
- `VehicleComponent.OnDumpBodyWorkspotDelayEvent(evt : DumpBodyWorkspotDelayEvent)` — protected event, line 3971
- `VehicleComponent.OnVehicleDumpBodyCloseTrunkEvent(evt : VehicleDumpBodyCloseTrunkEvent)` — protected event, line 3993
- `VehicleComponent.OnVehicleTakeBody(evt : VehicleTakeBody)` — protected event, line 4001
- `VehicleComponent.OnPickupBodyWorkspotDelayEvent(evt : PickupBodyWorkspotDelayEvent)` — protected event, line 4018
- `VehicleComponent.FinishTrunkBodyPickup()` — public function, line 4026
- `VehicleComponent.OnOpenHood(evt : VehicleOpenHood)` — protected event, line 4103
- `VehicleComponent.OnCloseHood(evt : VehicleCloseHood)` — protected event, line 4118
- `VehicleComponent.PlayDelayedHonk(honkTime : Float, delayTime : Float)` — public function, line 4163
- `VehicleComponent.PlayHonkForDuration(honkTime : Float)` — public function, line 4172
- `VehicleComponent.HonkAndFlash()` — private function, line 4180
- `VehicleComponent.SetupAuxillary()` — private function, line 4207
- `VehicleComponent.SetupWheels()` — private function, line 4226
- `VehicleComponent.CreateHitEventOnSelf(damageMultiplier : Float, impactPoint : Vector3, otherVehicle : weak< GameObject >, rammedOtherVehicle : Bool, otherVehicleRammed : Bool)` — private function, line 4290
- `VehicleComponent.HandleBikeCollisionReaction(impactVelocityChange : Float, impactHitNormal : Vector4)` — public function, line 4349
- `VehicleComponent.OnDelayedBikeKnockOffEvent(evt : DelayedBikeKnockOffEvent)` — protected event, line 4393
- `VehicleComponent.CheckForDrag(impactImpulse : Float)` — public function, line 4436
- `VehicleComponent.IsBeingDragged() : Bool` — public function, line 4455
- `VehicleComponent.TryToKnockDownBike()` — private function, line 4460
- `VehicleComponent.ReactToHPChange(destruction : Float)` — public function, line 4478
- `VehicleComponent.DisableVehicle()` — private function, line 4581
- `VehicleComponent.CancelVehicleExitDelayedEvent()` — private function, line 4601
- `VehicleComponent.OnVehicleExitDelayedEvent(evt : VehicleExitDelayed)` — protected event, line 4610
- `VehicleComponent.IsVehicleInDecay() : Bool` — public function, line 4771
- `VehicleComponent.IsVehicleImmuneInDecay() : Bool` — public function, line 4776
- `VehicleComponent.GetVehicleDecayThreshold() : Float` — public function, line 4781
- `VehicleComponent.PlayCrystalDomeGlitchEffect()` — private function, line 4819
- `VehicleComponent.OnVehicleChaseTargetEvent(evt : VehicleChaseTargetEvent)` — protected event, line 5016
- `VehicleComponent.CanShowMappin() : Bool` — private function, line 5024
- `VehicleComponent.CreateMappin()` — private function, line 5047
- `VehicleComponent.RequestHUDRefresh()` — protected function, line 5081
- `VehicleComponent.SetupListeners()` — protected function, line 5089
- `VehicleComponent.UnregisterListeners()` — protected function, line 5097
- `VehicleComponent.SetupGameTimeToBBListener()` — protected function, line 5105
- `VehicleComponent.OnMinutePassedEvent(evt : MinutePassedEvent)` — protected event, line 5118
- `VehicleComponent.PassGameTimeToVehBB()` — protected function, line 5123
- `VehicleComponent.UnregisterGameTimeToBBListener()` — protected function, line 5146
- `VehicleComponent.SetupVehicleTPPBBListener()` — protected function, line 5155
- `VehicleComponent.UnregisterVehicleTPPBBListener()` — protected function, line 5167
- `VehicleComponent.OnVehicleCameraChange(state : Bool)` — protected function, line 5179
- `VehicleComponent.SetupCarAlarmHonkListener()` — protected function, line 5191
- `VehicleComponent.UnregisterCarAlarmHonkListener()` — protected function, line 5201
- `VehicleComponent.SetupVehicleRPMBBListener()` — protected function, line 5231
- `VehicleComponent.UnregisterVehicleRPMBBListener()` — protected function, line 5241
- `VehicleComponent.OnCarAlarmHonk(UseCarAlarmStim : Bool)` — protected event, line 5251
- `VehicleComponent.OnVehicleRPMChange(rpm : Float)` — protected function, line 5340
- `VehicleComponent.StartEffectEvent(self : GameObject, effectName : CName, optional shouldPersist : Bool, optional blackboard : worldEffectBlackboard)` — protected function, line 5365
- `VehicleComponent.ShouldCycle() : Bool` — private function, line 5379
- `VehicleComponent.OnAction(action : ListenerAction, consumer : ListenerActionConsumer)` — protected event, line 5388
- `VehicleComponent.IsScannerChangeTargetTooltipVisible(game : GameInstance) : Bool` — protected function, line 5483
- `VehicleComponent.OnVehicleFlippedOverEvent(evt : VehicleFlippedOverEvent)` — protected event, line 5616
- `VehicleComponent.GetMultilayersForCurrentVehicle(templateMultilayers : array< VehicleCustomMultilayer >) : array< VehicleCustomMultilayer >` — private function, line 5850
- `VehicleComponent.GetDecalsForCurrentVehicle(templateDecals : array< VehicleDecalAttachmentData >) : array< VehicleDecalAttachmentData >` — private function, line 5866
- `VehicleComponent.SendPoliceNotification()` — private function, line 5948
- `VehicleComponent.OnHasVehicleBeenFlippedOverForSomeTimeEvent(evt : HasVehicleBeenFlippedOverForSomeTimeEvent)` — protected event, line 6037
- `VehicleComponent.OnVehicleQuestAVThrusterEvent(evt : VehicleQuestAVThrusterEvent)` — protected event, line 6088
- `VehicleComponent.OnFactChangedEvent(evt : FactChangedEvent)` — protected event, line 6110
- `VehicleComponent.OnVehicleRaceQuestEvent(evt : VehicleRaceQuestEvent)` — protected event, line 6122
- `VehicleComponent.CleanUpRace()` — protected function, line 6168
- `VehicleComponent.CreateObjectActionsCallbackController(instigator : weak< Entity >)` — private function, line 6176
- `VehicleComponent.OnObjectActionRefreshEvent(evt : gameObjectActionRefreshEvent)` — protected event, line 6188
- `VehicleComponent.OnThreatInstantDrop(passenger : weak< GameObject >)` — public function, line 6221
- `VehicleComponent.OnUploadProgramProgress(evt : UploadProgramProgressEvent)` — protected event, line 6252
- `VehicleComponent.CreateQuickHackMappin(quickhackMappinScriptData : GameplayRoleMappinData)` — private function, line 6300

## `vehicleComponentPS.script` (169 entries)

### Damage, destruction & repair

- `VehicleComponentPS.GetIsDestroyed() : Bool` — public function, line 109
- `VehicleComponentPS.SetIsDestroyed(value : Bool)` — public function, line 114
- `VehicleComponentPS.GetHasVisualDestructionBeenSet() : Bool` — public function, line 238
- `VehicleComponentPS.SetHasVisualDestructionBeenSet(set : Bool)` — public function, line 243
- `VehicleComponentPS.GetHasExploded() : Bool` — public function, line 248
- `VehicleComponentPS.SetHasExploded(set : Bool)` — public function, line 253
- `VehicleComponentPS.GetIsSubmerged() : Bool` — public function, line 262
- `VehicleComponentPS.SetIsSubmerged(set : Bool)` — public function, line 267
- `VehicleComponentPS.GetSubmergedTimestamp() : Float` — public function, line 273
- `VehicleComponentPS.SetVehicleVisualCustomizationnBlockedByDamage(value : Bool)` — public function, line 328
- `VehicleComponentPS.GetIsVehicleVisualCustomizationBlockedByDamage() : Bool` — public function, line 333
- `VehicleComponentPS.OnVehicleWindowOpen(evt : VehicleWindowOpen) : EntityNotificationType` — public function, line 666
- `VehicleComponentPS.OnVehicleWindowClose(evt : VehicleWindowClose) : EntityNotificationType` — public function, line 680
- `VehicleComponentPS.OpenAllVehWindows()` — private function, line 1862
- `VehicleComponentPS.CloseAllVehWindows()` — private function, line 1876

### Doors, windows & interactions

- `VehicleComponentPS.GetHasAnyDoorOpen() : Bool` — public function, line 278
- `VehicleComponentPS.SetHasAnyDoorOpen(set : Bool)` — public function, line 283
- `VehicleComponentPS.InitializeTempDoorStateStruct()` — private function, line 409
- `VehicleComponentPS.InitializeDoorInteractionState()` — private function, line 416
- `VehicleComponentPS.ToggleReserveSeatDuringUnmounting(const active : Bool, const slotID : CName)` — public function, line 443
- `VehicleComponentPS.SetDoorState(door : EVehicleDoor, state : VehicleDoorState, immediate : Bool)` — public function, line 462
- `VehicleComponentPS.GetDoorState(door : EVehicleDoor) : VehicleDoorState` — public function, line 467
- `VehicleComponentPS.SetWindowState(door : EVehicleDoor, state : EVehicleWindowState)` — public function, line 472
- `VehicleComponentPS.GetWindowState(door : EVehicleDoor) : EVehicleWindowState` — public function, line 477
- `VehicleComponentPS.SetDoorInteractionState(door : EVehicleDoor, state : VehicleDoorInteractionState, const source : ref< String >)` — public function, line 482
- `VehicleComponentPS.GetDoorInteractionState(door : EVehicleDoor) : VehicleDoorInteractionState` — public function, line 487
- `VehicleComponentPS.SetTempDoorInteractionState(door : EVehicleDoor, state : VehicleDoorInteractionState)` — public function, line 492
- `VehicleComponentPS.GetTempDoorInteractionState(door : EVehicleDoor) : VehicleDoorInteractionState` — public function, line 497
- `VehicleComponentPS.GetVehicleDoorEnum(out door : EVehicleDoor, doorName : CName) : Bool` — public function, line 502
- `VehicleComponentPS.OnVehicleDoorInteraction(evt : VehicleDoorInteraction) : EntityNotificationType` — public function, line 514
- `VehicleComponentPS.ProcessVehicleCrackLockTutorial()` — protected function, line 561
- `VehicleComponentPS.ProcessVehicleCrackLockTutorialUsed()` — protected function, line 569
- `VehicleComponentPS.OnVehicleDoorOpen(evt : VehicleDoorOpen) : EntityNotificationType` — public function, line 593
- `VehicleComponentPS.OnVehicleDoorClose(evt : VehicleDoorClose) : EntityNotificationType` — public function, line 612
- `VehicleComponentPS.OnVehicleDoorInteractionStateChange(evt : VehicleDoorInteractionStateChange) : EntityNotificationType` — public function, line 631
- `VehicleComponentPS.GetQuestLockedActions(actions : ref< array< DeviceAction > >, const context : ref< VehicleActionsContext >)` — public function, line 649
- `VehicleComponentPS.IsDoorLayer(layer : CName) : Bool` — protected function, line 996
- `VehicleComponentPS.PushActionsToInteractionComponent(interaction : InteractionComponent, const choices : ref< array< InteractionChoice > >, const context : ref< VehicleActionsContext >)` — public function, line 1109
- `VehicleComponentPS.ActionVehicleDoorInteraction(const slotName : ref< String >, optional fromInteraction : Bool, optional locked : Bool) : VehicleDoorInteraction` — private function, line 1574
- `VehicleComponentPS.ActionVehicleDoorInteractionStateChange(doorToChange : EVehicleDoor, desiredState : VehicleDoorInteractionState, const source : ref< String >) : VehicleDoorInteractionStateChange` — private function, line 1593
- `VehicleComponentPS.ActionVehicleDoorOpen(const slotName : ref< String >) : VehicleDoorOpen` — private function, line 1605
- `VehicleComponentPS.ActionVehicleDoorClose(const slotName : ref< String >) : VehicleDoorClose` — private function, line 1617
- `VehicleComponentPS.ActionVehicleDoorQuestLocked() : VehicleQuestDoorLocked` — private function, line 1641
- `VehicleComponentPS.OnVehicleQuestChangeDoorStateEvent(evt : VehicleQuestChangeDoorStateEvent) : EntityNotificationType` — protected function, line 1654
- `VehicleComponentPS.OnVehicleQuestChangeWindowStateEvent(evt : vehicleChangeWindowStateEvent) : EntityNotificationType` — protected function, line 1740
- `VehicleComponentPS.OnToggleDoorWrapperEvent(evt : vehicleToggleDoorWrapperEvent) : EntityNotificationType` — public function, line 1770
- `VehicleComponentPS.OpenAllVehDoors(forceScene : Bool)` — private function, line 1782
- `VehicleComponentPS.OpenAllRegularVehDoors(forceScene : Bool)` — public function, line 1797
- `VehicleComponentPS.CloseAllVehDoors(forceScene : Bool)` — private function, line 1812
- `VehicleComponentPS.LockAllVehDoors()` — private function, line 1830
- `VehicleComponentPS.UnlockAllVehDoors()` — private function, line 1846
- `VehicleComponentPS.DisableAllVehInteractions()` — private function, line 1890
- `VehicleComponentPS.ResetVehicleInteractionState()` — private function, line 1906
- `VehicleComponentPS.QuestLockAllVehDoors()` — private function, line 1956
- `VehicleComponentPS.OnVehicleSeatReservationEvent(evt : VehicleSeatReservationEvent) : EntityNotificationType` — private function, line 1972
- `VehicleComponentPS.GetSeats() : array< weak< VehicleSeat_Record > >` — protected function, line 2000

### Visual customization (CrystalCoat) & appearance

- `VehicleComponentPS.GetIsVehicleVisualCustomizationActive() : Bool` — public function, line 298
- `VehicleComponentPS.SetVehicleVisualCustomizationActive(set : Bool)` — public function, line 303
- `VehicleComponentPS.GetIsVehicleApperanceCustomizationInDistanceTermination() : Bool` — public function, line 308
- `VehicleComponentPS.SetVehicleApperanceCustomizationInDistanceTermination(set : Bool)` — public function, line 313
- `VehicleComponentPS.GetVehicleVisualCustomizationTemplate() : VehicleVisualCustomizationTemplate` — public function, line 318
- `VehicleComponentPS.SetVehicleVisualCustomizationTemplate(template : VehicleVisualCustomizationTemplate)` — public function, line 323
- `VehicleComponentPS.HasCustomMappin() : Bool` — public function, line 338
- `VehicleComponentPS.GetCustomMappin() : gamedataMappinVariant` — public function, line 343
- `VehicleComponentPS.UpdateCustomizationDataToNewSystem()` — private function, line 353
- `VehicleRaceQuestEvent.GetPrimaryColor(data : GenericTemplatePersistentData) : Color` — public function, line 2528
- `VehicleRaceQuestEvent.SetPrimaryColor(out data : GenericTemplatePersistentData, color : Color)` — public function, line 2533
- `VehicleRaceQuestEvent.GetSecondaryColor(data : GenericTemplatePersistentData) : Color` — public function, line 2540
- `VehicleRaceQuestEvent.SetSecondaryColor(out data : GenericTemplatePersistentData, color : Color)` — public function, line 2545
- `VehicleRaceQuestEvent.FromVehicleVisualCustomizationTemplate(template : VehicleVisualCustomizationTemplate) : SavedVehicleVisualCustomizationTemplate` — public function, line 2700
- `VehicleRaceQuestEvent.ToVehicleVisualCustomizationTemplate(savedData : SavedVehicleVisualCustomizationTemplate) : VehicleVisualCustomizationTemplate` — public function, line 2716

### Spawn, summon, ownership & garage

- `VehicleComponentPS.GetOwnerEntity() : weak< VehicleObject >` — protected function, line 84
- `VehicleComponentPS.GetIsPlayerVehicle() : Bool` — public function, line 138
- `VehicleComponentPS.SetIsPlayerVehicle(set : Bool)` — public function, line 143
- `VehicleComponentPS.IsPlayerCarryingBody(includePickupPhase : Bool) : Bool` — public function, line 816
- `VehicleComponentPS.IsPlayerSwimming() : Bool` — public function, line 832
- `VehicleComponentPS.GetPlayerTrunkActions(actions : ref< array< DeviceAction > >, const context : ref< VehicleActionsContext >)` — public function, line 839
- `VehicleComponentPS.ActionPlayerTrunk() : VehiclePlayerTrunk` — private function, line 1562

### Mounting & passengers

- `VehicleComponentPS.OnVehicleFinishedMounting(evt : VehicleFinishedMountingEvent) : EntityNotificationType` — protected function, line 1118
- `VehicleComponentPS.OnVehicleStartedUnmountingEvent(evt : VehicleStartedUnmountingEvent) : EntityNotificationType` — protected function, line 1146
- `VehicleComponentPS.ActionVehicleForceOccupantOut(const slotName : ref< String >) : VehicleForceOccupantOut` — private function, line 1629

### Lights, radio, sound

- `VehicleComponentPS.GetSirenState() : Bool` — public function, line 198
- `VehicleComponentPS.SetSirenState(value : Bool)` — public function, line 203
- `VehicleComponentPS.GetSirenLightsState() : Bool` — public function, line 208
- `VehicleComponentPS.SetSirenLightsState(value : Bool)` — public function, line 213
- `VehicleComponentPS.GetIsDefaultLightToggleSet() : Bool` — public function, line 218
- `VehicleComponentPS.SetIsDefaultLightToggleSet(value : Bool)` — public function, line 223
- `VehicleComponentPS.GetSirenSoundsState() : Bool` — public function, line 228
- `VehicleComponentPS.SetSirenSoundsState(value : Bool)` — public function, line 233
- `VehicleComponentPS.IsHornEnabled() : Bool` — public function, line 348
- `VehicleComponentPS.OnVehicleQuestSirenEvent(evt : VehicleQuestSirenEvent) : EntityNotificationType` — protected function, line 2023
- `VehicleRaceQuestEvent.IsLightsOnly(template : VehicleVisualCustomizationTemplate) : Bool` — public function, line 2617

### Physics, movement & state

- `VehicleComponentPS.GetHasDefaultStateBeenSet() : Bool` — public function, line 89
- `VehicleComponentPS.SetHasDefaultStateBeenSet(set : Bool)` — public function, line 94
- `VehicleComponentPS.GetHasStateBeenModifiedByQuest() : Bool` — public function, line 99
- `VehicleComponentPS.SetHasStateBeenModifiedByQuest(set : Bool)` — public function, line 133
- `VehicleComponentPS.GetCrystalDomeQuestState() : Bool` — public function, line 158
- `VehicleComponentPS.SetCrystalDomeQuestState(value : Bool)` — public function, line 163
- `VehicleComponentPS.GetCrystalDomeState() : Bool` — public function, line 168
- `VehicleComponentPS.SetCrystalDomeState(value : Bool)` — public function, line 173
- `VehicleComponentPS.GetUiQuestState() : Bool` — public function, line 188
- `VehicleComponentPS.SetUiQuestState(value : Bool)` — public function, line 193
- `VehicleComponentPS.GetThrusterState() : Bool` — public function, line 288
- `VehicleComponentPS.SetThrusterState(set : Bool)` — public function, line 293
- `VehicleComponentPS.ShouldForceExitDelamain() : Bool` — public function, line 364
- `VehicleComponentPS.SetShouldForceExitDelamain(value : Bool)` — public function, line 369
- `VehicleComponentPS.OnForceExitDelamainEvent(evt : ForceExitDelamainEvent) : EntityNotificationType` — public function, line 643
- `VehicleComponentPS.IsStateValidForVehicle(state : VehicleDoorInteractionState) : Bool` — public function, line 654
- `VehicleComponentPS.OnCheckVehicleVelocityForStimsEvent(evt : CheckVehicleVelocityForStimsEvent) : EntityNotificationType` — public function, line 1328
- `VehicleComponentPS.CheckVehicleVelocityForStims()` — private function, line 1337

### Other

- `VehicleComponentPS.GetVehicleControllerPS() : vehicleControllerPS` — private function, line 46
- `VehicleComponentPS.GetVehicleControllerPSConst() : vehicleControllerPS` — private function, line 57
- `VehicleComponentPS.GetNpcOccupiedSlots() : array< CName >` — public function, line 104
- `VehicleComponentPS.GetIsStolen() : Bool` — public function, line 123
- `VehicleComponentPS.SetIsStolen(value : Bool)` — public function, line 128
- `VehicleComponentPS.GetIsCrystalDomeQuestModified() : Bool` — public function, line 148
- `VehicleComponentPS.SetIsCrystalDomeQuestModified(value : Bool)` — public function, line 153
- `VehicleComponentPS.GetIsUiQuestModified() : Bool` — public function, line 178
- `VehicleComponentPS.SetIsUiQuestModified(value : Bool)` — public function, line 183
- `VehicleComponentPS.OnToggleVehicle(evt : ToggleVehicle) : EntityNotificationType` — public function, line 374
- `VehicleComponentPS.OnForceCarAlarm(evt : ForceCarAlarm) : EntityNotificationType` — public function, line 383
- `VehicleComponentPS.OnForceDisableCarAlarm(evt : ForceDisableCarAlarm) : EntityNotificationType` — public function, line 392
- `VehicleComponentPS.DisableAlarm()` — public function, line 402
- `VehicleComponentPS.RefreshSkillchecks()` — protected function, line 422
- `VehicleComponentPS.ChangeToActionContext(const vehicleContext : ref< VehicleActionsContext >) : GetActionsContext` — protected function, line 452
- `VehicleComponentPS.ProcessVehicleHijackTutorial()` — protected function, line 577
- `VehicleComponentPS.ProcessVehicleHijackTutorialUsed()` — protected function, line 585
- `VehicleComponentPS.OnOpenTrunk(evt : VehicleOpenTrunk) : EntityNotificationType` — public function, line 694
- `VehicleComponentPS.OnCloseTrunk(evt : VehicleCloseTrunk) : EntityNotificationType` — public function, line 704
- `VehicleComponentPS.OnVehicleDumpBody(evt : VehicleDumpBody) : EntityNotificationType` — public function, line 714
- `VehicleComponentPS.OnVehicleTakeBody(evt : VehicleTakeBody) : EntityNotificationType` — public function, line 720
- `VehicleComponentPS.ProcessBodyDisposalEvent()` — private function, line 726
- `VehicleComponentPS.OnVehicleBodyDisposalPerformedEvent(evt : VehicleBodyDisposalPerformedEvent) : EntityNotificationType` — protected function, line 734
- `VehicleComponentPS.GetTrunkActions(actions : ref< array< DeviceAction > >, const context : ref< VehicleActionsContext >)` — public function, line 745
- `VehicleComponentPS.OnOpenHood(evt : VehicleOpenHood) : EntityNotificationType` — public function, line 845
- `VehicleComponentPS.OnCloseHood(evt : VehicleCloseHood) : EntityNotificationType` — public function, line 855
- `VehicleComponentPS.GetHoodActions(actions : ref< array< DeviceAction > >, const context : ref< VehicleActionsContext >)` — public function, line 865
- `VehicleComponentPS.DetermineActionsToPush(interaction : InteractionComponent, context : VehicleActionsContext, objectActionsCallbackController : weak< gameObjectActionsCallbackController >, isAutoRefresh : Bool)` — public function, line 898
- `VehicleComponentPS.GetValidChoices(const objectActionRecords : ref< array< weak< ObjectAction_Record > > >, const context : ref< GetActionsContext >, objectActionsCallbackController : weak< gameObjectActionsCallbackController >, choices : ref< array< InteractionChoice > >, isAutoRefresh : Bool)` — public function, line 1001
- `VehicleComponentPS.IsSlotOccupiedByNPC(slotID : CName) : Bool` — public function, line 1165
- `VehicleComponentPS.OnPreventionVehicleHackedEvent(evt : PreventionVehicleHackedEvent) : EntityNotificationType` — public function, line 1315
- `VehicleComponentPS.SendStimsOnVehicleQuickhack(shouldTriggerIllegalActionStim : Bool, areHacksIndefiniteDuration : Bool)` — protected function, line 1360
- `VehicleComponentPS.SendVehicleStimsOnVehicleQuickhack(vehicleQuickhackStimDuration : Float)` — protected function, line 1409
- `VehicleComponentPS.EndStimsOnVehicleQuickhack()` — public function, line 1424
- `VehicleComponentPS.EndVehicleStimsOnVehicleQuickhack()` — public function, line 1443
- `VehicleComponentPS.ActionForceCarAlarm() : ForceCarAlarm` — private function, line 1454
- `VehicleComponentPS.ActionForceDisableCarAlarm() : ForceDisableCarAlarm` — private function, line 1466
- `VehicleComponentPS.ActionToggleVehicle(toggleOn : Bool) : ToggleVehicle` — private function, line 1478
- `VehicleComponentPS.ActionOpenTrunk() : VehicleOpenTrunk` — private function, line 1490
- `VehicleComponentPS.ActionCloseTrunk() : VehicleCloseTrunk` — private function, line 1502
- `VehicleComponentPS.ActionOpenHood() : VehicleOpenHood` — private function, line 1514
- `VehicleComponentPS.ActionCloseHood() : VehicleCloseHood` — private function, line 1526
- `VehicleComponentPS.ActionVehicleDumpBody() : VehicleDumpBody` — private function, line 1538
- `VehicleComponentPS.ActionVehicleTakeBody() : VehicleTakeBody` — private function, line 1550
- `VehicleComponentPS.ResetVehicle()` — private function, line 1931
- `VehicleComponentPS.OnVehicleQuestCrystalDomeEvent(evt : VehicleQuestCrystalDomeEvent) : EntityNotificationType` — protected function, line 2007
- `VehicleComponentPS.OnVehicleQuestAVThrusterEvent(evt : VehicleQuestAVThrusterEvent) : EntityNotificationType` — protected function, line 2068
- `VehicleComponentPS.OnVehicleQuestUIEvent(evt : VehicleQuestEnableUIEvent) : EntityNotificationType` — protected function, line 2074
- `VehicleComponentPS.OnVehicleQuestUIEffectEvent(evt : VehicleQuestUIEffectEvent) : EntityNotificationType` — protected function, line 2102
- `VehicleComponentPS.OnVehicleRaceQuestEvent(evt : VehicleRaceQuestEvent) : EntityNotificationType` — protected function, line 2128
- `VehicleComponentPS.OnVehiclePanzerBootupUIQuestEvent(evt : VehiclePanzerBootupUIQuestEvent) : EntityNotificationType` — protected function, line 2150
- `VehicleRaceQuestEvent.Equals(dataA : GenericTemplatePersistentData, dataB : GenericTemplatePersistentData) : Bool` — public function, line 2521
- `VehicleRaceQuestEvent.FromRecord(record : VehicleCustomMultilayer_Record) : VehicleCustomMultilayer` — public function, line 2564
- `VehicleRaceQuestEvent.Equals(dataA : UniqueTemplateData, dataB : UniqueTemplateData) : Bool` — public function, line 2589
- `VehicleRaceQuestEvent.IsValid(template : VehicleVisualCustomizationTemplate) : Bool` — public function, line 2605
- `VehicleRaceQuestEvent.GetType(template : VehicleVisualCustomizationTemplate) : VehicleVisualCustomizationType` — public function, line 2622
- `VehicleRaceQuestEvent.Equals(templateA : VehicleVisualCustomizationTemplate, templateB : VehicleVisualCustomizationTemplate) : Bool` — public function, line 2627
- `VehicleRaceQuestEvent.FromRecord(templateRecord : VehicleColorTemplate_Record, twintoneModelName : CName) : VehicleVisualCustomizationTemplate` — public function, line 2640
- `VehicleRaceQuestEvent.UpdateToNewFormat(oldData : vehicleVisualModdingDefinition) : VehicleVisualCustomizationTemplate` — public function, line 2748

## `vehicles.script` (200 entries)

### Damage, destruction & repair

- `VehicleObject.NotifyWindowChange(windowName : CName, isOpened : Bool)` — public import function, line 61
- `VehicleObject.DetachPart(partName : CName)` — public import function, line 62
- `VehicleObject.DetachAllParts()` — public import function, line 63
- `VehicleObject.SetHasExploded()` — public import function, line 64
- `VehicleObject.ShouldDamageSystemIgnoreHit(hitComponentName : CName) : Bool` — public import function, line 94
- `VehicleObject.SetDestructionGridPointValues(layer : Uint32, values : Float[ 15 ], accumulate : Bool)` — public import function, line 151
- `VehicleObject.DestructionResetGrid()` — public import function, line 152
- `VehicleObject.DestructionResetGlass()` — public import function, line 153
- `VehicleObject.IsDestroyed() : Bool` — public function, line 157
- `VehicleObject.OnDetach()` — protected event, line 221
- `VehicleObject.OnVehicleDestructionEvent(evt : gameVehicleDestructionEvent)` — protected event, line 709
- `VehicleObject.OnDamageReceived(evt : gameDamageReceivedEvent)` — protected event, line 1126
- `VehicleObject.ApplyDamagesToDriver(evt : gameHitEvent)` — public function, line 1155
- `WheeledObject.ToggleBrokenTire(tireID : Uint32, toggle : Bool) : Bool` — public import function, line 1542
- `WheeledObject.GetFlatTireIndex() : Int32` — public import function, line 1543
- `ncartMetroObject.OnDetach()` — protected event, line 1614

### Doors, windows & interactions

- `VehicleObject.LockVehicleOnState(shouldLock : Bool)` — public import function, line 100
- `VehicleObject.IsVehicleOnStateLocked() : Bool` — public import function, line 103

### Visual customization (CrystalCoat) & appearance

- `VehicleObject.GetCustomizationComponent() : VehicleCustomizationComponent` — public import function, line 112
- `VehicleObject.OnSwitchVehicleVisualCustomizationStateEvent(evt : SwitchVehicleVisualCustomizationStateEvent)` — protected event, line 1317
- `VehicleObject.OnCheckVehicleVisialCustomizationDistanceTermination(evt : CheckVehicleVisialCustomizationDistanceTermination)` — protected event, line 1325
- `VehicleObject.OnNewVehicleVisualCustomizationEvent(evt : NewVehicleVisualCustomizationEvent)` — protected event, line 1350
- `VehicleObject.ExecuteVisualCustomizationWithDelay(set : Bool, reset : Bool, instant : Bool, optional delay : Float)` — protected function, line 1412
- `VehicleObject.OnProcessVehicleVisualCustomizationLights(evt : VehicleCustomizationLightsEvent)` — protected event, line 1429
- `VehicleObject.PlayVehicleVisualCustomizationShader(play : Bool, optional instant : Bool, optional affectRims : Bool)` — public function, line 1506
- `VehicleObject.GetCustomizationWidgets() : array< worlduiWidgetComponent >` — public function, line 1514
- `VehicleObject.SyncVehicleVisualCustomizationDefinition()` — private function, line 1521
- `BikeObject.GetCustomTargetTilt() : Float` — public import function, line 1554
- `BikeObject.SetCustomTargetTilt(targetTilt : Float)` — public import function, line 1555

### Spawn, summon, ownership & garage

- `VehicleObject.GetDistanceToPlayerSquared() : Float` — public import function, line 45
- `VehicleObject.IsPlayerMounted() : Bool` — public import function, line 48
- `VehicleObject.IsPlayerDriver() : Bool` — public import function, line 49
- `VehicleObject.IsPlayerVehicle() : Bool` — public import function, line 75
- `VehicleObject.IsPlayerActiveVehicle() : Bool` — public import function, line 76
- `VehicleObject.TrySetHitCooldown() : Bool` — public import function, line 138
- `VehicleObject.OnWaitForPassengersToSpawnEvent(evt : WaitForPassengersToSpawnEvent)` — protected event, line 859

### Mounting & passengers

- `VehicleObject.HasPassengers() : Bool` — public import function, line 50
- `VehicleObject.PreHijackPrepareDriverSlot()` — public import function, line 52
- `VehicleObject.CanUnmount(isPlayer : Bool, mountedObject : weak< GameObject >, optional checkSpecificDirection : vehicleExitDirection) : vehicleUnmountPosition` — public import function, line 53
- `VehicleObject.HasOccupantSlot(slotName : CName) : Bool` — public import function, line 65
- `VehicleObject.GetAnimsetOverrideForPassenger(slotName : CName) : CName` — public import function, line 89
- `VehicleObject.GetAnimsetOverrideForPassengerFromSlotName(slotName : CName) : CName` — public import function, line 90
- `VehicleObject.GetAnimsetOverrideForPassengerFromBoneName(boneName : CName) : CName` — public import function, line 91
- `VehicleObject.GetSlotIdForMountedObject(mountedObject : weak< GameObject >) : CName` — public import function, line 93
- `VehicleObject.CommandsFromDriverEnabled() : Bool` — public import function, line 121
- `VehicleObject.SendDelayedFinishedMountingEventToPS(isMounting : Bool, slotID : CName, character : GameObject, delay : Float)` — public import function, line 155
- `VehicleObject.OnDelayReactionToMissingPassengersEvent(evt : DelayReactionToMissingPassengersEvent)` — protected event, line 254
- `VehicleObject.OnMountingEvent(evt : MountingEvent)` — protected event, line 306
- `VehicleObject.OnVehicleFinishedMounting(evt : VehicleFinishedMountingEvent)` — protected event, line 326
- `VehicleObject.OnUnmountingEvent(evt : UnmountingEvent)` — protected event, line 345
- `VehicleObject.TriggerUnconsciousBehaviorForPassengers()` — private function, line 806
- `VehicleObject.ResetReactionSequenceOfAllPassengers()` — private function, line 1032
- `ncartMetroObject.GetMountedVehicle(object : GameObject) : weak< VehicleObject >` — public function, line 1739

### Lights, radio, sound

- `VehicleObject.ToggleRadioReceiver(toggle : Bool)` — public import function, line 55
- `VehicleObject.SetRadioReceiverStation(stationIndex : Uint32)` — public import function, line 56
- `VehicleObject.NextRadioReceiverStation()` — public import function, line 57
- `VehicleObject.SetRadioTier(radioTier : Uint32, overrideTier : Bool)` — public import function, line 58
- `VehicleObject.ToggleHorn(toggle : Bool, optional isPolice : Bool)` — public import function, line 59
- `VehicleObject.ToggleSiren(toggle : Bool)` — public import function, line 60
- `VehicleObject.IsRadioReceiverActive() : Bool` — public import function, line 84
- `VehicleObject.WasRadioReceiverPlaying() : Bool` — public import function, line 85
- `VehicleObject.GetCurrentRadioIndex() : Uint32` — public import function, line 86
- `VehicleObject.GetRadioReceiverStationName() : CName` — public import function, line 87
- `VehicleObject.GetRadioReceiverTrackName() : CName` — public import function, line 88
- `VehicleObject.OnTrafficAudioEvent(evt : TrafficAudioEvent)` — protected event, line 720

### Physics, movement & state

- `VehicleObject.IsVehicleForceBrakesQuickhackActive() : Bool` — public import function, line 44
- `VehicleObject.IsVehicleInsideInnerAreaOfAreaSpeedLimiter() : Bool` — public import function, line 47
- `VehicleObject.HasTrafficSlot() : Bool` — public import function, line 51
- `VehicleObject.IsAirControlEnabled() : Bool` — public import function, line 68
- `VehicleObject.EnableAirControl(toggle : Bool)` — public import function, line 69
- `VehicleObject.IsInAir() : Bool` — public import function, line 70
- `VehicleObject.IsVehicleParked() : Bool` — public import function, line 78
- `VehicleObject.IsAutoDriveModeEnabled() : Bool` — public import function, line 79
- `VehicleObject.TurnEngineOn(on : Bool)` — public import function, line 99
- `VehicleObject.IsEngineTurnedOn() : Bool` — public import function, line 102
- `VehicleObject.ForceBrakesFor(seconds : Float)` — public import function, line 104
- `VehicleObject.ForceBrakesUntilStoppedOrFor(secondsToTimeout : Float, optional callback : vehicleForceBrakesCallbackListener)` — public import function, line 105
- `VehicleObject.PhysicsWakeUp()` — public import function, line 107
- `VehicleObject.IsInTrafficPhysicsState() : Bool` — public import function, line 108
- `VehicleObject.IsInQuestOrScenePhysicsState() : Bool` — public import function, line 109
- `VehicleObject.GetAIComponent() : AIVehicleAgent` — public import function, line 111
- `VehicleObject.GetLinearVelocity() : Vector4` — public import function, line 129
- `VehicleObject.GetCurrentSpeed() : Float` — public function, line 141
- `VehicleObject.GetControllerPersistentState() : PersistentState` — protected function, line 451
- `VehicleObject.OnUploadProgressStateChanged(evt : UploadProgramProgressEvent)` — protected event, line 540
- `VehicleObject.HandleTrafficBump(impact : Float)` — private function, line 742
- `VehicleObject.IsInTrafficLane() : Bool` — public function, line 1265
- `vehicleForceBrakesCallbackListener.OnForceBrakeComplete(wasInterrupted : Bool)` — protected event, line 1802

### Other

- `VehicleObject.GetBlackboard() : IBlackboard` — public import function, line 40
- `VehicleObject.GetRecord() : weak< Vehicle_Record >` — public import function, line 41
- `VehicleObject.IsVehicleRemoteControlled() : Bool` — public import function, line 42
- `VehicleObject.IsVehicleAccelerateQuickhackActive() : Bool` — public import function, line 43
- `VehicleObject.IsHackable() : Bool` — public import function, line 46
- `VehicleObject.DetermineCoolExitImpulseLevel(mountedObject : weak< GameObject >, maxImpulseHeightThreshold : Float, minImpulseHeightThreshold : Float) : vehicleCoolExitImpulseLevel` — public import function, line 54
- `VehicleObject.GetRecordID() : TweakDBID` — public import function, line 66
- `VehicleObject.GetAccessoryController() : vehicleController` — public import function, line 67
- `VehicleObject.IsLeaningOnOneWheel() : Bool` — public import function, line 71
- `VehicleObject.IsFlippedOver() : Bool` — public import function, line 72
- `VehicleObject.IsSkidding(wheelSlipThreshold : Float) : Bool` — public import function, line 73
- `VehicleObject.GetCameraManager() : VehicleCameraManager` — public import function, line 74
- `VehicleObject.IsCrowdVehicle() : Bool` — public import function, line 77
- `VehicleObject.SetVehicleRemoteControlled(enable : Bool, shouldUnseatPassengers : Bool, shouldModifyInteractionState : Bool)` — public import function, line 80
- `VehicleObject.ToggleVehicleRemoteControlCamera()` — public import function, line 81
- `VehicleObject.SetIsHackable(enable : Bool)` — public import function, line 82
- `VehicleObject.ActivateNetrunnerQuickhack(chooseHack : VehicleNetrunnerQuickhackType)` — public import function, line 83
- `VehicleObject.GetBoneNameFromSlot(slotName : CName) : CName` — public import function, line 92
- `VehicleObject.GetCurrentSlotLocalPathLength() : Float` — public import function, line 95
- `VehicleObject.GetCurrentSlotLocalPathProgression() : Float` — public import function, line 96
- `VehicleObject.GetCurrentSlotEstimatedTimeToArrival() : Float` — public import function, line 97
- `VehicleObject.TurnVehicleOn(on : Bool)` — public import function, line 98
- `VehicleObject.IsVehicleTurnedOn() : Bool` — public import function, line 101
- `VehicleObject.ActivateTemporaryLossOfControl()` — public import function, line 106
- `VehicleObject.IsExecutingAnyCommand() : Bool` — public import function, line 110
- `VehicleObject.IsChasingTarget() : Bool` — public import function, line 113
- `VehicleObject.GetTimeChasingTarget() : Float` — public import function, line 114
- `VehicleObject.HasNavPathToTarget(targetID : EntityID, duration : Float, invert : Bool) : Bool` — public import function, line 115
- `VehicleObject.IsPerformingPanicDriving() : Bool` — public import function, line 116
- `VehicleObject.IsPerformingSceneAnimation() : Bool` — public import function, line 117
- `VehicleObject.CanStartPanicDriving() : Bool` — public import function, line 118
- `VehicleObject.EnableHighPriorityPanicDriving()` — public import function, line 119
- `VehicleObject.ApplyPermanentStun()` — public import function, line 120
- `VehicleObject.GetPoliceStrategy() : vehiclePoliceStrategy` — public import function, line 122
- `VehicleObject.SetPoliceStrategy(strategy : vehiclePoliceStrategy)` — public import function, line 123
- `VehicleObject.GetPoliceStrategyDestination() : Vector3` — public import function, line 124
- `VehicleObject.SetPoliceStrategyDestination(dest : Vector4)` — public import function, line 125
- `VehicleObject.AreFrontWheelsCentered() : Bool` — public import function, line 126
- `VehicleObject.AddCollisionForce(force : Vector4)` — public import function, line 127
- `VehicleObject.GetCollisionForce() : Vector4` — public import function, line 128
- `VehicleObject.GetTotalMass() : Float` — public import function, line 130
- `VehicleObject.CanSwitchWeapons() : Bool` — public import function, line 131
- `VehicleObject.GetActiveWeapons(out weaponList : array< weak< WeaponObject > >)` — public import function, line 132
- `VehicleObject.IsArmedVehicle() : Bool` — public import function, line 133
- `VehicleObject.EnableNPCCombat(enable : Bool)` — public import function, line 134
- `VehicleObject.NPCShoot(target : Vector4, projectiles : Uint32)` — public import function, line 135
- `VehicleObject.IsNPCShooting() : Bool` — public import function, line 136
- `VehicleObject.EverPerformedChase() : Bool` — public import function, line 137
- `VehicleObject.ApplyAvgZOffset()` — public import function, line 139
- `VehicleObject.IsAbandoned() : Bool` — public function, line 146
- `VehicleObject.GetUIComponents() : array< worlduiWidgetComponent >` — private import function, line 154
- `VehicleObject.IsStolen() : Bool` — public function, line 162
- `VehicleObject.RecordHasTag(tag : CName) : Bool` — public function, line 167
- `VehicleObject.RecordHasTag(vehicleRecord : Vehicle_Record, tag : CName) : Bool` — public function, line 177
- `VehicleObject.OnRequestComponents(ri : EntityRequestComponentsInterface)` — protected event, line 193
- `VehicleObject.OnTakeControl(ri : EntityResolveComponentsInterface)` — protected event, line 201
- `VehicleObject.OnGameAttached()` — protected event, line 209
- `VehicleObject.OnDeviceLinkRequest(evt : DeviceLinkRequest)` — protected event, line 227
- `VehicleObject.OnEventReceived(stimEvent : StimuliEvent)` — protected event, line 241
- `VehicleObject.OnTeleport()` — protected event, line 272
- `VehicleObject.SetInteriorUIEnabled(enabled : Bool)` — private function, line 361
- `VehicleObject.TempDisableUI(delay : Float)` — public function, line 383
- `VehicleObject.OnDelayEnableInteriorUIEvent(evt : DelayEnableInteriorUIEvent)` — protected event, line 389
- `VehicleObject.ReevaluateStealing(character : weak< GameObject >, slotID : CName, stealingAction : Bool) : Bool` — private function, line 394
- `VehicleObject.StealVehicle(thief : weak< GameObject >)` — private function, line 420
- `VehicleObject.OnWorkspotFinished(componentName : CName)` — protected event, line 427
- `VehicleObject.GetVehiclePS() : VehicleComponentPS` — public function, line 439
- `VehicleObject.GetVehicleComponent() : VehicleComponent` — public function, line 465
- `VehicleObject.GetCrowdMemberComponent() : CrowdMemberBaseComponent` — public function, line 470
- `VehicleObject.OnHUDInstruction(evt : HUDInstruction)` — protected event, line 489
- `VehicleObject.OnSetExposeQuickHacks(evt : SetExposeQuickHacks)` — protected event, line 566
- `VehicleObject.OnLookedAtEvent(evt : LookedAtEvent)` — protected event, line 682
- `VehicleObject.OnCrowdSettingsEvent(evt : CrowdSettingsEvent)` — protected event, line 688
- `VehicleObject.OnStuckEvent(evt : VehicleStuckEvent)` — protected event, line 697
- `VehicleObject.OnVehicleBumpEvent(evt : VehicleBumpEvent)` — protected event, line 727
- `VehicleObject.EscalateBumpVehicleReaction()` — private function, line 774
- `VehicleObject.OnUnableToStartPanicDriving(evt : VehicleUnableToStartPanicDriving)` — protected event, line 846
- `VehicleObject.OnHandleReactionEvent(evt : HandleReactionEvent)` — protected event, line 864
- `VehicleObject.OnTriggerPanicDrivingEvent(evt : TriggerPanicDrivingEvent)` — protected event, line 909
- `VehicleObject.PanicDrivingBehavior()` — private function, line 914
- `VehicleObject.TriggerDrivingPanicBehavior(threatPosition : Vector4)` — private function, line 929
- `VehicleObject.TriggerFearInsideVehicleBehavior()` — private function, line 948
- `VehicleObject.TriggerExitBehavior(optional maxDelayOverride : Float)` — public function, line 959
- `VehicleObject.ResendHandleReactionEvent()` — private function, line 1004
- `VehicleObject.ResetTimesSentReactionEvent()` — private function, line 1027
- `VehicleObject.CanNPCsLeaveVehicle() : Bool` — private function, line 1046
- `VehicleObject.IsTargetClose(targetPosition : Vector4, distance : Float) : Bool` — private function, line 1063
- `VehicleObject.OnHit(evt : gameHitEvent)` — protected event, line 1074
- `VehicleObject.ShouldPreventionReactToExplosion() : Bool` — public function, line 1079
- `VehicleObject.IsOnPavement() : Bool` — public function, line 1202
- `VehicleObject.OnPavement(evt : OnPavement)` — protected event, line 1207
- `VehicleObject.OnOffPavement(evt : OffPavement)` — protected event, line 1212
- `VehicleObject.IsActionQueueEnabled() : Bool` — private function, line 1217
- `VehicleObject.IsActionQueueFull() : Bool` — private function, line 1224
- `VehicleObject.OnInCrowd(evt : InCrowd)` — protected event, line 1239
- `VehicleObject.OnOutOfCrowd(evt : OutOfCrowd)` — protected event, line 1260
- `VehicleObject.IsVehicleUpsideDown() : Bool` — public function, line 1270
- `VehicleObject.ComputeIsVehicleUpsideDown() : Bool` — public function, line 1275
- `VehicleObject.GetVehicleType() : gamedataVehicleType` — public function, line 1280
- `VehicleObject.OnVehicleFlippedOverEvent(evt : VehicleFlippedOverEvent)` — protected event, line 1297
- `VehicleObject.OnStealVehicleEvent(evt : StealVehicleEvent)` — protected event, line 1302
- `BikeObject.IsTiltControlEnabled() : Bool` — public import function, line 1552
- `BikeObject.EnableTiltControl(enable : Bool)` — public import function, line 1553
- `BikeObject.IsPerformingAWheelieOrEndo(minCOMOffset : Float, minPitchAngle : Float) : Bool` — public import function, line 1556
- `AVObject.TurnOffThrusters()` — public function, line 1566
- `AVObject.TurnOnThrusters()` — public function, line 1571
- `ncartMetroObject.OnGameAttached()` — protected event, line 1607
- `ncartMetroObject.PerformYawAjustment()` — private function, line 1620
- `ncartMetroObject.TogglePitchAdjustment(on : Bool)` — private function, line 1630
- `ncartMetroObject.PerformPitchAdjustment(z : Float)` — private function, line 1644
- `ncartMetroObject.LevelOutPitch()` — private function, line 1667
- `ncartMetroObject.OnMetroPitchAdjustmentEvent(evt : MetroPitchAdjustmentEvent)` — protected event, line 1695

## `vehicleSystem.script` (28 entries)

### Doors, windows & interactions

- `VehicleSystem.GetPlayerUnlockedVehicles(out unlockedVehicles : array< PlayerVehicle >)` — public import function, line 26
- `VehicleSystem.IsVehiclePlayerUnlocked(recordID : TweakDBID) : Bool` — public import function, line 27

### Spawn, summon, ownership & garage

- `VehicleSystem.SpawnActivePlayerVehicle(optional vehicleType : gamedataVehicleType) : Bool` — public import function, line 9
- `VehicleSystem.SpawnPlayerVehicle(optional vehicleType : gamedataVehicleType, optional vehicleID : TweakDBID, optional spawnOnlyOnValidRoad : Bool) : Bool` — public import function, line 10
- `VehicleSystem.IsActivePlayerVehicleOnCooldown(optional vehicleType : gamedataVehicleType) : Bool` — public import function, line 11
- `VehicleSystem.IsPlayerVehicleOnCooldown(optional vehicleType : gamedataVehicleType, optional vehicleID : TweakDBID) : Bool` — public import function, line 12
- `VehicleSystem.ToggleSummonMode()` — public import function, line 13
- `VehicleSystem.DespawnPlayerVehicle(vehicleID : GarageVehicleID)` — public import function, line 14
- `VehicleSystem.UnregisterPlayerVehicle(vehicleID : GarageVehicleID)` — public import function, line 15
- `VehicleSystem.EnablePlayerVehicle(vehicle : String, enable : Bool, optional despawnIfDisabling : Bool) : Bool` — public import function, line 16
- `VehicleSystem.EnableAllPlayerVehicles()` — public import function, line 17
- `VehicleSystem.GetPlayerVehicles(out vehicles : array< PlayerVehicle >)` — public import function, line 25
- `VehicleSystem.GetActivePlayerVehicle(optional vehicleType : gamedataVehicleType) : PlayerVehicle` — public import function, line 28
- `VehicleSystem.TogglePlayerActiveVehicle(vehicleID : GarageVehicleID, vehicleType : gamedataVehicleType, enable : Bool)` — public import function, line 29
- `VehicleSystem.TogglePlayerFavoriteVehicle(vehicleID : GarageVehicleID) : Bool` — public import function, line 30
- `VehicleSystem.IsPlayerInVehicle(game : GameInstance) : Bool` — public function, line 43
- `VehicleSystem.IsSummoningVehiclesRestricted(game : GameInstance) : Bool` — public function, line 50
- `VehicleSystem.OnSummonVehicleFailed()` — protected event, line 104

### Mounting & passengers

- `VehicleSystem.CanDriverShootInCarChase(vehicleID : EntityID) : Bool` — public import function, line 21
- `VehicleSystem.CanPassengersShootInCarChase(vehicleID : EntityID) : Bool` — public import function, line 22

### Physics, movement & state

- `VehicleSystem.SetSuicideSpeedChancePercentage(value : Float)` — public import function, line 20

### Other

- `VehicleSystem.SetRammingAttemptDuration(value : Float)` — public import function, line 18
- `VehicleSystem.SetRammingUponCollisionDuration(value : Float)` — public import function, line 19
- `VehicleSystem.ResetChaseManager()` — public import function, line 23
- `VehicleSystem.SetChaseManagerLimit(limit : Int32)` — public import function, line 24
- `VehicleSystem.GetVehicleRestrictions() : array< CName >` — public function, line 33
- `VehicleSystem.OnVehicleSystemAttach()` — protected function, line 38
- `VehicleSystem.Resolve(vehicleID : String) : GarageVehicleID` — public import function, line 157

## `vehicleController.script` (23 entries)

### Doors, windows & interactions

- `vehicleControllerPS.SetDoorState(door : EVehicleDoor, state : VehicleDoorState, immediate : Bool)` — public import function, line 22
- `vehicleControllerPS.GetDoorState(door : EVehicleDoor) : VehicleDoorState` — public import function, line 23
- `vehicleControllerPS.SetWindowState(door : EVehicleDoor, state : EVehicleWindowState)` — public import function, line 24
- `vehicleControllerPS.GetWindowState(door : EVehicleDoor) : EVehicleWindowState` — public import function, line 25
- `vehicleControllerPS.SetDoorInteractionState(door : EVehicleDoor, state : VehicleDoorInteractionState)` — public import function, line 26
- `vehicleControllerPS.GetDoorInteractionState(door : EVehicleDoor) : VehicleDoorInteractionState` — public import function, line 27

### Visual customization (CrystalCoat) & appearance

- `vehicleController.SetLightColor(lightType : vehicleELightType, color : Color, optional inTime : Float, optional forceOverrideEmissiveColor : Bool)` — public import function, line 3
- `vehicleController.ResetLightColor(lightType : vehicleELightType, optional inTime : Float)` — public import function, line 4

### Mounting & passengers

- `vehicleControllerPS.SetAllowPassengerCameraSwitch(allow : Bool)` — public import function, line 28
- `vehicleControllerPS.GetAllowPassengerCameraSwitch() : Bool` — public import function, line 29

### Lights, radio, sound

- `vehicleController.SetLightStrength(lightType : vehicleELightType, strength : Float, optional inTime : Float)` — public import function, line 5
- `vehicleController.ResetLightStrength(lightType : vehicleELightType, optional inTime : Float)` — public import function, line 6
- `vehicleController.SetLightParameters(lightType : vehicleELightType, strength : Float, color : Color, optional inTime : Float)` — public import function, line 7
- `vehicleController.ResetLightParameters(lightType : vehicleELightType, optional inTime : Float)` — public import function, line 8
- `vehicleController.ToggleLights(on : Bool, optional lightType : vehicleELightType, optional inTime : Float, optional lerpCurve : CName, optional loop : Bool)` — public import function, line 9
- `vehicleController.AreDefaultLightsToggled() : Bool` — public import function, line 10
- `vehicleControllerPS.SetHeadLightMode(lightMode : vehicleELightMode)` — public import function, line 17
- `vehicleControllerPS.GetHeadLightMode() : vehicleELightMode` — public import function, line 18
- `vehicleControllerPS.CycleHeadLightMode(optional isPlayer : Bool)` — public import function, line 19

### Physics, movement & state

- `vehicleControllerPS.GetState() : vehicleEState` — public import function, line 15
- `vehicleControllerPS.SetState(state : vehicleEState)` — public import function, line 16

### Other

- `vehicleControllerPS.IsAlarmOn() : Bool` — public import function, line 20
- `vehicleControllerPS.SetAlarm(on : Bool)` — public import function, line 21
