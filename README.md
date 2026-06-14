<div align="center">

# OrusWare Tween

Roblox tween teleport library built for clean `loadstring` usage.

![Luau](https://img.shields.io/badge/Luau-Ready-00A2FF?style=for-the-badge)
![Loadstring](https://img.shields.io/badge/Loadstring-Supported-111827?style=for-the-badge)
![Version](https://img.shields.io/badge/Version-1.0.0-22C55E?style=for-the-badge)

</div>

```lua
local TweenTeleport = loadstring(game:HttpGet("https://raw.githubusercontent.com/ritsuakano-dev/OrusWare-Tween/main/tweenteleport.luau"))()
```

## Features

- Loadstring-ready library that returns a reusable API table.
- Uses a safe `cloneref` wrapper when the executor provides it.
- Supports `Vector3`, `CFrame`, `BasePart`, `Model`, `Attachment`, and instances with a child `BasePart`.
- Caches Roblox services once for better runtime performance.
- Cancels the previous active tween before starting a new one.
- Stores named locations for cleaner scripts.

## Loadstring

Use the raw GitHub file directly:

```lua
local TweenTeleport = loadstring(game:HttpGet("https://raw.githubusercontent.com/ritsuakano-dev/OrusWare-Tween/main/tweenteleport.luau"))()
```

## Quick Start

```lua
local TweenTeleport = loadstring(game:HttpGet("https://raw.githubusercontent.com/ritsuakano-dev/OrusWare-Tween/main/tweenteleport.luau"))()

TweenTeleport.Teleport(Vector3.new(0, 10, 0), {
	Duration = 1,
	EasingStyle = Enum.EasingStyle.Linear,
	EasingDirection = Enum.EasingDirection.Out
})
```

## Named Locations

```lua
local TweenTeleport = loadstring(game:HttpGet("https://raw.githubusercontent.com/ritsuakano-dev/OrusWare-Tween/main/tweenteleport.luau"))()

TweenTeleport.SetLocations({
	Spawn = Vector3.new(0, 10, 0),
	Shop = CFrame.new(100, 5, -25)
})

TweenTeleport.ToLocation("Spawn", {
	Duration = 0.75,
	Offset = Vector3.new(0, 3, 0)
})
```

## API

| Function | Description |
| --- | --- |
| `TweenTeleport.Teleport(target, options)` | Tweens your character root part to a target. Alias: `TweenTeleport.Tween`. |
| `TweenTeleport.ToLocation(name, options)` | Tweens to a saved location. |
| `TweenTeleport.SetLocations(locations)` | Replaces all saved locations with a table. |
| `TweenTeleport.AddLocation(name, target)` | Adds or updates one saved location. |
| `TweenTeleport.RemoveLocation(name)` | Removes one saved location. |
| `TweenTeleport.GetLocation(name)` | Returns one saved location. |
| `TweenTeleport.Cancel()` | Cancels the active tween. |
| `TweenTeleport.IsTweening()` | Returns `true` while a tween is active. |
| `TweenTeleport.SetDefaultOptions(options)` | Updates default tween options. |

## Options

| Option | Type | Default |
| --- | --- | --- |
| `Duration` | `number` | `1` |
| `TweenInfo` | `TweenInfo` | `nil` |
| `EasingStyle` | `Enum.EasingStyle` | `Enum.EasingStyle.Linear` |
| `EasingDirection` | `Enum.EasingDirection` | `Enum.EasingDirection.Out` |
| `RepeatCount` | `number` | `0` |
| `Reverses` | `boolean` | `false` |
| `DelayTime` | `number` | `0` |
| `Offset` | `Vector3`, `CFrame`, or `number` | `nil` |
| `Yield` / `Wait` | `boolean` | `false` |
| `RootPart` | `BasePart` | Local character `HumanoidRootPart` |
| `RootPartName` | `string` | `"HumanoidRootPart"` |
| `WaitForCharacter` | `boolean` | `true` |
| `WaitForRootPart` | `boolean` | `true` |
| `RootPartTimeout` | `number` | `5` |

## Example With Parts

```lua
local TweenTeleport = loadstring(game:HttpGet("https://raw.githubusercontent.com/ritsuakano-dev/OrusWare-Tween/main/tweenteleport.luau"))()

local finishPart = workspace:WaitForChild("Finish")

TweenTeleport.Teleport(finishPart, {
	Duration = 1.25,
	Offset = 3,
	Wait = true
})
```

## License

MIT
