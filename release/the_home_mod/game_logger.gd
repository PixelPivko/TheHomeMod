extends Logger
## Receives everything the game and the engine print, and passes it to the loader's log.

var sink: Callable


func _log_message(message: String, error: bool) -> void:
	sink.call("ERROR" if error else "GAME", message.strip_edges())


func _log_error(function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	var text := rationale if not rationale.is_empty() else code
	var level := "WARN" if error_type == ERROR_TYPE_WARNING else "ERROR"
	sink.call(level, "%s (%s:%d in %s)" % [text, file, line, function])
