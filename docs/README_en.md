# The Home Mod

Mod Launcher for Standard Procedures. Made by Nie2Rix.

## Installation

1. Steam > Standard Procedures > Manage > Browse local files.
2. Unpack the archive there, next to `Standard_Procedures.exe`.
3. Start the game. A CMD window opens, and the main menu shows `The Home Mod` next to the version.

**If `override.cfg` already exists**, another mod made it. Do not replace it, add this to the end:

```
[autoload_prepend]

TheHomeMod="*res://the_home_mod/loader.gd"
```

## Installing mods

Put the mod's folder or its zip (no need to unpack) into the `mods` folder. The loader creates the folder on the first start.

Mods are programs with access to your computer. Install only those you trust.

## Settings

`the_home_mod/config.cfg`: language, CMD window, automatic "modded" lobby tag, list of disabled mods. Settings of the mods themselves are in `the_home_mod/settings`.

## Uninstalling

Remove the loader's lines from `override.cfg` (or delete the file if no other mod uses it) and delete `the_home_mod`.

## If something breaks

Open `the_home_mod/log.txt`: errors are marked `ERROR`. Send this file to the mod's author.

## Making a mod

Copy `the_home_mod/example/ExampleMod` to `mods/YourMod`. A mod is a folder with two files.

`mod.json`:

| Field | Meaning |
| --- | --- |
| `name`, `version`, `author`, `description` | Information about the mod |
| `main` | The script to start, `main.gd` by default |
| `dependencies` | Folder names of mods that must load first |
| `client_only` | `true` if the mod does not change gameplay. Otherwise the lobby gets the game's "modded" tag |

`main.gd` extends `Node`. The loader calls `_mod_init(loader)` before the game's own scripts are loaded. `_ready`, `_process` and the rest work as usual.

| Call | What it does |
| --- | --- |
| `loader.info(mod_id, text)` | Writes to the console and the log |
| `loader.error(mod_id, text)` | Writes a red line |
| `loader.on_ready(game_script, callback)` | Calls `callback(node)` each time an object with this game script appears |
| `loader.patch_script(game_script, mod_script)` | Replaces a game script with yours, which must start with `extends "<game_script>"` |
| `loader.get_settings(mod_id, defaults)` | Returns the mod's settings and creates a file players can edit |

```gdscript
extends Node

func _mod_init(loader: Node) -> void:
	var settings = loader.get_settings("YourMod", {"greeting": "Hello!"})
	loader.on_ready("res://main/main.gd", func(_main):
		loader.info("YourMod", settings.greeting))
```

To publish, zip the mod so that the paths inside start with `mods/YourMod/`.
