# The Home Mod

![The Home Mod](docs/images/cover.png)

A homemade mod launcher for the game Standard Procedures. Put a mod folder or a zip into `mods` and start the game: the game's own files are not changed. Made by Nie2Rix.

Guides: [English](docs/README_en.md) | [Русский](docs/README_ru.md) | [Deutsch](docs/README_de.md) | [Español](docs/README_es.md)

Download: [Nexus Mods](https://www.nexusmods.com/standardprocedures/mods/11)

## What is inside

Everything is plain text, there is no compiled code.

| File | What it does |
| --- | --- |
| `release/override.cfg` | Tells the Godot engine to start the loader before the game |
| `release/the_home_mod/loader.gd` | The loader: finds mods, starts them, writes the log |
| `release/the_home_mod/game_logger.gd` | Passes the game's messages to the log |
| `release/the_home_mod/console.cmd` | The CMD window. It only prints the loader's log until the game closes |
| `release/the_home_mod/config.cfg` | Settings: language, console, disabled mods |
| `release/the_home_mod/lang/` | Translations of the loader |
| `release/the_home_mod/example/` | A sample mod |

The loader does not use the internet. It opens one process, `cmd.exe`, to show `console.cmd`. Set `show_console=false` in `config.cfg` to turn it off.

## Building

You need Python 3.9 or newer. This command checks the translations and puts the four archives into `dist`:

```
python build.py
```

## Adding a language

Copy `release/the_home_mod/lang/de.json`, translate the text on the right, and set `language` in `config.cfg` to the new file's name.

This is an unofficial mod. It is not connected with the developers of Standard Procedures.
