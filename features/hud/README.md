# HUD: clock, cash and health

`features/hud/hud.tscn` (script `hud.gd`), instanced in `MainScene.tscn` as `GameHUD`.
Moved here from `scenes/GameHUD.tscn` and `scripts/GameHUDv2.gd`.

Port of the stat block in the web version's `src/UI/UI.tsx` and its CSS
(`src/UI/styles/styles.css`, `#clock`, `#cash`, `#health`):

| Line | Shows | Colour |
|---|---|---|
| Clock | the device's local time, `HH:MM:SS`, updated every second | gold `#E9C225` |
| Cash | `Game.cash`, as `$1,234,567` | white |
| Health | `Game.health` | red `#C70303` |

All three are 38 px Pricedown (the `themes/gta_style_theme.theme` font) with a thick black
outline, right-aligned in the top-right corner, as in the web CSS's text-shadow stroke.

The labels are bound to `Game.cash_changed` and `Game.health_changed`
(see [features/core](../core/README.md)), so any system that changes the score updates them.

The web version draws a heart before the health number; Pricedown has no heart glyph, so the
number is shown alone, in red, as GTA does.

The Godot 3 port's `DialogPopup` title card ("cars vs Angels") is gone; the title screen
feature replaces it.
