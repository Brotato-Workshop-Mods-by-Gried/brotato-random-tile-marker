extends "res://ui/menus/run/character_selection.gd"

# Shows the Records panel for the "?" (random character) tile, which vanilla
# hides. Instead of one character's record it lists how many unlocked
# characters have each difficulty as their max beaten on the selected map
# (Danger 0 .. Nightmare), then the average the "?" tile is colored with.
#   Max difficulty beaten
#   Danger 0 - 3
#   ...
#   Nightmare - 1
#   Avg. difficulty beaten
#   Danger 2
# Values come from the inventory extension, so panel and tile always agree.
# The "?" detail panel (left) gets the same tier coloring as the tile.

const RTM_MIN_DIFFICULTY := 0
const RTM_MAX_DIFFICULTY := 6  # Nightmare

# The Records panel's content area is 440 px high (500 minus margins). With
# the vanilla spacing of 25 between scroll icon, "Records" and the values the
# 7 rows + average need ~445 px, the panel grows and a scrollbar appears.
# For "?" the spacing is reduced so the panel keeps the vanilla height.
const RTM_RANDOM_SEPARATION := 8

var _rtm_random_shown := false
var _rtm_vanilla_separation := -1


func _on_element_focused(element: InventoryElement, inventory_player_index: int, displayPanelData: bool = true) -> void:
	._on_element_focused(element, inventory_player_index, displayPanelData)

	# Like vanilla's panel: single player only (player 0), nothing chosen yet.
	_rtm_random_shown = (
		element.is_random
		and not RunData.is_coop_run
		and _player_characters[0] == null
	)

	_rtm_set_compact(_rtm_random_shown)
	if _rtm_random_shown:
		_rtm_show_random_records()


# Spacing of the panel's main VBox (scroll icon / "Records" / values).
func _rtm_set_compact(compact: bool) -> void:
	var vbox = _info_panel.get_node_or_null("MarginContainer/VBoxContainer")
	if vbox == null:
		return
	if _rtm_vanilla_separation < 0:
		_rtm_vanilla_separation = vbox.get_constant("separation")
	var separation: int = RTM_RANDOM_SEPARATION if compact else _rtm_vanilla_separation
	vbox.add_constant_override("separation", separation)


# Vanilla reloads the last character's panel on map change, which would
# overwrite the "?" records (and the "?" description), so refresh ours instead.
func reload_info_panel() -> void:
	if RunData.is_coop_run:
		_rtm_random_shown = false
	if _rtm_random_shown:
		_rtm_show_random_records()
		return
	.reload_info_panel()


func _rtm_show_random_records() -> void:
	var zone_id: int = -1 if ProgressData.settings.zone_is_random else RunData.current_zone
	var values: Array = _inventory1.rtm_get_values(zone_id)
	var average: int = _inventory1.rtm_get_average(values)

	var lines: Array = []
	for difficulty in range(RTM_MIN_DIFFICULTY, RTM_MAX_DIFFICULTY + 1):
		lines.append("%s - %d" % [_rtm_difficulty_name(difficulty), values.count(difficulty)])

	_info_panel.visible = true
	_info_panel._max_diff_title.text = "MAX_DIFFICULTY_BEATEN"
	_info_panel._max_diff_value.text = PoolStringArray(lines).join("\n")
	_info_panel._max_endless_title.text = "Avg. difficulty beaten"
	_info_panel._max_endless_value.text = _rtm_difficulty_name(average) if average >= 0 else tr("NO_RECORDS_YET")

	var tier: int = _inventory1.rtm_get_tier(average)
	var stylebox = _info_panel.get_stylebox("panel").duplicate()
	ItemService.change_panel_stylebox_from_tier(stylebox, tier, false, get_node_or_null("%frame_infopanel"))
	_info_panel.add_stylebox_override("panel", stylebox)

	_rtm_color_detail_panel(tier)


# The detail panel (left, "Random" + description) like a character's one:
# vanilla's set_custom_data hides its frame and keeps the last character's
# colors; color it with the "?" tier instead, Nightmare frame included
# (same call as CharacterPanelUI._update_stylebox).
func _rtm_color_detail_panel(tier: int) -> void:
	var panel = _get_panels()[0]
	if panel == null:
		return
	panel.remove_stylebox_override("panel")
	var stylebox = panel.get_stylebox("panel").duplicate()
	ItemService.change_panel_stylebox_from_tier(stylebox, tier, false, panel._frame)
	panel.add_stylebox_override("panel", stylebox)


func _rtm_difficulty_name(difficulty: int) -> String:
	var data = ItemService.get_element(ItemService.difficulties, Keys.empty_hash, difficulty)
	if data == null:
		return str(difficulty)
	return Text.text(data.name, [str(data.value)])
