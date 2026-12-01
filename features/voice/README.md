# Voice lines

`features/voice/voice_actor.gd` (class `VoiceActor`) and `voice_lines.gd`, on the
`VoiceLines` node of `MainScene.tscn`.

Port of the web version's `src/Dialogue/VoiceActor.ts` and the intro line in `game.ts`.

## Voices

The web version speaks with the browser's `SpeechSynthesis`. Godot's
`DisplayServer.tts_speak()` uses the same browser engine in the web export, and the system
voices on desktop and mobile. Text-to-speech is turned on in the project settings
(`audio/general/text_to_speech`).

| Voice | Pitch | Rate | Web |
|---|---|---|---|
| `VoiceActor.PLAYER` | 0.85 | 0.9 | `PlayerVoice` |
| `VoiceActor.ANGEL` | 1.5 | 0.75 | `AngelVoice` (defined but not used in the web game either) |

`speak(text)` cuts off anything still being said, as `VoiceActor.speak` cancels the queue;
`stop()` stops speaking. The first English voice is used, or any voice if none is English.

## Lines

| When | Who | Line |
|---|---|---|
| half a second after the first click, touch or key press | player | "Alright! Let's go kill a God!" |

Browsers only allow speech after the player has interacted with the page, which is why the
intro waits for the first input, as the web version's first `pointerdown` listener does.

## Not ported

The web version's `src/Dialogue/Dialogue.ts` is an empty placeholder for a dialogue box, and
`story.ink` a sample Ink story ("Hello, traveller.") that nothing loads; there is nothing to
port from them yet.
