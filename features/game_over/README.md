# Game over: WASTED

`features/game_over/game_over.tscn` (script `game_over.gd`), instanced in `MainScene.tscn` as
`GameOver`.

Port of `triggerGameOver()` in the web version's `game.ts` and `src/UI/GameOver.tsx`.

## When

- the car, or the player on foot, falls below **-15 m** (off the map or through a gap), as in
  the web version;
- or `Game.health` reaches **0**. The web version lets an angel's touches take health below
  zero with no effect; here it ends in WASTED.

## What happens

1. First-person mode ends and the player is taken out of the car.
2. The player is put back at the spawn point and collapses there as a ragdoll, so the body
   falls in view rather than in the void.
3. Health is set to 0, `Game.game_over` is emitted, and **WASTED** lands in the middle of the
   screen (red Pricedown with a black outline and a red glow, shrinking in from 2.5× over
   0.4 s) above "Respawning…".
4. The camera starts behind the spawn and slowly dollies toward the ragdoll's body.
5. After **3 s**: the car goes back to its spawn, the player stands up at theirs, health is
   restored to **100** and cash resets to **$0** (as the web version does), the camera takes
   over again, `Game.game_over_reset` is emitted, and the screen fades out over 0.8 s.

Missions keep running through a game over, as in the web version.
