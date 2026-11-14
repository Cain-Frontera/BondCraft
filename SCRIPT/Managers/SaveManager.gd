#res://SCRIPT/Managers/SaveManager.gd
# Global name SaveManager
extends Node
class_name Save_Manager

var autosave_timer : Timer
var is_quitting := false
const SAVE_PATH := "user://save_game.json"

func _ready():

	print("💾 SaveManager ready")

	load_game()

	get_tree().scene_changed.connect(_on_scene_changed)

	_setup_autosave()


func _on_scene_changed():

	if is_quitting:
		return

	var new_scene = get_tree().current_scene
	if new_scene == null:
		print("⚠ Scene changed but current_scene is null")
		return

	print("🔄 Scene changed:", new_scene.name)

	if get_tree() != null:
		await get_tree().process_frame

	load_game()


# ===============================
# SAVE
# ===============================
func save_game(player_name: String):

	print("💾 Saving game...")

	var save_data := {}

	# --- Player ---
	save_data["player_name"] = InventoryData.player_name
	save_data["money"] = InventoryData.money

	# --- Level ---
	save_data["player_level"] = InventoryData.player_level
	save_data["current_xp"] = InventoryData.current_xp
	save_data["xp_to_next_level"] = InventoryData.xp_to_next_level
	save_data["unlocked_atoms"] = InventoryData.unlocked_atoms

	# --- Inventories ---
	save_data["atom_inventory"] = InventoryData.atom_inventory
	save_data["electron_inventory"] = InventoryData.electron_inventory
	save_data["compound_inventory"] = InventoryData.inventory_data_item
	save_data["plant_inventory"] = InventoryData.plant_inventory

	# --- Garden upgrades ---
	save_data["garden_upgrade_data"] = InventoryData.garden_upgrade_data
	save_data["garden_upgrade_levels"] = InventoryData.garden_upgrade_levels

	# --- Garden state ---
	save_data["garden_state"] = _collect_garden_state()

	# --- Save timestamp (for future offline growth support)
	save_data["save_time"] = Time.get_unix_time_from_system()

	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file:
		file.store_string(JSON.stringify(save_data, "\t"))
		file.close()
		print("✅ Game saved successfully")
	else:
		print("❌ Failed to save game")

# ===============================
# AUTO SAVE
# ===============================
func _setup_autosave():

	autosave_timer = Timer.new()
	autosave_timer.wait_time = 60.0
	autosave_timer.one_shot = false
	autosave_timer.autostart = true

	add_child(autosave_timer)

	autosave_timer.timeout.connect(_on_autosave_timeout)

	print("⏱ Autosave timer started (60 seconds)")

func _on_autosave_timeout():

	if is_quitting:
		return

	print("💾 Auto-saving (60s interval)...")
	save_game(InventoryData.player_name)



# ===============================
# LOAD
# ===============================
func load_game():

	if not FileAccess.file_exists(SAVE_PATH):
		print("⚠ No save file found")
		return

	print("📂 Loading game...")

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var content = file.get_as_text()
	file.close()

	var json = JSON.new()
	var result = json.parse(content)

	if result != OK:
		print("❌ JSON parse error")
		return

	var data = json.data

	# --- Player ---
	InventoryData.player_name = data.get("player_name", "Player")
	print("👤 Player name loaded:", InventoryData.player_name)
	
	InventoryData.money = data.get("money", 0)

	# ---Level---
	InventoryData.player_level = data.get("player_level", 0)
	InventoryData.current_xp = data.get("current_xp", 0)
	InventoryData.xp_to_next_level = data.get("xp_to_next_level", 10)
	InventoryData.unlocked_atoms.merge(data.get("unlocked_atoms", {}), true)

	print("🎮 Level loaded:", InventoryData.player_level)

	# --- Safe inventory restore (keeps missing keys)
	InventoryData.atom_inventory.merge(data.get("atom_inventory", {}), true)
	InventoryData.electron_inventory.merge(data.get("electron_inventory", {}), true)
	InventoryData.inventory_data_item.merge(data.get("compound_inventory", {}), true)
	InventoryData.plant_inventory.merge(data.get("plant_inventory", {}), true)

	InventoryData.garden_upgrade_data.merge(data.get("garden_upgrade_data", {}), true)
	InventoryData.garden_upgrade_levels.merge(data.get("garden_upgrade_levels", {}), true)

	print("✅ Core data loaded")



	# Delay garden restore by 1 frame (ensures grid exists)
	await get_tree().process_frame
	_restore_garden_state(data.get("garden_state", []))


