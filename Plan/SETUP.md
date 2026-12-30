# The Castle School: setup

2.5D story game made in Godot, for Android and PC. Use the same versions on every computer.
Versions below come from the owner's computer (Arch Linux), checked on 2026-12-26.

## Applications

| Tool | Version | Needed by | Owner's computer |
|---|---|---|---|
| Godot (standard, not .NET) | 4.8 stable | Everyone | Installed |
| Blender | 5.3.1 | 3D artists, animators | Installed |
| Git | 2.98 | Everyone | Installed |
| Git LFS | latest | Everyone (large art and sound files) | **Missing** |
| Claude Code | 2.1.358 or newer | Everyone using AI help | Installed |
| Node.js | 26 | Claude's Godot connection | Installed |
| uv | latest | Claude's Blender connection | Installed |
| FFmpeg | 9.1 | Sound and video conversion | Installed |
| Krita or GIMP | latest | Texture and concept artists | **Missing** |
| Audacity | latest | Sound | **Missing** |

Official downloads: [Godot](https://godotengine.org/download),
[Blender](https://www.blender.org/download/), [Git](https://git-scm.com),
[Git LFS](https://git-lfs.com), [Node.js](https://nodejs.org),
[uv](https://docs.astral.sh/uv/).

Missing tools on Arch Linux:

```bash
sudo pacman -S git-lfs krita audacity
git lfs install
```

## Opening the backup copy

Run `git lfs install` **before** `git clone`. Without it the copy has only small placeholder files, with no
sounds and no pictures. If that happened: `git lfs install`, `git lfs pull`, then `git checkout .` and
delete the `.godot` folder. Only then open the copy in Godot.

## Android and PC builds

| Part | Owner's computer |
|---|---|
| Godot 4.8 Android export templates | Installed |
| Android SDK: platform 36, build-tools 36.1.0, platform-tools | Installed in `~/Android/Sdk` |
| Java JDK 17 | **Missing** |

```bash
sudo pacman -S jdk17-openjdk
```

Then in Godot, open Editor Settings > Export > Android and set the Java SDK path
and the Android SDK path.

**The Windows and Linux export templates are missing on the owner's computer.** PC builds need
them. Add them in Godot: Editor > Manage Export Templates.

## Claude Code: Godot and Blender connections

Set `GODOT_PATH` to where Godot is on your computer (`which godot` on Linux).

```bash
claude mcp add godot --scope user -e GODOT_PATH=/usr/bin/godot -- npx -y @coding-solo/godot-mcp
claude mcp add blender --scope user -- uvx mcp-for-blender
```

Blender also needs the MCP for Blender addon (`blender_mcp.py`). Install it from
Edit > Preferences > Add-ons > Install from Disk, enable it, and start it. Blender
must be open while Claude uses it.

## Claude Code: OpenGame GUI (compulsory)

A free library of game screens: menus, HUD, dialogue, pause, settings and more. It needs no account
or key. It is a live connection (MCP server), not a skill, so it needs internet.

```bash
claude mcp add --transport http --scope user opengame-gui https://gui.opengame.io/mcp
```

Website for people: [opengame.io/gui](https://opengame.io/gui). Good first sets to look at:
"Dread Vessel" (inspired by Little Nightmares) and "Saltwind Passage" (inspired by Inside).

It shows how screens can look. It does not build the game: Godot and the game skills below do that.

## Claude Code: game skills

Run inside the project folder:

```bash
npx skills add gamedev-skills/awesome-gamedev-agent-skills -a claude-code -y
```

This installs every skill in the pack. Class Hunter needs these:

| Work | Skills |
|---|---|
| Start here, picks the right skill | `router` |
| Godot base | `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-resources` |
| 2.5D world and look | `godot-3d-essentials`, `godot-shaders`, `game-visuals`, `level-design` |
| Player and camera | `godot-physics`, `physics-tuning`, `platformer`, `camera-systems`, `input-systems`, `game-feel` |
| Characters and enemies | `godot-animation`, `game-ai` |
| Story, puzzles, saving | `dialogue-systems`, `puzzle`, `save-systems` |
| Menus | `game-ui-ux`, `godot-ui-control` |
| Art and sound | `create-game-assets`, `audio-design`, `godot-audio` |
| Test and release | `godot-gdscript-headless-testing`, `performance-optimization`, `godot-export` |
| Documents | `game-docs` |

## Claude Code: game plugins

Run inside the project folder:

```bash
claude plugin marketplace add HermeticOrmus/claude-code-game-development
for p in godot-development game-architecture input-systems physics-simulation \
         ui-game-design performance-optimization playtesting; do
  claude plugin install "$p@claude-code-game-development" --scope project
done
```

## Check your setup

- [ ] `godot --version` starts with `4.8.stable`
- [ ] `blender --version` shows `5.3.1`
- [ ] `git lfs version` shows a version
- [ ] `claude mcp list` shows `godot`, `blender` and `opengame-gui` connected
- [ ] In Claude Code, `/router` appears in the skill list
- [ ] `java -version` shows 17
- [ ] Godot has Android, Windows and Linux export templates
