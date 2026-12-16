# The Home Mod

Lanzador de mods para Standard Procedures. Creado por Nie2Rix.

## Instalación

1. Steam > Standard Procedures > Administrar > Ver archivos locales.
2. Descomprime el archivo en esa carpeta, junto a `Standard_Procedures.exe`.
3. Inicia el juego. Se abrirá una ventana de CMD y en el menú principal aparecerá `The Home Mod` junto a la versión.

**Si ya existe un archivo `override.cfg`**, lo creó otro mod. No lo reemplaces, añade esto al final:

```
[autoload_prepend]

TheHomeMod="*res://the_home_mod/loader.gd"
```

## Instalar mods

Pon la carpeta del mod o su zip (sin descomprimir) en la carpeta `mods`. El lanzador la crea al iniciarse por primera vez.

Los mods son programas con acceso a tu ordenador. Instala solo aquellos en los que confíes.

## Ajustes

`the_home_mod/config.cfg`: idioma, ventana de CMD, etiqueta de sala "modded" automática y lista de mods desactivados. Los ajustes de los propios mods están en `the_home_mod/settings`.

## Desinstalar

Quita las líneas del lanzador de `override.cfg` (o borra el archivo si ningún otro mod lo usa) y borra la carpeta `the_home_mod`.

## Si algo falla

Abre `the_home_mod/log.txt`: los errores están marcados con `ERROR`. Envía este archivo al autor del mod.

## Crear un mod

Copia `the_home_mod/example/ExampleMod` en `mods/TuMod`. Un mod es una carpeta con dos archivos.

`mod.json`:

| Campo | Significado |
| --- | --- |
| `name`, `version`, `author`, `description` | Información sobre el mod |
| `main` | El script que se inicia, por defecto `main.gd` |
| `dependencies` | Carpetas de los mods que deben cargarse antes |
| `client_only` | `true` si el mod no cambia la jugabilidad. Si no, la sala recibe la etiqueta "modded" del juego |

`main.gd` hereda de `Node`. El lanzador llama a `_mod_init(loader)` antes de que se carguen los scripts del juego. `_ready`, `_process` y lo demás funcionan como siempre.

| Llamada | Qué hace |
| --- | --- |
| `loader.info(mod_id, text)` | Escribe en la consola y en el registro |
| `loader.error(mod_id, text)` | Escribe una línea roja |
| `loader.on_ready(game_script, callback)` | Llama a `callback(node)` cada vez que aparece un objeto con ese script del juego |
| `loader.patch_script(game_script, mod_script)` | Reemplaza un script del juego por el tuyo, que debe empezar con `extends "<game_script>"` |
| `loader.get_settings(mod_id, defaults)` | Devuelve los ajustes del mod y crea un archivo que los jugadores pueden editar |

```gdscript
extends Node

func _mod_init(loader: Node) -> void:
	var settings = loader.get_settings("YourMod", {"greeting": "¡Hola!"})
	loader.on_ready("res://main/main.gd", func(_main):
		loader.info("YourMod", settings.greeting))
```

Para publicarlo, comprime el mod en un zip cuyas rutas empiecen por `mods/TuMod/`.
