extends Node

# Random Tile Marker for Brotato (v1.2.x)
# Colors the "?" random-character tile in character selection with the
# average difficulty (rounded down) beaten by your unlocked characters on the
# selected map.

const LOG_NAME := "RandomTileMarker"

var mod_dir_path := ""


func _init() -> void:
	mod_dir_path = get_script().resource_path.get_base_dir()
	var ext_dir = mod_dir_path.plus_file("extensions")

	ModLoaderMod.install_script_extension(ext_dir.plus_file("ui/menus/run/character_selection_inventory.gd"))
	ModLoaderMod.install_script_extension(ext_dir.plus_file("ui/menus/run/character_selection.gd"))

	ModLoaderLog.info("Installed script extensions", LOG_NAME)
