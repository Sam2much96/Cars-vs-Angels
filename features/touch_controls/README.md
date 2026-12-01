# Touch controls

`features/touch_controls/touch_controls.tscn` (script `touch_controls.gd`), instanced in
`MainScene.tscn` as `TouchControls`. Shown on touch screens only (set `force_visible` to
see it on a desktop).

Port of the web version's `src/UI/Inputs/VirtualJoystick.tsx` (`VirtualJoystick` and
`CameraJoystick`) and the button cluster of `src/UI/UI.tsx` (`VirtualButton.tsx`). It
replaces the Godot 3 port's `scripts/TouchInput.gd` (tap anywhere to accelerate, tilt the
phone to steer).

## Joysticks

Both are *floating*: a touch places the joystick where the finger lands, and dragging moves
its knob up to 60 px away. They are drawn as a translucent disc with a ring, eight tick marks
and a knob (38 % of the radius) while held.

| Half of the screen | Joystick | Drives |
|---|---|---|
| left | movement (light) | presses the `up` / `down` / `left` / `right` actions with analogue strength (past a 0.2 dead zone), so it walks, drives and moves in first-person mode exactly as the keyboard does |
| right | camera (dark grey) | turns the orbit camera (`joystick_axis`), or aims in first-person mode (`look_axis`) |

## Buttons

A round cluster in the bottom-right corner (60 px buttons):

| Button | Does | Shown |
|---|---|---|
| FPS | toggles first-person mode | always (the mode has its own FIRE / ⟳ / ✕ buttons) |
| Enter | gets in or out of the car | always |
| Fly | turns the car's gravity off and lifts it | in the car |
| Land | turns the car's gravity back on | in the car |

The cluster hides in first-person mode. The pause menu's ☰ button works by touch too.

## Touch and the mouse

Godot turns touches into mouse clicks by default. First-person mode ignores those emulated
clicks, so touching the aim joystick does not fire; on touch screens the FIRE button fires.
