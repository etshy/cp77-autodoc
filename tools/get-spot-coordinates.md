# Grab a bay location (CET console)

1. Drive one of **your own** cars and park it exactly as it should stand in the bay, facing the way you'll drive out.
2. Open the CET console and paste (change `My spot name`):

```lua
local n="My spot name"; local v=Game.GetMountedVehicle(Game.GetPlayer()); local o=v or Game.GetPlayer(); local p=o:GetWorldPosition(); print(string.format("[AutodocSpot] %s | x=%.2f y=%.2f z=%.2f yaw=%.1f", n, p.x, p.y, p.z, o:GetWorldYaw()))
```

3. Next spot: press **↑** in the console to bring the command back, edit only the name.

Records the car's position and heading (or V's if on foot).
Every line is also saved to `<game>\bin\x64\plugins\cyber_engine_tweaks\scripting.log` — Claude collects all `[AutodocSpot]` lines from there.
