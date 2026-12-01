# Assets

Every asset in this game that was not made for it, with where it came from and its license.
The engine's own built-in resources are not listed.

## Third-party assets

| Asset | Files | Source | License |
|---|---|---|---|
| Kenney Future font | `resources/Font/kenvector_future.ttf`, `resources/Font/kenvector_future_thin.ttf` | Kenney, UI Pack: https://kenney.nl/assets/ui-pack | CC0 1.0 |
| Kenney UI sounds | `resources/ui-sfx/*.ogg` | Kenney, UI Audio: https://kenney.nl/assets/ui-audio | CC0 1.0 |
| Sky HDRIs | `resources/textures/autumn_field_puresky_1k.hdr`, `kloppenheim_07_puresky_1k.hdr`, `mud_road_puresky_1k.hdr` | Poly Haven: https://polyhaven.com/hdris | CC0 1.0 |
| Road colour map | `models/roads/Textures/colormap.png` | Kenney, City Kit (Roads): https://kenney.nl/assets/city-kit-roads | CC0 1.0 |
| Player character | `features/player/cj.glb` | Made with MakeHuman (http://www.makehuman.org): body, afro01, eyebrow001, eyelashes01, brown eye, male_casualsuit01 and shoes03 are MakeHuman system assets | CC0 1.0 (MakeHuman assets) |
| Civilian skin | `features/npcs/light_skin.png` | MakeHuman system skin (middleage lightskinned female) | CC0 1.0 (MakeHuman assets) |
| Player animations | inside `features/player/cj.glb` (`walking`, `idle_breathe`, `flying_kick`, `kip_up`) | Mixamo (https://www.mixamo.com) | Mixamo terms of use — **to confirm** they allow the game to be licensed for AI training |
| Blasters | `features/fps/gun1.glb` (`blaster`), `features/fps/gun2.glb` (`blaster-repeater`) | Names match Kenney's Blaster Kit: https://kenney.nl/assets/blaster-kit — **to confirm** | CC0 1.0 (Kenney) |
| Pricedown font | `resources/Font/PricedownBl-Regular 900.ttf` | Typodermic Fonts (Ray Larabie): https://typodermicfonts.com/pricedown/ | Typodermic free font license — **to confirm** it allows embedding in a sold game |
| "Human Base Mesh Male" | the player model in `models/player/player_2.tscn` — **to confirm** | WillHenniker94 on Sketchfab: https://skfb.ly/osL8Z | CC-BY 4.0 (credit: "Human Base Mesh Male" by WillHenniker94) |
| AdMob plugin icon | `resources/admob-lib/icon.png` | Godot AdMob plugin — **to confirm** | **to confirm** |

## Needs checking

The sources of these files are not recorded yet. Each must be the author's own work, AI-generated,
or free under a license that allows commercial use (no paid, non-commercial or share-alike assets).

| Files | What is known |
|---|---|
| `features/level/*.glb` (the city used by the game) and `scenes/citymap.tscn` (the old, unused map): lower Manhattan buildings, roads and water | The README credits Mapbox. Map data from OpenStreetMap is ODbL (share-alike) and Mapbox data has its own terms — **source and license to confirm**. |
| `features/vehicle/dodge_charger.tscn`, `resources/car-textures/*.webp`, `models/Dodge_Charger_002.png` | Car model and textures — source unknown. |
| `music/songs/Seabase X - No Waves.ogg`, `music/songs/beaach sex chike san.ogg` | The README mentions "our downloaded music pack" — source unknown. |
| `music/sfx/car-acceleration-inside-car.ogg` | Source unknown. |
| `features/player/footsteps.ogg` (the web repo's `walking.ogg`) | Source unknown. |
| `features/angels/angel.glb` (the web repo's `BiblicallyAcurateAngel.glb`, re-exported without meshopt compression) | Source unknown — **to confirm**. |
| `features/birds/bird.glb`, `features/birds/dragon.glb` | Exported with three.js' GLTFExporter (r181), with procedurally named bones — possibly made in code by the author; **source to confirm**. |
| `features/fps/crosshair.png`, `crosshair-repeater.png`, `hit.png`, `burst.png` | Possibly Kenney's Crosshair Pack (CC0) — **source to confirm**. |
| `features/fps/blaster.ogg`, `blaster_repeater.ogg`, `weapon_change.ogg` | Source unknown. |
| `features/title/car_art.png` (the web repo's `car_art_transparent.png`) | Source unknown. |
| `features/rain/rain_loop.ogg` (the web repo's `rain_loop.ogg`, re-encoded from Opus to Vorbis) | Source unknown. |
| `models/mc3.jpg`, `resources/textures/SimpleSky.png`, `resources/textures/road-tiled.png`, `icon.png`, `icon_bak2.png` | Source unknown. |

## Not brought over from the web version

These files in [Cars-vs-Angels-web](https://github.com/Sam2much96/Cars-vs-Angels-web)'s
`public/` folder are deliberately not in this project:

| Web file | Why | Used instead |
|---|---|---|
| `yekm_gta_sa.ogg` | Tagged "San Andreas Theme": a cover of the GTA San Andreas theme. Music copied from another game may not ship with this one. | `features/missions/jingle.gd` synthesises an original fanfare. |
| `Female_Nude_Rigged.glb` | An unclothed female body, used as the civilians a mission asks the player to kill. | The clothed player character with varied outfits and skins. |
| `gem.glb` (`SM_Icon_Gem_01`), `rock_boulder.glb` (`SM_Rock_Boulder_01`) | Their names follow Synty's POLYGON packs, which are paid assets; when unsure, leave it out. | A gem mesh built in code; the web game places no rocks. |
| `Dodge_Charger.glb`, `Material*.webp` | The same car the Godot project already has (with the same textures). | `features/vehicle/dodge_charger.tscn`. |
| `Angel.glb` | A placeholder cube used only by an unused backup script (`EnemyBak.ts`). | `features/angels/angel.glb`. |
| `afro_diffuse.webp`, `bob02_diffuse.png`, `brown_eye.png`, `green_eye.png`, `eyebrow001.png`, `eyelashes01.png`, `male_casualsuit01_diffuse.png`, `middleage_darkskinned_female_diffuse.webp`, `shoes03_diffuse.png` | Loose copies of textures already inside the player model, or unused. | — |
| `vite.svg`, `favicon.png`, `google_play_thumbnail_512x384px.jpg` | Web page and store-listing images, not game assets. | — |

