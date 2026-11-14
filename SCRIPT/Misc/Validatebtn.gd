#res://SCRIPT/Misc/Validatebtn.gd
extends Button

var exp : int = randi_range(5, 10)

func _pressed():

	print("🧪 VALIDATE BUTTON PRESSED")

	var workspace := get_tree().get_first_node_in_group("workspace")
	if workspace == null:
		return

	var all_atoms = workspace.workspace_atoms.duplicate()
	var validated_any : bool = false

	while all_atoms.size() > 0:

		var start = all_atoms.pop_back()

		if not is_instance_valid(start):
			continue

		var molecule = workspace.get_connected_atoms(start)

		# Remove molecule atoms from pool
		for atom in molecule:
			all_atoms.erase(atom)

		var recipe = Compound_Validation_Manager.validate_compound(molecule)

		if recipe:
			print("🌱 Compound crafted:", recipe.formula)

			InventoryData.add_xp(exp)
			print("⭐ XP given:", exp)

			Compound_Validation_Manager._add_to_inventory(recipe.formula)
			_cleanup_molecule(molecule)
			validated_any = true

	if not validated_any:
		print("❌ No valid compounds found")

func _cleanup_molecule(molecule: Array):
	print("🧹 Cleaning up molecule...")

	for atom in molecule:
		for electron in atom.electrons:
			if is_instance_valid(electron):
				electron.queue_free()

		if is_instance_valid(atom):
			atom.queue_free()

	print("🧹 Molecule removed from workspace")
