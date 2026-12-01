# First-person shooter mode

`features/fps/fps.tscn` (script `fps_controller.gd`), instanced in `MainScene.tscn` as `FPS`.

Port of the web version's `src/FPS/FPSController.ts` and `src/FPS/WeaponConfig.ts`, with the
overlay of `src/UI/FPSOverlay.tsx`.

## Controls

| Action | Keyboard / mouse | Touch |
|---|---|---|
| Enter / leave first-person mode (on foot) | V | the FPS button / ✕ |
| Look | mouse (captured) | right joystick |
| Move | W A S D, 10 m/s | left joystick |
| Jump | Space | — |
| Fire | left mouse button (hold for the Repeater) | FIRE |
| Switch weapon | Q or Tab | ⟳ |

Entering the mode captures the mouse, hides the player's body and puts the camera at eye
height (2 m), looking where the third-person camera was. Leaving it releases the mouse and
turns the player and the orbit camera to face where you were looking. Getting in the car or
dying leaves the mode.

## Weapons

| | Blaster | Repeater |
|---|---|---|
| Model | `gun1.glb` | `gun2.glb` |
| Damage | 25 | 15 |
| Fire | one shot per click, 0.3 s apart | automatic while held, 0.1 s apart |
| Spread | 0.01 | 0.025 |
| Range | 100 m | 80 m |
| Camera kick per shot | 0.008 rad | 0.004 rad |
| Sound | `blaster.ogg` | `blaster_repeater.ogg` |
| Crosshair | `crosshair.png` | `crosshair-repeater.png` |

The gun sits at (0.22, -0.18, -0.55) from the eye, at 0.3× scale. Each shot pushes it back
5 cm. Switching (with `weapon_change.ogg`) lowers the gun for 0.12 s, swaps it, and raises the
new one for 0.12 s.

## Shooting

Each shot is a ray from the eye with a little random spread:

1. **Angels** first: the shot hits if it passes within 1.8 m of an angel's centre.
2. **Civilians** next: within 1.2 m of their chest.
3. Otherwise the ray hits the world and leaves a small yellow spark for 0.1 s.

A hit calls the target's `take_hit(damage, direction)`, flashes the hit marker (`hit.png`)
over the crosshair for 0.18 s, and leaves a spark where it struck.

The muzzle flash (`burst.png`, shown for 0.05 s per shot) uses an image the web repo ships
but never displays.

## Other systems

- `active` is true while in the mode; `Game.fps_mode_changed(active)` is emitted.
- `look_axis` is the right joystick's input, written by the touch controls.
- `enable()`, `disable()`, `toggle()`, `fire_start()`, `fire_stop()` and `switch_weapon()`
  are what the buttons call.
- The touch buttons (FIRE, ⟳, ✕, bottom right as in the web overlay) only show on touch
  screens. Touches that Godot turns into mouse clicks are ignored, so only FIRE fires there.
