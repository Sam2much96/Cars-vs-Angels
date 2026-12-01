# Performance settings by device

`features/performance/performance.gd`, on the `Performance` node of `MainScene.tscn`.

Port of the web version's mobile optimisations (its README's "Mobile Optimisations" table,
`game.ts` and `src/core/scene.ts`). `Game.is_mobile` (Android or iOS, native or in a mobile
browser) picks the settings at start:

| | Desktop | Mobile | Web |
|---|---|---|---|
| Physics rate | 60 Hz | 30 Hz | `physicsStep` 1/60, 1/30 |
| Frame-rate cap | 60 fps | 30 fps | `frameInterval` |
| Sun shadows | on | off | `shadowMap.enabled = !isMobile` |
| Antialiasing | MSAA 2× | off | `antialias: !isMobile` |
| Rain drops | 5 000 | 1 500 | see [rain](../rain/README.md) |
| Minimap | 256 px, every 2nd frame | 128 px, every 6th frame | see [minimap](../minimap/README.md) |

`apply(mobile)` switches between the two sets at any time; `desktop_fps` and `mobile_fps`
are exported.
