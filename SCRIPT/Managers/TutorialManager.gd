# res://SCRIPT/Managers/TutorialManager.gd
# Global name TutorialManager
extends Node



enum TutorialStep {
	START,
	SHOP_EMPTY,
	GO_WORKSHOP,
	SPAWN_ATOMS,
	SPAWN_ELECTRONS,
	ATTACH_ELECTRONS,
	BOND,
	VALIDATE,
	CHECK_INVENTORY,
	GO_GARDEN,
	PLANT,
	HARVEST,
	SELL,
	END
}



var tutorial_unlocked_atoms : Dictionary = {
	"H": true,
	"C": true,
	"O": true,
	"Na": false,
	"N": false
}

# 🧪 tutorial Chemical compounds inventory
var tutorial_inventory_data_item : Dictionary = {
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

# 🌱 tutorial Plant inventory
var tutorial_plant_inventory : Dictionary = {
	"H2O Plant": 1,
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


# ⚛ tutorial Atom inventory
var tutorial_atom_inventory: Dictionary = {
	"H": 6,
	"C": 0,
	"O": 3,
	"Na": 0,
	"N": 0
}


# 🌿 tutorial Garden upgrades
var tutorial_garden_upgrade_data := {
	"extra_pots": 0,
	"growth_speed_bonus": 0.0,
	"extra_harvest_chance": 0.0,
	"flat_harvest_bonus": 0,
	"return_compound_on_harvest": false
}



var tutorial_garden_upgrade_levels := {
	"extra_pots": 0,
	"growth_speed": 0,
	"harvest_bonus": 0
}


# 🪐 tutorial Electron inventory 
var tutorial_electron_inventory: Dictionary = {
	"electron": 8
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
