# Camera: third-person orbit

`features/camera/orbit_camera.gd`, on the `Camera` node of `MainScene.tscn`.

Port of the web version's `src/Camera/CameraController.ts`. The camera sits on a sphere of
radius `distance` around the target, at angles `yaw` (around) and `pitch` (above), and looks
at it. The target is `Game.focus_position()`: the car while driving, otherwise the player.

## Controls

| Input | Effect |
|---|---|
| J / L | orbit left / right |
| I / K | orbit up / down |
| Right mouse button + drag | orbit (0.004 rad per pixel), ignored while the mouse is captured |
| Right on-screen joystick | orbit (see the touch controls feature) |

## Tuning (exported on the node)

| Property | Default | Web |
|---|---|---|
| `distance` | 7 | `distance` |
| `yaw` | π (behind) | `yaw` |
| `pitch` | 0.35 rad (~20° down) | `pitch` |
| `yaw_speed`, `pitch_speed` | 2, 1.5 rad/s | `yawSpeed`, `pitchSpeed` |
| `pitch_min`, `pitch_max` | 0.05, 1.3 rad | `pitchMin`, `pitchMax` |
| `mouse_sensitivity` | 0.004 | `mouseSensitivity` |
| `target_height` | 1 m | — looks 1 m above the target's origin, which is at its feet / wheels |

## Chase behaviour

The web camera only moves when you move it. The Godot 3 port had a fixed chase camera on the
car instead, which suits keyboard driving, so `auto_align_when_driving` (on by default) keeps
it: while driving, once there has been no manual camera input for `auto_align_delay`
(1.5 s), the yaw eases back behind the car at `auto_align_speed`. Turn it off for the web
version's pure orbit. The car's own `Camera3D` is kept but no longer current.

## Other systems

- `Game.camera` points to this camera.
- `follow = false` leaves the camera alone, for first-person mode and the death camera.
- `joystick_axis` is the right on-screen joystick's input, written by the touch controls.
- `look_at_target(position)` places the camera on its orbit around any point.
