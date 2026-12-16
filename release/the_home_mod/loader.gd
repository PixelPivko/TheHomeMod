extends Node
## The Home Mod - mod loader for Standard Procedures. Made by Nie2Rix.
##
## Started from override.cfg before any of the game's own scripts.

const LOADER_NAME := "The Home Mod"
const LOADER_VERSION := "0.1.0"
const AUTHOR := "Nie2Rix"
const HOME := "res://the_home_mod/"
const HOST_MENU := "res://main/host_menu.gd"
const MAIN := "res://main/main.gd"

## Console colors (ANSI codes) by message source
const COLORS := {"LOADER": "92", "WARN": "93", "ERROR": "91", "GAME": "90"}

## Loaded mods in load order: id -> contents of mod.json
var mods: Dictionary = {}

var _config := ConfigFile.new()
var _phrases: Dictionary = {}
var _log_file: FileAccess
var _console_file: FileAccess
var _ready_callbacks: Dictionary = {}
var _log_mutex := Mutex.new()
var _logger: Logger
var _patches: Array[Script] = []
var _game_dir := OS.get_executable_path().get_base_dir()


func _init() -> void:
	_config.load(HOME + "config.cfg")
	_load_language()
	_open_log()
	_print_banner()
	if _config.get_value("loader", "show_console", true):
		_open_console()
	_logger = load(HOME + "game_logger.gd").new()
	_logger.sink = write_log
	OS.add_logger(_logger)
	on_ready(MAIN, _on_main_ready)
	on_ready(HOST_MENU, _on_host_menu_ready)
	_load_mods()


func _enter_tree() -> void:
	get_tree().node_added.connect(_on_node_added)


func _exit_tree() -> void:
	OS.remove_logger(_logger)


# --- For mods ---------------------------------------------------------------

## Writes a line to the console and to the_home_mod/log.txt.
func info(mod_id: String, message: String) -> void:
	write_log(mod_id, message)


## Writes a red line, for errors in a mod.
func error(mod_id: String, message: String) -> void:
	write_log("ERROR", "%s: %s" % [mod_id, message])


## Calls callback(node) each time an object with this game script appears and is ready.
func on_ready(game_script: String, callback: Callable) -> void:
	_ready_callbacks.get_or_add(game_script, []).append(callback)


## Returns the mod's settings. They are kept in the_home_mod/settings/<mod_id>.cfg,
## which is created with the default values so that players can edit it.
func get_settings(mod_id: String, defaults: Dictionary) -> Dictionary:
	var folder := _game_dir.path_join("the_home_mod/settings")
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder.path_join(mod_id + ".cfg")
	var file := ConfigFile.new()
	if FileAccess.file_exists(path) and file.load(path) != OK:
		error(mod_id, "cannot read %s, default settings are used" % path)
		return defaults.duplicate()
	var settings := {}
	for key in defaults:
		settings[key] = file.get_value("settings", key, defaults[key])
		file.set_value("settings", key, settings[key])
	file.save(path)
	return settings


## Replaces a game script with a mod script that starts with: extends "<game_script>".
## Call it from _mod_init, before the game has loaded the original.
func patch_script(game_script: String, mod_script: String) -> bool:
	var script := load(mod_script) as Script
	if script == null or not script.can_instantiate():
		write_log("ERROR", _t("Cannot load patch %s") % mod_script)
		return false
	var base := script.get_base_script()
	if base == null or base.resource_path != game_script:
		write_log("ERROR", _t("%s must extend \"%s\"") % [mod_script, game_script])
		return false
	script.take_over_path(game_script)
	_patches.append(script)
	write_log("LOADER", _t("Patched %s") % game_script)
	return true


# --- Language ---------------------------------------------------------------

## Loads the_home_mod/lang/<language>.json: English phrase -> translated phrase.
func _load_language() -> void:
	var language := str(_config.get_value("loader", "language", "en"))
	var path := HOME + "lang/%s.json" % language
	if language == "en" or not FileAccess.file_exists(path):
		return
	var phrases = JSON.parse_string(FileAccess.get_file_as_string(path))
	if phrases is Dictionary:
		_phrases = phrases


func _t(phrase: String) -> String:
	return _phrases.get(phrase, phrase)


# --- Mods -------------------------------------------------------------------

func _load_mods() -> void:
	var found := _find_mods()
	for id in _sort_mods(found):
		_start_mod(id, found[id])
	write_log("LOADER", _t("Mods loaded: %d") % mods.size())


func _find_mods() -> Dictionary:
	var found := {}
	var disabled: Array = _config.get_value("loader", "disabled_mods", [])
	var dir := _game_dir.path_join("mods")
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_absolute(dir)

	for id in DirAccess.get_directories_at(dir):
		var manifest := dir.path_join(id).path_join("mod.json")
		if FileAccess.file_exists(manifest):
			_add_mod(found, disabled, id, FileAccess.get_file_as_string(manifest))
		else:
			write_log("LOADER", _t("mods/%s has no mod.json, skipped") % id)

	for file_name in DirAccess.get_files_at(dir):
		if file_name.get_extension().to_lower() != "zip":
			continue
		var path := dir.path_join(file_name)
		var zip := ZIPReader.new()
		if zip.open(path) != OK:
			write_log("ERROR", _t("Cannot open mods/%s") % file_name)
			continue
		var added := false
		for entry in zip.get_files():
			var parts := entry.split("/")
			if parts.size() == 3 and parts[0] == "mods" and parts[2] == "mod.json":
				added = _add_mod(found, disabled, parts[1], zip.read_file(entry).get_string_from_utf8()) or added
		zip.close()
		if added and not ProjectSettings.load_resource_pack(path):
			write_log("ERROR", _t("Cannot load mods/%s") % file_name)
	return found


