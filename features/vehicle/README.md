# Vehicle: the Dodge Charger

`features/vehicle/dodge_charger.tscn` (script `vehicle.gd`, class `CarClass`), instanced in
`MainScene.tscn` as `VehicleBody3D`. Moved here from `scenes/Dodge_Charger.tscn` and
`scripts/car.gd`.

Port of the web version's `src/Vehicle/Vehicle.ts` onto Godot's `VehicleBody3D`. The web
version simulates the car with cannon-es' `RaycastVehicle`; Godot's `VehicleBody3D` and
`VehicleWheel3D` are the same raycast-vehicle model, so the car keeps its Godot 3 wheels
and suspension.

## Controls

| Action | Key | Web |
|---|---|---|
| Accelerate / reverse | W / S, ↑ / ↓ | `ACCELERATE` / `REVERSE` |
| Steer | A / D, ← / → | `currentSteer` eased toward ±`maxSteerVal` |
| Brake | Space | `BRAKE` |
| Fly (gravity off, lift while held) | P | `toggleGravity(false)` + `LIFT` |
| Land (gravity back on) | O | `toggleGravity(true)` |
| In the air: thrust / turn / nose up | W / A D / S | `THRUST` / `YEW_LEFT` `YEW_RIGHT` / `YEW_UP` |

The car only responds while `is_driving` is true. Setting `is_driving` emits
`Game.vehicle_entered` / `Game.vehicle_exited`.

## Tuning (exported on the node)

| Property | Default | Meaning |
|---|---|---|
| `max_torque`, `max_rpm` | 200, 500 | engine force, falling off as the wheel nears `max_rpm` |
| `max_steer` | 0.6 rad | widest steering angle (the web's `maxSteerVal`) |
| `steer_speed` | 5 | how fast the wheel eases toward its target (`steerSpeed`) |
| `brake_force` | 5 | brake applied while Space is held |
| `lift_accel`, `thrust_accel` | 2.5 m/s² | the web's `lift` and `thrust` (12 500 N on a 5 000 kg car) as accelerations, so they hold for any mass |
| `turn_step` | 0.005 rad/s | angular velocity added per physics step in the air (`turn`) |
| `start_driving` | true | whether the player starts in the car |
| `void_height` | -15 | below this height the car counts as fallen off the map |

Flight turns off gravity for the car only (`gravity_scale = 0`); the web version switched off
the whole physics world's gravity, which also left angels and the player floating.

## Engine sound

The `AudioStreamPlayer3D` loops `music/sfx/car-acceleration-inside-car.ogg` while the car is
driven and moving, with its pitch rising with speed (0.7× to 2×). This was item (6) on the
Godot 3 car's to-do list; the web version has no engine sound.

## Spawn

The car spawns at the web version's spawn point **(-125, 2, 22)**. `respawn()` puts it back
there, at rest, for the game-over flow.
