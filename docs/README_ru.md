# The Home Mod

Загрузчик модов для Standard Procedures. Сделал Nie2Rix.

## Установка

1. Steam > Standard Procedures > Управление > Просмотреть локальные файлы.
2. Распакуйте архив в открывшуюся папку, рядом с `Standard_Procedures.exe`.
3. Запустите игру. Откроется окно CMD, а в главном меню рядом с версией появится `The Home Mod`.

**Если файл `override.cfg` там уже есть**, его создал другой мод. Не заменяйте его, а допишите в конец:

```
[autoload_prepend]

TheHomeMod="*res://the_home_mod/loader.gd"
```

## Установка модов

Положите папку мода или его zip-архив (не распаковывая) в папку `mods`. Загрузчик создаст её при первом запуске.

Моды - это программы, у них есть доступ к вашему компьютеру. Ставьте только те, которым доверяете.

## Настройки

Файл `the_home_mod/config.cfg`: язык, окно CMD, автоматическая метка «modded» для лобби, список выключенных модов. Настройки самих модов лежат в `the_home_mod/settings`.

## Удаление

Удалите из `override.cfg` строки загрузчика (или весь файл, если других модов нет) и папку `the_home_mod`.

## Если что-то сломалось

Откройте `the_home_mod/log.txt`: ошибки отмечены словом `ERROR`. Отправьте этот файл автору мода.

## Как сделать мод

Скопируйте `the_home_mod/example/ExampleMod` в `mods/ВашМод` (название папки латиницей). Мод - это папка с двумя файлами.

`mod.json`:

| Поле | Что значит |
| --- | --- |
| `name`, `version`, `author`, `description` | Сведения о моде |
| `main` | Какой скрипт запускать, по умолчанию `main.gd` |
| `dependencies` | Папки модов, которые должны загрузиться раньше |
| `client_only` | `true`, если мод не меняет игровой процесс. Иначе лобби получит метку игры «modded» |

`main.gd` наследует `Node`. Загрузчик вызывает `_mod_init(loader)` до загрузки скриптов самой игры. `_ready`, `_process` и остальное работает как обычно.

| Вызов | Что делает |
| --- | --- |
| `loader.info(mod_id, text)` | Пишет строку в консоль и лог |
| `loader.error(mod_id, text)` | Пишет красную строку |
| `loader.on_ready(game_script, callback)` | Вызывает `callback(node)`, когда появляется объект с этим скриптом игры |
| `loader.patch_script(game_script, mod_script)` | Заменяет скрипт игры вашим, он должен начинаться с `extends "<game_script>"` |
| `loader.get_settings(mod_id, defaults)` | Возвращает настройки мода и создаёт файл, который игрок может править |

```gdscript
extends Node

func _mod_init(loader: Node) -> void:
	var settings = loader.get_settings("YourMod", {"greeting": "Привет!"})
	loader.on_ready("res://main/main.gd", func(_main):
		loader.info("YourMod", settings.greeting))
```

Для публикации упакуйте мод в zip так, чтобы пути внутри начинались с `mods/ВашМод/`.
