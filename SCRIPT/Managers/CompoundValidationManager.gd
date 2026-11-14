# res://SCRIPT/Managers/CompoundValidationManager.gd
# Global name Compound_Validation_Manager
extends Node
class_name CompoundValidationManager

func validate_compound(atoms: Array):

	print("🔍 Validating compound...")
	print("📦 Original atom count:", atoms.size())

	# 🔥 FILTER DEAD ATOMS
	var valid_atoms := []
	for atom in atoms:
		if is_instance_valid(atom):
			valid_atoms.append(atom)
		else:
			print("⚠ Skipping freed atom")

	if valid_atoms.is_empty():
		print("❌ No valid atoms to validate")
		return null

	print("📦 Valid atom count:", valid_atoms.size())

	# Choose central from VALID atoms only
	var central_atom = valid_atoms[0]

	for atom in valid_atoms:
		if atom.bonds.size() > central_atom.bonds.size():
			central_atom = atom

	print("🎯 Central atom chosen:", central_atom.atom_symbol)

	# Build recursive signature
	var signature := _build_atom_signature(central_atom)
	print("🧪 CENTRAL SIGNATURE:", signature)

	# Check against recipes
	# 1️⃣ Try signature match first
	var recipe = Compound_Database.get_recipe(signature)
	if recipe:
		print("✅ VALID COMPOUND (by signature)")
		print("   Name:", recipe.name)
		print("   Formula:", recipe.formula)
		return recipe

	# 2️⃣ If signature fails → try formula match
	var formula := _build_formula(valid_atoms)
	recipe = Compound_Database.get_recipe_by_formula(formula)

	if recipe:
		print("✅ VALID COMPOUND (by formula)")
		print("   Name:", recipe.name)
		print("   Formula:", recipe.formula)
		return recipe

	print("❌ INVALID COMPOUND")
	return null

func _build_atom_signature(atom: Atom, parent: Atom = null) -> String:

	if not is_instance_valid(atom):
		return ""

	var bonded_symbols := []

	for bonded in atom.get_unique_bonded_atoms():

		if not is_instance_valid(bonded):
			continue

		if bonded == parent:
			continue

		bonded_symbols.append(_build_atom_signature(bonded, atom))

	bonded_symbols.sort()

	if bonded_symbols.is_empty():
		return atom.atom_symbol
	else:
		var inner := ",".join(bonded_symbols)
		return atom.atom_symbol + "(" + inner + ")"

func _build_formula(atoms: Array) -> String:

	var counts := {}

	for atom in atoms:

		if not is_instance_valid(atom):
			print("⚠ Skipping freed atom in formula")
			continue

		var symbol = atom.atom_symbol

		if not counts.has(symbol):
			counts[symbol] = 0

		counts[symbol] += 1

	print("🧮 Atom counts:", counts)

	# Standard order: C, H, then alphabetical
	var formula := ""

	if counts.has("C"):
		formula += "C"
		if counts["C"] > 1:
			formula += str(counts["C"])
		counts.erase("C")

	if counts.has("H"):
		formula += "H"
		if counts["H"] > 1:
			formula += str(counts["H"])
		counts.erase("H")

	var remaining_keys = counts.keys()
	remaining_keys.sort()

	for key in remaining_keys:
		formula += key
		if counts[key] > 1:
			formula += str(counts[key])

	print("🧪 BUILT FORMULA:", formula)
	return formula

func _add_to_inventory(formula: String):
	if not InventoryData.inventory_data_item.has(formula):
		print("🆕 New compound added to inventory:", formula)
		InventoryData.inventory_data_item[formula] = 0

	InventoryData.inventory_data_item[formula] += 1
	print("📦 Inventory updated:", formula, "→",
		InventoryData.inventory_data_item[formula])
