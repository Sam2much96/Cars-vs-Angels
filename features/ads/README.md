# Ads and audio focus

`features/ads/ads.gd`, on the `Ads` node of `MainScene.tscn`. It replaces the Godot 3
port's `scripts/GameMonetize.gd`, which sat on the car.

Port of the ad hooks in the web version's `game.ts` and `index.html`, and of its
`visibilitychange` music pause.

## What it does

- **In the background:** all sound is muted while the game window loses focus or the app is
  paused (switching tabs or apps), and restored when it comes back. The web version pauses
  its music on `visibilitychange`.
- **Ads (web export only):**
  - shows the GameMonetize banner if the page defines `ShowBanner()` (as the Godot 3 port
    expected);
  - mutes all sound when the page dispatches `gm-ad-pause` and restores it on `gm-ad-resume`,
    the events the web version's `index.html` fires from the SDK's `SDK_GAME_PAUSE` and
    `SDK_GAME_START`.

## Adding the ad SDK

The ad SDK is **not** part of the web export, so the game served on gamerl and in the editor
loads no third-party scripts. To ship ads, add the web version's snippet to the `Web` export
preset's **HTML → Head Include** (`html/head_include`): the `SDK_OPTIONS` with your
`gameId`, whose `onEvent` dispatches `gm-ad-pause` on `SDK_GAME_PAUSE` and `gm-ad-resume`
on `SDK_GAME_START`, a `ShowBanner()` function that calls `sdk.showBanner()`, and the script
tag loading `https://api.gamemonetize.com/sdk.js`. This node does the rest.

The Android AdMob plugin is a separate matter: the Godot 3 plugin in `plugins/` needs a
Godot 4 version (see the project README).
