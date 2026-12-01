# Player on foot

`features/player/player.tscn` (script `player.gd`), instanced in `MainScene.tscn` as `Player`.

Port of the web version's `src/Characters/Human.ts`. The player starts on foot at the web
spawn point **(-112, 0, 22)**, next to the car.

## Model

`cj.glb` is the web version's `CJ_5.glb`: a MakeHuman character (body, afro, eyebrows,
eyelashes, brown eyes, casual suit, shoes) with Mixamo animations. It is imported at
**1.3×** scale like the web version, baked into the import (`nodes/root_scale = 1.3` in
`cj.glb.import`) instead of scaling the node, so the ragdoll's physics bodies are unscaled.

Animations used: `walking`, `idle_breathe` and `flying_kick`. The Mixamo clips move the hips
(the idle sits 1.1 m off to the side and the kick travels 2 m), so on load `player.gd` pins
the pelvis' horizontal position to the walk cycle's and every clip plays in place. The walk
and idle loop.

## Controls

| Action | Key | Web |
|---|---|---|
| Walk | W A S D / arrows / left joystick | `STATE_WALKING`, relative to the camera |
| Get in / out of the car | E (or the Enter button) | `ENTER_VEHICLE` / `EXIT_VEHICLE` |
| Flying kick | X | `ATTACK` (`flying_kick`) |

- **Walking** moves the body relative to the camera and turns the model to face its direction,
  as `STATE_WALKING` does. Speed is `move_speed` = 8 m/s: the web version sets the cannon
  body's velocity to 80, which crosses the map in seconds.
- **The car:** E gets in when within `enter_distance` (8 m) of the car's centre. The web
  version required touching the car first (`linkVehicle`); a distance check does the same
  job. While driving the player is hidden, its collision is off and it rides along with the
  car. Getting out puts it at `exit_offset` (3.5 m to the car's left), facing the car's way.
- **The kick** plays `flying_kick`; `kick_hit_time` (0.45 s) into it, every node in the
  `hittable` group within `kick_range` (3 m) in front of the player gets
  `take_hit(kick_damage, direction)`. This replaces `Human.ts`' hand and foot hitbox spheres.
- **Footsteps:** `footsteps.ogg` (the web repo's unused `walking.ogg`) loops while walking.

## Death and ragdoll

`die(impulse)` stops the animation, turns off the capsule and starts a ragdoll built at load
time with Godot's `PhysicalBoneSimulator3D`, on the same eleven bones as `Human.ts`'
`RAGDOLL_BONE_MAP`: pelvis, upper spine, head, both upper and lower arms, both thighs and
calves. Each body is a capsule along its bone, reaching to the next joint.

- The bodies are on physics layer 3 and collide only with layer 1 (the world and the car),
  not with each other, since the capsules overlap at the joints.
- They use pin joints with damping. Cone joints built at runtime were unstable and threw the
  body metres into the air.

`respawn()` stops the ragdoll, resets the pose and stands the player at its spawn point.
`body_position()` returns the ragdoll's pelvis while dead (for the death camera).

The web version's debug keys (T to die, Y to die with an impulse) are not ported; they were
marked "remove before shipping".

## Other systems

- `Game.player` points to the player; it is in the `player` group.
- `joystick_axis` is the left on-screen joystick's input, written by the touch controls.
- `interact()` and `attack()` are what the on-screen buttons call.
- `push(velocity)` knocks the player back; the push fades over about half a second.
- `fps_controlled` hands movement to first-person mode.
