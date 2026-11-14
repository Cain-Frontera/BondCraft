# res://SCRIPT/Managers/CompoundDatabase.gd
# Global name Compound_Database
extends Node
class_name CompoundDatabase

var recipes := {}
var formulas := {}

func _ready():
	print("📘 CompoundDatabase ready")
	_load_default_recipes()

func _load_default_recipes():
	print("📘 Loading validated recipes...")

	# ===== Basic Stable Molecules =====
	_add_recipe("Water", "H2O", "O(H,H)")
	_add_recipe("Hydrogen Gas", "H2", "H(H)")
	_add_recipe("Oxygen Gas", "O2", "O(O)")
	_add_recipe("Nitrogen Gas", "N2", "N(N)")
	_add_recipe("Methane", "CH4", "C(H,H,H,H)")
	_add_recipe("Carbon Dioxide", "CO2", "C(O,O)")

	# ===== Simple Carbon-Oxygen Compounds =====
	_add_recipe("Formaldehyde", "CH2O", "C(H,H,O)")
	_add_recipe("Formic Acid", "CH2O2", "C(H,H,O(O))")
	_add_recipe("Carbonic Acid", "H2CO3", "C(O(H),O(H),O)")

	# ===== Simple Nitrogen Compounds =====
	_add_recipe("Ammonia", "NH3", "N(H,H,H)")
	_add_recipe("Hydroxylamine", "NH2OH", "N(H,H,O(H))")
	_add_recipe("Nitroxyl", "HNO", "N(H,H,O)")
	_add_recipe("Hydrazine", "N2H4", "N(H,H,N(H,H))")
	_add_recipe("Ammonium Hydroxide", "NH4OH", "N(H,H,H,H(O))")

	# ===== Simple Hydrocarbons =====
	_add_recipe("Ethane", "C2H6", "C(H,H,H,C(H,H,H))")
	_add_recipe("Ethylene", "C2H4", "C(H,H,C(H,H))")
	_add_recipe("Acetylene", "C2H2", "C(H,H,C(H,H))")
	_add_recipe("Propane", "C3H8", "C(H,H,H,C(H,H,C(H,H,H)))")

	# ===== Alcohols =====
	_add_recipe("Methanol", "CH3OH", "C(H,H,H,O(H))")
	_add_recipe("Ethanol", "C2H5OH", "C(H,H,H,C(H,H,O(H)))")

	# ===== Sodium Compounds =====
	_add_recipe("Sodium Hydride", "NaH", "Na(H)")
	_add_recipe("Sodium Hydroxide", "NaOH", "Na(O(H))")
	_add_recipe("Sodium Oxide", "Na2O", "Na(O,Na)")

	# ===== Amine & Amide Compounds =====
	_add_recipe("Methylamine", "CH5N", "C(H,H,H,N(H,H))")
	_add_recipe("Dimethylamine", "C2H7N", "C(H,H,H,C(H,H,N(H)))")
	_add_recipe("Acetamide", "C2H5NO", "C(H,H,C(H,H,N(O)))")
	_add_recipe("Formamide", "CH3NO", "C(H,H,H,N(O))")
	_add_recipe("Hydrogen Cyanide", "HCN", "C(H,N)")

	print("📘 Total recipes loaded:", recipes.size())


func _add_recipe(name, formula, signature):
	var data = {
		"name": name,
		"formula": formula
	}

	recipes[signature] = data
	formulas[formula] = data

	print("📘 Recipe loaded:", name, "→", signature, "|", formula)

func get_recipe(signature):
	print("🔎 Looking for recipe:", signature)
	return recipes.get(signature, null)

func get_recipe_by_formula(formula):
	print("🔎 Looking for formula:", formula)
	return formulas.get(formula, null)
