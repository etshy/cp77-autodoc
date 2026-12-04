# Autodoc — a ripperdoc for your ride

Drive one of your own cars or bikes into an Autodoc garage bay and stop. A dialogue-style choice pops up with a repair quote:

- **Fix her up.** The screen fades to black, you hear the ripperdoc at work, time moves on, and you open your eyes in a repaired car.
- **Cut me a deal.** With enough Technical Ability you can haggle the price down once.
- **Not today.** The offer comes back once you leave the bay, or get out and back in.

Prices follow the damage and the vehicle's value: vanilla price, a dealer mod's price, or an estimate from horsepower. Light damage is fixed in place. Missing parts, flat tyres, or a wreck get you a fresh copy of the same car, parked in the bay, with the same paint job.

Bays show on the world map, under **Services** and under **Custom › Autofixer**.

## Requirements

- [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380)
- [redscript](https://www.nexusmods.com/cyberpunk2077/mods/1511)
- [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780)
- [TweakXL](https://www.nexusmods.com/cyberpunk2077/mods/4197)
- [Mod Settings](https://www.nexusmods.com/cyberpunk2077/mods/4885)
- [ArchiveXL](https://www.nexusmods.com/cyberpunk2077/mods/4198) (needed by Mod Settings)

Tested on Cyberpunk 2077 2.5.

## Install

Install the zip with Vortex (or extract it into the game folder). Everything goes under `r6\scripts\Autodoc` and `r6\tweaks\Autodoc`.

## Compatibility

- **Yet Another Repair Garage:** it does the same job at the same kind of spot. Disable it.
- **Improved Vehicle Persistence:** supported. A car it keeps parked in the world is handed back to your garage before a swap.
- Modded cars work, including dealer-mod cars.

When there's nothing to offer, nothing shows: in a stolen or borrowed car, as a passenger, or while wanted.

## Settings

Mod Settings › **Autodoc**:

| Setting | Default | |
|---|---|---|
| Price markup | 0.5 | Price as a share of the vehicle's value, scaled by damage. 0.5 = a wreck costs half the car's value. |
| Haggle discount | 0.25 | Taken off the price when the haggle check passes. |
| Haggle Technical Ability | 12 | Technical Ability needed to haggle. |
| Hours skipped | 1 | In-game hours that pass during a repair. 0 = none. |
| Show map pins | on | Bay pins on the map. |
| Debug logging / Free repairs | off | For bug reports and testing. |

## Adding bays

Bays are TweakXL data, so another mod (or your own `.yaml` in `r6\tweaks`) can add more. Stand where the car should be, facing the way it should face, and note the position and heading. In the CET console:

```lua
local p = Game.GetPlayer():GetWorldPosition() print(p.x, p.y, p.z, Game.GetPlayer():GetWorldYaw())
```

Then:

```yaml
Autodoc.Bays.my_garage.position:
  $type: Vector3
  $value: { x: -503.46, y: 2387.49, z: 44.01 }
Autodoc.Bays.my_garage.yaw:
  $type: Float
  $value: 41.9
# optional, default 4.0 (metres)
Autodoc.Bays.my_garage.radius:
  $type: Float
  $value: 4.0

Autodoc.Bays.list:
  - !append Autodoc.Bays.my_garage
```

Pick a spot with room around it and a flat floor: a swapped car is placed exactly there.

## Vehicle values

Set your own value for a car the price estimate gets wrong. Use the record name without `Vehicle.`:

```yaml
Autodoc.Values.v_sport2_villefort_alvarado_player:
  $type: Int32
  $value: 30000
```

## License

[MIT](LICENSE)
