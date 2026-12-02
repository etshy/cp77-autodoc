# Autodoc — "a ripperdoc for your ride"

Design for a Cyberpunk 2077 (game 2.5) mod: immersive, paid vehicle repair at garage bays around Night City.
Status: **approved by the user 2026-12-01** (with the swap-only-when-needed, modded-car and Vortex additions); locations still being scouted by the user.

## Intent

Repairing your car should feel like part of the game, not a mod: pull into a mechanic's bay, a native dialogue-style choice pops up, you pay, the screen fades, and your ride comes back **fully** fixed — every missing door, broken window and flat tyre.

It replaces the user's current mod, *Yet Another Repair Garage* (CET/Lua, Nexus 29809), whose problems are: you must **wait several seconds** before you can confirm, its menus don't look native, and it **grants Engineering XP** for a repair you paid someone else to do.

## Goals

- Native-looking interaction choices, indistinguishable from vanilla dialogue choices, including the vanilla **skill-check** look.
- Immediate confirm — no timers before you can choose.
- Price driven by how damaged the car actually is.
- A full repair that restores detached parts.
- Rock-solid stability: no crashes, no leftover state, cheap at runtime.

## Non-goals (for v1)

- Mechanic NPCs or on-foot interaction (planned later: "C" path — driver's seat now, on-foot later).
- Tuning/upgrades, selling cars, insurance.
- Any map editing (no opening garages, no new collision). Bays sit **in front of** real garages.

## Anti-goals (fails even if it "works")

- V left standing beside an empty spot, or the car left 40 m away with no explanation.
- Paying and receiving a car that's still missing parts.
- Any prompt for cars V doesn't own.
- Engineering XP for repairs.
- Breaking or fighting with Vanguard Auto (the user's car-dealer/insurance/persistence mod).

## Decided by the user

| Topic | Decision |
|---|---|
| Name | **Autodoc** — "a ripperdoc for your ride" |
| Where the prompt appears | From the **driver's seat**, stopped in a bay. On-foot/mechanic NPC later. |
| Confirm | Native interaction choice, instant. No waiting timer. |
| Haggling | Extra choice gated by **Technical Ability**, vanilla skill-check style; lowers the price. |
| XP | None. |
| On confirm | **Fade to black** + repair sounds + in-game clock advances (~1 h), then fade back in. |
| Repair scope | **Full result every time**: health, body, glass, tyres, and detached doors/hood/trunk/bumpers. |
| How full repair is done | **Only swap when needed.** If parts are missing (detached doors/hood/trunk/bumpers, and anything else in-place can't restore), **swap** the wreck for a fresh copy (approach B). Otherwise **repair in place** (health, dents, glass if restorable, tyres) — no swap. Player sees the same flow either way. |
| Modded cars | **Must work** with mod-added cars (TweakXL/ArchiveXL vehicles bought via dealer mods), as long as they're in V's garage. Unknown models priced by vehicle class. |
| Installation | **Through Vortex** (Nexus "Mod Manager Download"). |
| Unowned cars (stolen, borrowed, quest) | **Nothing at all** — no prompt, no refusal line, script ignores them. |
| Locations | **The user's own picks** (being scouted), bays **in front of** garages, vanilla map only. Not Yet Another Repair Garage's list. |
| Yet Another Repair Garage | User disables it while using Autodoc. |
| Vehicles | **Cars and motorcycles.** Bikes go through the same bays and swap; they need their own in-game tests and their own damage/pricing model (no doors/glass). |
| Release | **Public release on Nexus.** Bays in an editable data file (other people will add bays), Mod Settings menu, localization-ready strings, and **our own** car-value table (do not copy Yet Another Repair Garage's). |
| Finding bays | **World map + minimap pins** with a vanilla service-style icon, like shops. |
| Tech stack | **redscript + Codeware** (TweakXL/ArchiveXL if useful). No CET at runtime, no RED4ext C++. |

## Approaches considered (full repair)

- **A. Repair in place only** — vanilla repair event, deformation/glass reset, tyre reset, door state reset. *Verified in game: restores health only; detached doors/hood/glass never come back* (the game has no "reattach part" function; detached parts become separate physics debris). Rejected: violates the "fully fixed" goal.
- **B. Swap in a fresh copy behind the fade** — **chosen when parts are missing**. Verified working in game (details below).
- **A + B combined** (user's call): A when it's enough, B only when something is missing. Fewer swaps = fewer risks (traffic-state spawns, mod interactions).

### Detecting "needs a swap"

- Doors, hood, trunk: `VehicleComponentPS.GetDoorState(EVehicleDoor.*) == VehicleDoorState.Detached` — **verified in game 2026-12-01** (shot-off hood reported Detached; in-place repair does not bring it back).
- Glass: **verified 2026-12-01** — a broken window's `window_*` `PhysicalMeshComponent` reports `IsEnabled() == false`; `DestructionResetGlass` turns it back on. So glass is detected and repaired in place, **no swap**.
- Flat tyre: `GetFlatTireIndex() != -1`. Fixing it in place works **until save/load: the flat comes back** (verified 2026-12-01; health and dents stayed fixed, no Vanguard tyre activity in the log). So a **flat tyre triggers the swap**.
- Bumpers and other detachables: each model's `Vehicle_Record.Destruction().DetachableParts()` lists its parts with their component names. A part whose components are all absent or off has fallen off → swap. Seen in game: shot-off front bumper's `bumper_f_*` components vanished from the car. Pending one clean-vs-damaged probe to confirm on the same car.
- **Rule if a part can't be detected**: check whether in-place repair restores it. If in-place restores it → no swap needed for it. If not and it can't be detected → swap whenever the car's damage is above a threshold where such parts typically fall off (e.g. health < 50 %), and say so to the user before shipping.
- **C. Wait for real (leave the car, come back later)** — rejected for v1: needs the on-foot path and NPC/prop work.

## The player-facing flow

1. V drives an **owned** car into a bay and comes to a stop.
2. Choices appear (wording is the builder's to polish, in Night City voice):
   ```
   ▸ Repair vehicle — €$4,200
   ▸ [Technical Ability 12] "I know what's wrong with it. Cut me a deal."
   ▸ Leave
   ```
   - Undamaged car: a single line, *"Nothing to fix"* (plus Leave).
   - Can't afford: the repair line is shown **greyed out**, like an unaffordable vendor item.
   - Tech check below threshold: shown greyed, like vanilla failed checks. Usable **once per visit**; on success the price line updates.
3. Confirm → money removed → fade to black, repair sounds, clock +~1 h → swap (invisible) → fade in, V in the driver's seat of a perfect car, in the bay.
4. Leaving the bay or driving off hides the prompt.

## Verified technical facts (from in-game spikes, `spike/` folder)

- In-place repair can't restore detached parts (see approach A).
- **Swap recipe that works** (whole thing ≈ 3 s):
  1. Instant unmount of V (`UnmountingRequest`, `isInstant`).
  2. `VehicleSystem.DespawnPlayerVehicle(Cast<GarageVehicleID>(recordID))`.
  3. `VehicleSystem.SpawnPlayerVehicle(type, recordID, false)` — succeeds, no cooldown hit.
  4. The fresh car has a **different EntityID**; catch it with Codeware `Entity/Attached` + `EntityTarget.RecordID(recordID)`.
  5. It spawns 30–60 m away on a road and starts the vanilla summon drive.
  6. **Teleport must happen with V already mounted** (planned order: mount V first, then teleport car+V). Reason: if the fresh car lands in **traffic physics state** (seen: `traffic=true, speed=0` near enclosed spots), teleports are silently ignored; a player-driven car is never in traffic state. *The mount-first version compiles but has not been run in game yet.*
  7. Teleport target Z **+0.25 m** (vanilla does this), retry every 0.5 s until within 2 m horizontally; summon AI typically undoes the first 1–2 attempts.
- Only works for cars in V's garage (`VehicleSystem.IsVehiclePlayerUnlocked(recordID)`) — matches the "unowned = nothing" decision.
- Vanguard Auto re-recognises the fresh car (`status=INSURED`), no errors across ~6 swaps.

## Constraints

- Game 2.5. Installed and relied on: RED4ext, redscript, Codeware, TweakXL, ArchiveXL, Mod Settings, CET (dev only).
- Heavily modded install (150+ script mods). Use `@wrapMethod`, never `@replaceMethod`; prefix all global names; don't declare natives another mod may also declare.
- Performance: no per-frame work. Bay proximity checks only while V is driving, on a `DelaySystem` timer (~0.5 s), plain distance math against a short list.
- Stability: re-validate every entity reference after each delay (`IsDefined`), never keep strong refs to world entities, clean up on session end / load / death / fast travel. A failed step must leave V either in a car or on foot safely — never stuck.
- **Deployment rule:** nothing is copied into the game folder without the user's go-ahead, and only while the game is closed. Compile-check first in an isolated folder (see Workflow).

## Proposals the builder should treat as decided unless the user objects

(My calls, stated to the user, not explicitly confirmed.)

- **Price** = car value × damage factor × markup (default 0.5, user 2026-12-02). Car value from our own per-model table (built from vanilla data such as the game's vehicle dealer prices / vehicle class, never copied from another mod), fallback value by vehicle class for unknown models (mod cars).
- **Choice hub while mounted**: vanilla already shows dialogue choices while V sits in a car (quest scenes), so the mounted hub is the expected path. If the spike shows it can't be done, fall back to a vanilla-style "hold [key] — Autodoc" prompt that opens the same choices once stopped. Moving to the on-foot path is **not** an acceptable fallback for v1 without asking the user.
- **Vanguard Auto damage persistence**: Vanguard's code is sealed (compiled RED4ext plugin + encrypted resources), so it can't be read or hooked by name. Test first (repair → save → reload → resummon). If it re-applies damage, stop and bring it to the user; don't build a workaround (e.g. re-repair on every spawn) without their OK. Vanguard is not a dependency.
- **State that must survive the swap**: CrystalCoat paint/livery (expected to persist, since it's stored per garage vehicle — verify in game). Radio station and lights: nice-to-have restore. **Hide the prompt when the car has any passenger** (companion/hangout mods) so the swap never has to handle NPCs.
  Damage factor = missing health % **plus** a surcharge for each detached part, broken glass and flat tyre — a car at 100 % health but missing a door must still cost something and must not show "Nothing to fix".
- **Haggle**: Technical Ability threshold 12 (user, 2026-12-01), **25 % off**, once per visit.
- **Prompt hidden** while in combat, wanted by police (heat), or during scripted/quest driving.
- **Fallback** if the teleport is refused 10 times even with V inside: leave V driving the fresh car where it is; on fade-in show a short line, e.g. *"Parked it out front for you, choom."* Money is still taken (the car *is* fully repaired).
- Tunables (markup, haggle %, threshold, time skip) exposed via **Mod Settings** if cheap to do; otherwise constants in one place.

## Left to the builder

- How the native choice hub is driven (interaction/dialog choice hub via blackboard vs Codeware helpers) — **the look is the requirement**, the mechanism is free. Spike it early; it's the main remaining unknown.
- Localization approach, sound choice for the repair, exact fade/time-skip API.
- Module/file layout, naming, whether TweakXL records are used.
- "Stopped" definition (speed threshold + dwell time) and bay radius (~4 m suggested).
- Bay data file format (TweakXL records vs JSON via a Codeware/RedFileSystem reader) and the mappin icon choice.
- Motorcycle damage factor details (health + flat tyres; no doors/glass).

## Open items

- **Locations:** user is scouting with `tools/get-spot-coordinates.md`; coordinates come from CET's `scripting.log` (`[AutodocSpot]` lines). Each bay needs one in-game check.
- **Vanguard damage persistence:** Vanguard logs "damage marked for <car>". Must verify after an Autodoc repair: save → reload → resummon, the car stays perfect. If Vanguard re-applies damage, find its hook or notify it.
- **Mount-first teleport** not yet run in game (see fact 6).
- **Motorcycle swap** not yet tested (the bike seat slot may differ from `seat_front_left`).
- **CrystalCoat persistence** across the swap not yet verified.
- **Missing-part detection** for bumpers (glass and doors/hood/trunk done; see "Detecting needs a swap").
- **Modded cars** not yet tested.
- One spike run showed the car 8.5 m from the bay 3 s after mounting — probably the user driving off; recheck in the real build.

## Vehicle API survey (2026-12-01)

Damage state the game keeps, and what clears it (all in vanilla `vehicleComponent(PS).script`):
- Health, destroyed flag, burning (DOT status effects), systems → `VehicleComponent.RepairVehicle()` (private; reached via `VehicleRepairEvent` or an `@addMethod`).
- Dents → `DestructionResetGrid()` resets the visual only; `VehicleVisualDestructionSetup()` rewrites the stored grid from the record; `ForcePersistentStateChanged()` on the PS makes it stick (Yet Another Repair Garage's approach).
- Engine smoke → `m_damageLevel` (only escalates) + `BreakAllDamageStageFX` / `UpdateDamageEngineEffects`.
- Bumper bend → `m_bumperFrontState`, `m_bumperBackState` and the `*_destruction` anim inputs.
- **CrystalCoat**: any detached part calls `SignalDamageToVehicleVisualCustomization` → paint switched off and `SetVehicleVisualCustomizationnBlockedByDamage(true)`; vanilla never unblocks. Repair must unblock and re-run `ExecuteVehicleVisualCustomization(true,false,true)` when it was active. **Swap path: verify the fresh copy keeps CrystalCoat.**
- Exploded: `PS.GetHasExploded()` → on load re-applies burnt appearance + `DetachAllParts` → always swap.
- Summon availability: `VehicleSystem.IsPlayerVehicleOnCooldown(type, recordID)` — check before offering a swap (cooldown after the car was destroyed).
- Nothing vehicle-specific in Codeware beyond `GetComponents()`; TweakXL gives record access (`Destruction().DetachableParts/Glass/Wheels`, `VisualDestruction()`).

## Repair research results (2026-12-01/02, in game)

- **Dents, glass, smoke, health**: the in-place repair (YARG-style: reset stored state, `VehicleVisualDestructionSetup`, `ForcePersistentStateChanged`) holds after walking away. Verified.
- **Flat tyre**: fixed for the moment, but the game restores the *physics* flat (`GetFlatTireIndex` returns again; the car has no flat-tyre meshes) on reload and when the car streams back in after V walks away — and sends the same `VehicleToggleBrokenTireEvent` as a real puncture. YARG has the same problem. Autodoc remembers repaired cars and re-fixes on load, on entering, and on any break event that has no hit (`OnDamageReceived`/`OnGridDestruction`) within 1 s.
- **Missing parts**: a forced appearance rebuild (switch to burnt and back) restores every part for ~0.2 s, then the engine re-detaches them. Trace showed **no script-visible event** in between (no part-detached event, door state, grid event): the detached list lives in native data. Not fixable from redscript → swap. Only a RED4ext plugin could go further (out of scope).
- **Swap (mount-first)**: verified 2026-12-02 — fresh car spawned 35 m away, V mounted, 1 teleport, 0.0 m from bay, stayed put. The fresh car can pick up dents while driving in → finish every swap with the in-place repair. `SpawnPlayerVehicle` returned false although the car spawned (don't trust the return value).
- Side effect of research: setting a detached hood's door state to Closed leaves state "Closed" with the hood missing; the record-based part check still catches it.

## REDmod data findings (2026-12-02)

Source: `<game>/tools/redmod/tweaks/base/gameplay/static_data/database/`.
edmod	weaksase\gameplay\static_data\database\`.
- `vehicles/summon_setup.tweak` (`Vehicle.summon_setup`): vanilla summon **repairs/replaces** cars natively (`silentRepairTreshold 60`, `repairCostMultiplier`, `repairCooldownMax 300`, messages RepairCost/FreeRepair/Replacement). No script entry point — engine only. Also `simpleSpawn` (false) + `simpleSpawnDistanceMin 5` / `simpleSpawnBehindPlayerDistanceMax 50`: candidate to spawn the swap car right behind V (flip via TweakXL at runtime, test). `spawnDistanceMin/Max 30–100` = where a new car is created; `summonDistanceMin/Max 25–250` = range where an existing car drives to V. No vanilla fee was seen during our respawn.
- `vehicles/vehicle_destruction.tweak` (`Vehicle.vehicle_destruction_percentage_weights`): the game's own damage metric weights — grid 40, detachable parts 30, windows 15, wheels 10, lights 5; first flat at 50 % health, second at 25 %; puncture chance 0.25. **Use for the pricing damage factor (Task 5).**
- Car prices: `content_assignment/vehicle_assignments.tweak`, package `EconomicAssignment`, one `ValueAssignment` per player car with `overrideValue` (e.g. Alvarado 38000, Type-66 Nomad 99000), tiers Tier1–4 = 20k/50k/100k/200k. Read with `TweakDBInterface.GetInt(EconomicAssignment.<record>.overrideValue)`. **Use for vehicle value (Task 5)**; modded cars without one fall back to type defaults.
- **Pricing modded cars** (decided order): 1) `EconomicAssignment.<record>.overrideValue` (vanilla player cars); 2) `<record>.dealerPrice` flat (Virtual Car Dealer convention — 24 mod cars in the user's install, e.g. Supra HKS 165000, GT500 70000); 3) estimate from `vehicleUIData.horsepower` fitted on vanilla: cars `810 * hp^0.684` (R² 0.71, n=34), bikes `79 * hp^1.307` (n=5, rough); 4) type median (car 41000, bike 66000); user per-model override in values.yaml wins over all.
- Detachable parts detach by dent grid: each part lists `gridCells` + `threshold` (Alvarado hood cells 6,7 @0.8, plate 0,1 @0.07). Hypothesis under test: rebuild after clearing stored dents keeps parts.
- `vehicleController.script`: `vehicleControllerPS` power state (Default/On/Disabled/Destroyed), lights, alarm — polish only (lights/engine during fade), no damage data.
- Per-car destruction: `vehicles/cars/<model>.tweak` → `destruction = Vehicle.VehicleDestructionParams<Model>` (glass list with components and thresholds, detachable parts, wheels with `hitsToFlatten`).

## Compatibility with vehicle-persistence mods (2026-12-02)

- **Improved Vehicle Persistence (FIX, Nexus 32527, read from source):** keeps cars from despawning by *stashing* them: it calls `VehicleSystem.EnablePlayerVehicleID(id, false, false)` (Codeware) so the game no longer lists them as unlocked, keeps its own persistent list, and sets `VehicleComponentPS.SetIsPlayerVehicle(true)` on attach. It re-owns a car (`EnablePlayerVehicleID(id, true, false)`) only when the player picks it in the garage menu (`ReleaseForSelection`). It `@replaceMethod`s `VehicleSystem.IsSummoningVehiclesRestricted`.
  - **Consequence 1 — ownership check:** with IVP, `IsVehiclePlayerUnlocked(recordID)` is **false** for stashed cars. Eligibility must accept `IsVehiclePlayerUnlocked(recordID) || vehicle.IsPlayerVehicle()` (the PS flag IVP sets). Task 6 changes accordingly.
  - **Consequence 2 — swap:** `SpawnPlayerVehicle` on a stashed (disabled) car will likely fail. Before the swap, re-own it with `EnablePlayerVehicleID(id, true, false)` (IVP re-stashes it on its next sync), or call IVP's `ReleaseForSelection` when the module exists (`@if(ModuleExists("VehiclePersistence.System"))`). Test with IVP enabled before release.
  - Our tyre/part hooks (`OnGameAttach`, etc.) are `@wrapMethod` like IVP's, so they chain.
- **Vanguard Auto:** logic is encrypted (sealed `.bin` + `VanguardRuntime.dll`); not inspected by choice. Known only from behaviour: logs `damage marked`, recognises swapped cars as INSURED, does not cause the dent/tyre restores (verified with it disabled). Compatibility = black-box tests, or ask the author (Cyb3rPho3nix) for a supported hook.

## Modded cars

- Dealer-mod cars (TweakXL/ArchiveXL records) that V owns are normal player vehicles: `IsVehiclePlayerUnlocked`, despawn/spawn by record ID, and `Entity/Attached` by record ID should all work the same. **Must be tested with at least two mod cars** the user owns (e.g. a dealer-mod Supra/Evo) — mod cars sometimes have incomplete destruction/door setups.
- Never assume vanilla-only record names; anything keyed by model falls back by vehicle class/type.

## Packaging for Vortex / Nexus

- Release = a `.zip` whose root mirrors the game folder, e.g. `r6\scripts\Autodoc\*.reds`, `r6\tweaks\Autodoc\*.yaml` (+ `archive\pc\mod\Autodoc.archive(.xl)` only if assets are added). Vortex's Cyberpunk extension deploys that layout with no installer script.
- Requirements listed on the Nexus page (and in a README): RED4ext, redscript, Codeware, TweakXL, Mod Settings (+ ArchiveXL if used). Vortex users install those from Nexus too.
- **During development**, prefer handing the user a build `.zip` to install through Vortex (keeps their install Vortex-managed and needs no direct writes to the game folder). Direct copies only with the user's go-ahead and the game closed.
- A build script in the repo produces the zip; spike files (`r6\scripts\AutodocSpike\`) must never ship and must be removed from the user's install before testing the real mod.

## Workflow notes

- Vanilla script sources: `<game>\tools\redmod\scripts` (read these, don't guess APIs).
- Compile-check: `<game>\engine\tools\scc.exe -compile <dir> -customCacheDir <dir> -outputCacheFile <file>` in a scratch folder containing a copy of `r6\cache\final.redscripts`, the mod's `.reds`, and Codeware's `.reds` from `red4ext\plugins\Codeware\Scripts`. On failure scc shows a **Windows popup** — it is not the game.
- redscript gotchas met so far: `cb` is reserved; `FTLog` doesn't reach the CET console — declare `native func LogChannel(channel: CName, text: script_ref<String>)`; stat pools take `Cast<StatsObjectID>(entityID)`.
- Game path: `H:\SteamLibrary\steamapps\common\Cyberpunk 2077`. Spike files currently in `r6\scripts\AutodocSpike\` — remove before shipping.
