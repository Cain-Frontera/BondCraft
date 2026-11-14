#res://SCRIPT/Globals/Inventory_data.gd
# Global name InventoryData
extends Node

signal level_up_occurred(new_level, unlocked_text)
signal xp_changed(current_xp, xp_to_next_level)

var player_name : String = "Player"
var money : int = 100
var is_admin : bool = false
var tutorial_completed : bool = false
var tutorial_active : bool = true
var tutorial_step_index : int = 0

# -----------------------
# LEVEL SYSTEM
# -----------------------
var player_level : int = 0
var current_xp : int = 0
var xp_to_next_level : int = 20

var unlocked_atoms : Dictionary = {
	"H": true,
	"C": true,
	"O": true,
	"Na": false,
	"N": false
}

# 🧪 Chemical compounds inventory
var inventory_data_item : Dictionary = {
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
	"NaH": 0,
	"CH3OH": 0,
	"C3H8": 0,
	"C2H5OH": 0,
	"C2H6": 0
}

# 🌱 Plant inventory
var plant_inventory : Dictionary = {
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


# ⚛ Atom inventory
var atom_inventory: Dictionary = {
	"H": 5, # starting number of atoms
	"C": 5,
	"O": 5,
	"Na": 0,
	"N": 0
}


# 🌿 Garden upgrades
var garden_upgrade_data := {
	"extra_pots": 0,
	"growth_speed_bonus": 0.0,
	"extra_harvest_chance": 0.0,
	"flat_harvest_bonus": 0,
	"return_compound_on_harvest": false
}



var garden_upgrade_levels := {
	"extra_pots": 0,
	"growth_speed": 0,
	"harvest_bonus": 0
}


# 🪐 Electron inventory (optional if you track them separately)
var electron_inventory: Dictionary = {
	"electron": 25
}


func add_money(amount: int):
	money += amount
	print("💵 Money added:", amount)
	print("💰 Total money:", money)

func add_xp(amount: int):
	current_xp += amount
	print("⭐ XP gained:", amount)
	print("⭐ Current XP:", current_xp, "/", xp_to_next_level)

	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		_level_up()
	
	emit_signal("xp_changed", current_xp, xp_to_next_level)

func _level_up():

	player_level += 1
	print("🎉 LEVEL UP! New Level:", player_level)

	xp_to_next_level += 10
	print("📈 Next level XP requirement:", xp_to_next_level)

	var unlock_message := "Level %d Reached!\n\n" % player_level

	# Atom unlocks
	if player_level == 4:
		unlocked_atoms["Na"] = true
		unlock_message += "🧪 Sodium Unlocked!\n"

	if player_level == 5:
		unlocked_atoms["N"] = true
		unlock_message += "🧪 Nitrogen Unlocked!\n"

	# Garden upgrades
	if player_level >= 1 and player_level <= 3:
		unlock_message += "🌿 Garden Upgrade Tier Unlocked!\n"

	emit_signal("level_up_occurred", player_level, unlock_message)