func _add_mod(found: Dictionary, disabled: Array, id: String, json: String) -> bool:
	if id in disabled:
		write_log("LOADER", _t("%s is disabled in config.cfg") % id)
		return false
	if found.has(id):
		write_log("WARN", _t("%s is installed twice, the second copy is skipped") % id)
		return false
	var manifest = JSON.parse_string(json)
	if not manifest is Dictionary:
		write_log("ERROR", _t("%s: mod.json is not valid JSON") % id)
		return false
	found[id] = manifest
	return true


## Puts every mod after the mods it depends on.
func _sort_mods(found: Dictionary) -> Array[String]:
	var order: Array[String] = []
	var waiting := found.keys()
	waiting.sort()
	while not waiting.is_empty():
		var progress := false
		for id in waiting.duplicate():
			var dependencies: Array = found[id].get("dependencies", [])
			if dependencies.all(func(dependency): return dependency in order):
				order.append(id)
				waiting.erase(id)
				progress = true
		if not progress:
			for id in waiting:
				write_log("ERROR", _t("%s skipped, it needs: %s") % [id, ", ".join(found[id].get("dependencies", []))])
			break
	return order


func _start_mod(id: String, manifest: Dictionary) -> void:
	for dependency in manifest.get("dependencies", []):
		if not mods.has(dependency):
			write_log("ERROR", _t("%s skipped, %s did not load") % [id, dependency])
			return
	var path := "res://mods/%s/%s" % [id, manifest.get("main", "main.gd")]
	var script := load(path) as GDScript
	if script == null or not script.can_instantiate():
		write_log("ERROR", _t("%s: cannot load %s") % [id, path])
		return
	var mod = script.new()
	if not mod is Node:
		write_log("ERROR", _t("%s: %s must extend Node") % [id, path])
		return
	mod.name = id
	add_child(mod)
	mods[id] = manifest
	write_log("LOADER", _t("Loaded %s %s by %s") % [
		manifest.get("name", id), manifest.get("version", "?"), manifest.get("author", "?")])
	if mod.has_method("_mod_init"):
		mod._mod_init(self)


# --- Game menus -------------------------------------------------------------

func _on_node_added(node: Node) -> void:
	var script := node.get_script() as Script
	if script == null:
		return
	for callback in _ready_callbacks.get(script.resource_path, []):
		node.ready.connect(callback.bind(node), CONNECT_ONE_SHOT)


func _on_main_ready(main: Node) -> void:
	var label := main.get_node_or_null("main_menu/MenuTabContainer/Main/build_number") as Label
	if label != null:
		label.text += _t("  |  %s %s, mods: %d") % [LOADER_NAME, LOADER_VERSION, mods.size()]


func _on_host_menu_ready(menu: Node) -> void:
	if not _config.get_value("loader", "auto_modded_tag", true):
		return
	var button = menu.get("modded_checkbutton")
	if button is BaseButton and mods.values().any(func(mod): return not mod.get("client_only", false)):
		button.button_pressed = true
		write_log("LOADER", _t("Lobby tag \"modded\" is on"))


# --- Log and console --------------------------------------------------------

func write_log(source: String, message: String) -> void:
	# Other players' names and chat can get here, so control characters are removed.
	var clean := ""
	for c in message.replace("\n", " | ").replace("\t", " "):
		if c.unicode_at(0) >= 32 and c.unicode_at(0) != 127:
			clean += c
	if clean.is_empty():
		return
	_write_line("[%s] [%s] %s" % [Time.get_time_string_from_system(), source, clean], COLORS.get(source, ""))


func _write_line(line: String, color := "") -> void:
	_log_mutex.lock()
	if _log_file != null:
		_log_file.store_line(line)
		_log_file.flush()
	if _console_file != null:
		_console_file.store_line(line if color.is_empty() else "\u001b[%sm%s\u001b[0m" % [color, line])
		_console_file.flush()
	_log_mutex.unlock()


func _open_log() -> void:
	_log_file = FileAccess.open(_game_dir.path_join("the_home_mod/log.txt"), FileAccess.WRITE)
	_console_file = FileAccess.open(_game_dir.path_join("the_home_mod/console.tmp"), FileAccess.WRITE)


func _print_banner() -> void:
	for line in FileAccess.get_file_as_string(HOME + "banner.txt").split("\n", false):
		_write_line(line, "96")
	_write_line("")
	_write_line(_t("Mod Launcher for %s") % ProjectSettings.get_setting("application/config/name", "Standard Procedures"))
	_write_line(_t("Made by %s") % AUTHOR)
	_write_line(_t("Version %s, game version %s") % [
		LOADER_VERSION, ProjectSettings.get_setting("application/config/version", "?")])
	_write_line("")
	_write_line(_t("This is a homemade launcher. It may come to other games too."))
	_write_line(_t("We want to be a simple replacement for some other launchers, made for casual players."))
	_write_line("")
	_write_line(_t("Do not touch anything, because this crap may crash the mod launcher."), "93")
	_write_line(_t("We are starting some crazy stuff here..."), "93")
	_write_line("")


## Opens a CMD window that shows the log live and closes after the game.
func _open_console() -> void:
	if OS.get_name() != "Windows" or _console_file == null:
		return
	# The path goes through a variable: "cmd /c" breaks quoted paths with brackets, like Program Files (x86).
	OS.set_environment("THM_CONSOLE", "\"%s\"" % _game_dir.path_join("the_home_mod/console.cmd").replace("/", "\\"))
	OS.set_environment("THM_BYE", _t("Game closed."))
	OS.set_environment("THM_PID", str(OS.get_process_id()))
	OS.create_process("cmd.exe", ["/d", "/c", "%THM_CONSOLE%"], true)
