# Title screen

`features/title/title_screen.tscn` (script `title_screen.gd`), the last child of
`MainScene.tscn`, and `main.gd`, the script on the main scene's `Main` root.

Port of the web version's `src/UI/TitleScreen.tsx` and `src/UI/styles/titlescreen.css`. It
replaces the Godot 3 port's small "cars vs Angels" title card in the HUD.

## What it shows

On a white screen:

- **CARS / VS / ANGELS** in white Pricedown with a heavy black outline and a soft drop
  shadow, gently breathing (3 s cycle);
- a loading label (grey, upper case), a 260 × 6 px progress bar and the percentage;
- the car art (`car_art.png`) sliding up from the bottom and fading in over a second, then
  throbbing slightly (3 s cycle).

When the world is ready the bar reaches 100 %, holds for 0.3 s, and the screen fades out
over 0.8 s, as in the web version.

## Loading steps

The web version reports real download progress (`load-progress` events from each GLB) and
fades on `human-loaded`. Godot loads the whole scene before its first frame, so `main.gd`
reports the set-up steps — city, vehicle, character, civilians, missions — over the first
frames through `Game.load_progress`, then emits `Game.world_ready` two frames later, once a
frame has been drawn, so the title stays up while the first shaders compile. (It waits for
frames rather than `RenderingServer.frame_post_draw`, which never fires in a headless run.)

The web export's own loading screen (Godot's progress bar while the `.pck` downloads) comes
before this one.
