# Cars vs Angels

A 3D mobile driving game in Godot 4.7 (Compatibility renderer). The main scene is `MainScene.tscn`.
It is built for gamerl v2 through `gamerl.toml`, `environment/Dockerfile` and `.gamerl/`.

## Commit every turn, with its prompt

When you work with a person in this repository on their own computer, end every turn (every time you finish answering them) with one commit, even when you changed nothing, so each of their prompts is recorded in the history:

1. `git add -A`, then `git commit --allow-empty -F <message file>`. Never `--no-verify`, never amend an earlier commit, and do not push unless they ask.
2. The message: a first line saying what changed in the imperative (`Add the pause menu`), or `No changes: <what the turn was>` when nothing changed; a blank line; then one trailer line, `Gamerl-Turn: ` followed by one line of JSON: `{"prompts": [...], "agent": "<your CLI, e.g. claude-code, codex, opencode>", "model": "<your model id>"}`.
3. `prompts` holds every message the person sent in the turn, in order, each verbatim and complete: the first one and any they sent while you worked. Build the JSON with a JSON encoder (`python3 -c 'import json,sys; print(json.dumps(...))'`), never by hand, so quotes and newlines are escaped. Replace anything secret in a prompt (a key, a token, a password) with `[redacted]`.
4. If a commit fails (a hook, a conflict), say so and fix it in the same turn rather than skipping it.

## This repository is the game agent's

Work here only on the game: never use the gamerl platform's MCP tools from this repository, and never read or bring in the platform's tasks, rubrics, verdicts, notes or model runs. Writing tasks and reviewing them is the platform agent's work, in its own folder and session (the setup guide, "Two agents, kept apart").

This applies only to a person working with you in a git repository. In an automated run (no `.git` folder, or no person giving you requests, as in a model's attempt or a judge on the platform) do not commit and ignore this section.
