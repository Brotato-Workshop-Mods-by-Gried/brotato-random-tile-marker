extends "res://ui/menus/run/character_selection_inventory.gd"

# Colors the "?" (random character) tile like a character tile, using the
# AVERAGE difficulty beaten by the unlocked characters on the selected map,
# rounded DOWN. So a level only shows once the average reaches it: Nightmare
# only when every character has beaten Nightmare, Danger 0 only when every
# character has won at least once.
#   "-" (nothing beaten)   -> -1 -> plain background (Tier.COMMON)
#   Danger 0               ->  0 -> Tier.DANGER_0
#   Danger 1..5            -> background of that danger
#   Nightmare              -> Danger 5 background + Nightmare border
# Random map: each character uses the value the random view shows for it
# (vanilla rule: its lowest result across all maps).
# Locked characters are not counted.


func update_elements_color(current_zone_id: int) -> void:
	.update_elements_color(current_zone_id)
	_rtm_update_random_element_color(current_zone_id)


# The grid is rebuilt (new "?" tile) after the map color was applied, e.g. on
# first entry: init_coop_service -> _play_mode_init -> _set_base_ui_player_count.
# Vanilla only recolors after that for the random map, so color the "?" here too.
func set_elements(elements: Array, reverse_order: bool = false, replace: bool = true, prioritize_gameplay_elements: bool = false, animated_entrance: bool = false) -> void:
	.set_elements(elements, reverse_order, replace, prioritize_gameplay_elements, animated_entrance)
	var zone_id: int = -1 if ProgressData.settings.zone_is_random else RunData.current_zone
	_rtm_update_random_element_color(zone_id)


func _rtm_get_char_value(char_hash: int, zone_id: int) -> int:
	if zone_id != -1:
		return ProgressData.get_character_difficulty_info(char_hash, zone_id).max_difficulty_beaten.difficulty_value

	# Random map: same value the vanilla random view colors the tile with.
	var lowest = 999
	for zone_index in ZoneService.zones.size():
		var value = ProgressData.get_character_difficulty_info(char_hash, zone_index).max_difficulty_beaten.difficulty_value
		if value < lowest:
			lowest = value
	return lowest


# Max difficulty beaten (-1 = "-") of every unlocked character on the map.
# Also used by the "?" records panel (character_selection.gd extension).
func rtm_get_values(zone_id: int) -> Array:
	var values: Array = []
	for element in get_children():
		if element.is_random or element.item == null or element.item.is_locked:
			continue
		values.append(_rtm_get_char_value(element.item.my_id_hash, zone_id))
	return values


# Average rounded down: [1,1,1,3,3,3] -> 2, [-,0,0,1,1,1,5] -> 1
func rtm_get_average(values: Array) -> int:
	if values.empty():
		return -1
	var total := 0
	for value in values:
		total += value
	return int(floor(float(total) / values.size()))


func rtm_get_tier(average: int) -> int:
	if average < 0:
		return Tier.COMMON
	if average == 0:
		return Tier.DANGER_0
	return average


func _rtm_update_random_element_color(zone_id: int) -> void:
	var random_el = null
	for element in get_children():
		if element.is_random:
			random_el = element
			break

	var values := rtm_get_values(zone_id)
	if random_el == null or values.empty():
		return

	var tier := rtm_get_tier(rtm_get_average(values))

	var stylebox = random_el.get_stylebox("normal").duplicate()
	ItemService.change_inventory_element_stylebox_from_tier(stylebox, tier, 0.25, random_el._frame_panel)
	stylebox.bg_color.a = random_el.background_transparency
	random_el.add_stylebox_override("normal", stylebox)