# ===============================
# GARDEN SAVE
# ===============================
func _collect_garden_state() -> Array:

	var garden = get_tree().get_first_node_in_group("Garden")
	if garden == null:
		print("⚠ Garden not found for saving")
		return []

	var result := []

	for area in garden.get_node("GrowAreas").get_children():

		var entry := {}

		if area.current_plant != null:

			entry["plant_scene"] = area.current_plant.scene_file_path
			entry["growth"] = area.current_plant.growth_progress

		else:
			entry["plant_scene"] = ""
			entry["growth"] = 0.0

		result.append(entry)

	print("🌿 Garden state collected:", result.size())
	return result


# ===============================
# GARDEN LOAD
# ===============================
func _restore_garden_state(garden_state: Array):

	var garden = get_tree().get_first_node_in_group("Garden")
	if garden == null:
		print("⚠ Garden not found for loading")
		return

	var areas = garden.get_node("GrowAreas").get_children()

	for i in range(min(areas.size(), garden_state.size())):

		var area = areas[i]
		var entry = garden_state[i]

		if entry["plant_scene"] != "":

			var scene = load(entry["plant_scene"])
			if scene == null:
				print("❌ Failed to load plant scene:", entry["plant_scene"])
				continue

			var plant = scene.instantiate()

			area.add_child(plant)
			area.current_plant = plant

			plant.growth_progress = entry["growth"]

			if plant.has_method("update_growth_visual"):
				plant.update_growth_visual()

	print("🌿 Garden restored")


func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("💾 Auto-saving on game close")
		is_quitting = true
		save_game(InventoryData.player_name)

# ===============================
# RESET SAVE
# ===============================
func reset_save():

	print("🗑 Resetting save file...")

	# --- Delete file ---
	if FileAccess.file_exists(SAVE_PATH):
		var dir = DirAccess.open("user://")
		if dir:
			dir.remove("save_game.json")
			print("🗑 Save file deleted")
	else:
		print("⚠ No save file to delete")

	# --- Reset InventoryData manually ---
	InventoryData.player_name = "Player"
	InventoryData.money = 100

	InventoryData.player_level = 0
	InventoryData.current_xp = 0
	InventoryData.xp_to_next_level = 20

	

	InventoryData.atom_inventory = {
		"H": 5,
		"C": 5,
		"O": 5,
		"Na": 0,
		"N": 0
	}

	InventoryData.electron_inventory = {
		"electron": 25
	}

	InventoryData.inventory_data_item = {
		"H2O": 0,
		"CO2": 0,
		"CH4": 0,
		"H2": 0,
		"O2": 0,
		"N2": 0,
		"CO": 0,
		"CH2O": 0,
		"NH3": 0,
		"H2O2": 0,
		"NaH": 0
	}

	InventoryData.plant_inventory = {
		"H2O Plant": 5,
		"CO2 Plant": 0,
		"CH4 Plant": 0,
		"H2O2 Plant": 0,
		"H2 Plant": 0,
		"NaH Plant": 0,
		"NH3 Plant": 0,
		"CH3OH Plant": 0,
		"CH2O Plant": 0,
		"C3H8 Plant": 0,
		"C2H5OH Plant": 0,
		"C2H6 Plant": 0
	}

	InventoryData.player_level = 0
	InventoryData.current_xp = 0
	InventoryData.xp_to_next_level = 10

	InventoryData.unlocked_atoms = {
		"H": true,
		"C": true,
		"O": true,
		"Na": false,
		"N": false
	}

	InventoryData.garden_upgrade_data = {
		"extra_pots": 0,
		"growth_speed_bonus": 0.0,
		"extra_harvest_chance": 0.0
	}

	InventoryData.garden_upgrade_levels = {
		"extra_pots": 0,
		"growth_speed": 0,
		"harvest_bonus": 0
	}

	print("♻ All data reset to default")

	# --- Clear garden ---
	await get_tree().process_frame
	_restore_garden_state([])

	# --- Save fresh state ---
	save_game(InventoryData.player_name)

	print("✅ Reset complete")
