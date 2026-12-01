# Missions

`features/missions/missions.tscn` (script `mission_manager.gd`), instanced in
`MainScene.tscn` as `Missions`.

Port of the web version's `src/Missions/`: the `Mission` base class, the `MissionManager`,
the `MissionMarker`s, the `MissionHUD`, its four live missions and its four mission templates.

## How it plays

Four coloured markers stand beside the player's spawn. Walking or driving into one starts its
mission (one at a time). The panel on the right shows the mission's title, countdown and
objectives. Completing every objective passes the mission: **MISSION PASSED** with the reward,
the jingle, the cash, and the marker is gone for good. Running out of time fails it:
**MISSION FAILED** with the reason, and the marker comes back so it can be retried.

| Marker | At | Mission | Goal | Time | Reward | Web |
|---|---|---|---|---|---|---|
| yellow | (-118, 1, 22) | **Hunt the Angel** | kill one angel, which appears at one of eight points | 2 min | $5 000 | `AngelChaseMission.ts` |
| orange | (-105, 1, 22) | **Purge the Angels** | kill all five angels (counted on the objective) | 10 min | $10 000 | `KillAllAngelsMission.ts` |
| pink | (-118, 1, 30) | **Eliminate Targets** | kill three civilians (counted) | 3 min | $5 000 | `KillNPCsMission.ts` |
| cyan | (-108, 1, 30) | **Scout the City** | reach checkpoint A at (-60, -40), then B at (30, 80), shown as cyan discs, within 8 m | 3 min | $3 000 | `ScoutMission.ts` |

When a mission ends, its angels are removed and its discs cleared.

## Pieces

| File | Web | Does |
|---|---|---|
| `mission.gd` (`Mission`) | `Mission.ts` | objectives (`{label, completed}`), optional `time_limit`, `start` / `tick` / `complete` / `fail`, `completed` and `failed` signals; subclasses override `_on_start`, `_update`, `_on_end` |
| `mission_manager.gd` | `MissionManager.ts` | `register(mission)`, `add_marker(id, position, label, color, radius)`, `start_mission(id)`, rewards, history (`get_history()`), `abort_active()`; emits `mission_completed` / `mission_failed` |
| `mission_marker.gd` (`MissionMarker`) | `MissionMarker.ts` | a pulsing translucent disc (radius 5), a rotating ring, a 20 m light beam and a floating label 22 m up, in the mission's colour; triggers when the player is inside it (measured flat) |
| `mission_hud.gd` | `MissionHUD.ts` | the panel (title in gold, `m:ss` countdown flashing red under 10 s, ○ / ✓ objectives) and the result banner (4 s, then fades) |
| `jingle.gd` (`MissionJingle`) | `yekm_gta_sa.ogg` | the "mission passed" fanfare |
| `types/*.gd` | `*Mission.ts` | the missions |

## Templates

The web version also has four mission classes its game does not use. They are ported in
`types/` and can be registered with `register()` and `add_marker()`:

| File | Mission |
|---|---|
| `chase_mission.gd` | catch a target node (`mode = "chase"`) or stay out of its reach (`"evade"`) |
| `deliver_mission.gd` | reach a pickup marker, then a drop-off marker |
| `destroy_mission.gd` | bring each target's health to 0 with `damage_target(index, amount)` |
| `race_mission.gd` | drive through checkpoints in order to a red finish marker |

## Differences from the web version

- **The jingle:** the web version plays `yekm_gta_sa.ogg`, a cover of the GTA San Andreas
  theme. Music copied from another game cannot ship with this one, so `jingle.gd` synthesises
  an original fanfare (a rising arpeggio ending on a held major chord) at load time.
- **The panel** sits on the right under the clock, cash and health; the web version drew it
  over them.
