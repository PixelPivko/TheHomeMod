# The Home Mod

Mod-Launcher für Standard Procedures. Von Nie2Rix.

## Installation

1. Steam > Standard Procedures > Verwalten > Lokale Dateien durchsuchen.
2. Entpacke das Archiv in diesen Ordner, neben `Standard_Procedures.exe`.
3. Starte das Spiel. Ein CMD-Fenster öffnet sich, und im Hauptmenü steht neben der Version `The Home Mod`.

**Wenn es dort schon eine `override.cfg` gibt**, stammt sie von einer anderen Mod. Ersetze sie nicht, sondern füge am Ende Folgendes hinzu:

```
[autoload_prepend]

TheHomeMod="*res://the_home_mod/loader.gd"
```

## Mods installieren

Lege den Ordner der Mod oder ihr Zip-Archiv (ohne es zu entpacken) in den Ordner `mods`. Der Launcher erstellt ihn beim ersten Start.

Mods sind Programme mit Zugriff auf deinen Computer. Installiere nur solche, denen du vertraust.

## Einstellungen

`the_home_mod/config.cfg`: Sprache, CMD-Fenster, automatische Lobby-Markierung "modded", Liste deaktivierter Mods. Die Einstellungen der Mods selbst liegen in `the_home_mod/settings`.

## Deinstallation

Entferne die Zeilen des Launchers aus `override.cfg` (oder lösche die Datei, wenn keine andere Mod sie nutzt) und lösche den Ordner `the_home_mod`.

## Wenn etwas nicht funktioniert

Öffne `the_home_mod/log.txt`: Fehler sind mit `ERROR` markiert. Schicke diese Datei dem Autor der Mod.

## Eine Mod erstellen

Kopiere `the_home_mod/example/ExampleMod` nach `mods/DeineMod`. Eine Mod ist ein Ordner mit zwei Dateien.

`mod.json`:

| Feld | Bedeutung |
| --- | --- |
| `name`, `version`, `author`, `description` | Angaben zur Mod |
| `main` | Das Startskript, standardmäßig `main.gd` |
| `dependencies` | Ordnernamen der Mods, die vorher geladen werden müssen |
| `client_only` | `true`, wenn die Mod das Gameplay nicht ändert. Sonst bekommt die Lobby die Markierung "modded" |

`main.gd` erbt von `Node`. Der Launcher ruft `_mod_init(loader)` auf, bevor die Skripte des Spiels geladen werden. `_ready`, `_process` und der Rest funktionieren wie gewohnt.

| Aufruf | Was er macht |
| --- | --- |
| `loader.info(mod_id, text)` | Schreibt in die Konsole und ins Log |
| `loader.error(mod_id, text)` | Schreibt eine rote Zeile |
| `loader.on_ready(game_script, callback)` | Ruft `callback(node)` auf, sobald ein Objekt mit diesem Spielskript erscheint |
| `loader.patch_script(game_script, mod_script)` | Ersetzt ein Spielskript durch deines, das mit `extends "<game_script>"` beginnen muss |
| `loader.get_settings(mod_id, defaults)` | Gibt die Einstellungen der Mod zurück und erstellt eine Datei, die Spieler bearbeiten können |

```gdscript
extends Node

func _mod_init(loader: Node) -> void:
	var settings = loader.get_settings("YourMod", {"greeting": "Hallo!"})
	loader.on_ready("res://main/main.gd", func(_main):
		loader.info("YourMod", settings.greeting))
```

Zum Veröffentlichen packe die Mod so in ein Zip, dass die Pfade darin mit `mods/DeineMod/` beginnen.
