extends Node


# Called before the game's own scripts are loaded.
func _mod_init(loader: Node) -> void:
	loader.info("ExampleMod", "Hello from the first mod!")
