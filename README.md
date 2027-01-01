# Hex-BallDrop

**A citywide New Year's celebration for FiveM.**

![Release](https://img.shields.io/badge/release-1.0.0-blueviolet) ![Framework](https://img.shields.io/badge/framework-standalone-orange) ![FiveM](https://img.shields.io/badge/platform-FiveM-blue)

Bring your community together with a customizable rainbow glitterball, towering scaffolding, a synchronized countdown and an extravagant fireworks finale. Stage the celebration ahead of time and start it whenever you're ready.

## Features

- Glittering rainbow admin interface and citywide countdown.
- Customizable scaffolding height and smooth, timed ball descent.
- Color-changing orb with 240 animated multicolored surface glints and matching pulsing lights.
- Freemode placement preview with ground snapping and precision controls.
- Solid, frozen stripper-pole scaffolding with extended entity LOD distance.
- Local visual effects within a configurable 500-meter radius.
- Configurable, colorful cosmetic fireworks finale with no weapon projectiles or damage.
- Server-controlled event timing and late-join synchronization.
- Completed structure remains in place until cleared by an admin or restarted.
- Smooth 30-second recall animation with reusable event settings.
- Standalone operation with ACE-restricted administration.

## Requirements

- FiveM server with OneSync enabled (for server-side placement validation).
- No framework, database or external UI library required.

## Installation

1. Extract the `hex-balldrop` folder into your server's resources directory.
2. Add the following to `server.cfg`:

```cfg
add_ace group.admin hexballdrop.admin allow
add_ace group.god hexballdrop.admin allow

ensure hex-balldrop
```

3. Start or restart the resource. Assign the ACE permission to your preferred admin groups as needed.

## Commands

| Command | Description |
| --- | --- |
| `/balldrop` | Open the admin configuration and placement interface. |
| `/startballdrop` | Start the staged countdown and synchronized descent. |
| `/recallball` | Raise the ball smoothly to the top over 30 seconds, stop the current celebration and retain all settings for another drop. |
| `/cancelballdrop` | Cancel the event and clear the ball and scaffolding. |

All four commands require `hexballdrop.admin` by default.

## Hosting a celebration

1. Open `/balldrop` near your desired location.
2. Set the scaffolding height, countdown duration and fireworks duration.
3. Select **Preview placement** and position the structure.
4. Confirm placement with **E**, then select **Save setup**.
5. The structure appears for nearby players, with the ball waiting at the top.
6. When ready, run `/startballdrop`. The countdown appears citywide and the ball descends to its landing height at zero.
7. Enjoy the fireworks! Once the finale ends, the ball and poles remain in place.
8. Use `/recallball` to raise the existing ball over 30 seconds. Once it reaches the top, use `/startballdrop` to repeat the original countdown and fireworks. Starting a new drop is disabled during recall. Recalling during a descent raises the ball from its current position. Already launched non-looped fireworks may finish naturally.
9. Use `/cancelballdrop` or the admin menu's cancellation option to clear the structure before staging another event.

### Placement controls

| Control | Action |
| --- | --- |
| Aim | Position the structure in freemode. |
| Z | Toggle free aiming / fixed placement. |
| Arrow keys | Adjust position along world axes. |
| Shift + arrow keys | Make precise adjustments. |
| E | Confirm placement. |
| Backspace | Cancel preview. |

The preview is local to the admin and has no collision. Confirmed placement must be within 75 meters of the admin by default.

## Configuration

Edit `config.lua` to customize the resource for your server.

| Setting | Default | Purpose |
| --- | --- | --- |
| `Permission` | `hexballdrop.admin` | Required admin ACE permission. |
| `Radius` | 500 m | Local celebration visibility radius. |
| `Pole` | `prop_strip_pole_01` | Scaffolding model. |
| `PoleSpacing` | 2.5 m | Vertical spacing between poles. |
| `OrbRadius` | 1.56 | Base orb radius parameter. |
| `MarkerRadiusFactor` | 2.0 | Calibrates glitter coverage and landing height to the rendered marker. |
| `PlacementRange` | 75 m | Maximum placement distance. |
| `MaxHeight` | 100 m | Maximum scaffolding height. |
| `MaxDuration` | 3,600 s | Maximum countdown duration. |
| `FireworkDuration` | 45 s | Default finale duration. |
| `MaxFireworkDuration` | 600 s | Maximum finale duration. |
| `FireworkInterval` | 250 ms | Delay between fireworks waves. |
| `FireworkCount` | 16 | Launch/burst pairs per wave. |

The default minimum height is 5 meters; countdown and fireworks durations have a minimum of 5 seconds.

## Performance and behavior

Glitter geometry is precalculated, proximity checks run every 200 ms, and sparkle density gradually decreases with distance (240 glints within 100 meters, down to 80 at the edge of the default radius). Fireworks processing is inactive until the finale.

The server maintains the event state and timing. Nearby clients render the scaffolding, orb and fireworks locally; the countdown is citywide. Firework patterns may differ between clients, and network latency can cause minor timing differences. The default finale is intentionally dense; reduce `FireworkCount` or increase `FireworkInterval` if needed.

The orb uses native sphere markers rather than a custom emissive model. Actual pole draw distance, collision geometry and marker appearance depend on GTA's renderer and model assets. Event state is held in memory and does not survive a server or resource restart. Players joining after the finale see the retained structure without replaying the celebration.

## Credits

Developed by **JustJason-Dev** · JustJason Designs

[GitHub](https://github.com/JustJason-Dev)
