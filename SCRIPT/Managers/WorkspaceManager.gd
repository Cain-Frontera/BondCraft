#res://SCRIPT/Managers/WorkspaceManager.gd
extends Node
class_name WorkspaceManager

@export var atom_layer: Node2D 

var workspace_atoms: Array = []
var workspace_electrons: Array = []
var completed_molecule: Array = []


func _ready():
	add_to_group("workspace")
	print("🧪 WorkspaceManager ready")

	if atom_layer == null:
		print("❌ AtomLayer not assigned in WorkspaceManager")


func register_atom(atom: Atom):
	if atom in workspace_atoms:
		return

	workspace_atoms.append(atom)
	print("🧪 [Workspace] Atom registered:", atom.atom_symbol)


func unregister_atom(atom: Atom):
	if atom in workspace_atoms:
		workspace_atoms.erase(atom)
		print("🧪 [Workspace] Atom unregistered:", atom.atom_symbol)


func get_connected_atoms(start_atom: Atom) -> Array:
	var visited := []
	var stack := [start_atom]

	while stack.size() > 0:
		var current = stack.pop_back()
		if current in visited:
			continue

		visited.append(current)

		for bonded in current.bonds:
			if bonded not in visited:
				stack.append(bonded)

	print("🔗 [Workspace] Molecule:",
		visited.map(func(a): return a.atom_symbol))
	return visited

func check_molecule_completion(start_atom: Atom):
	print("🔍 [Workspace] Checking molecule completion...")

	var molecule := get_connected_atoms(start_atom)

	for atom in molecule:
		if atom.bond_count != atom.max_bond_count:
			print("⛔ Incomplete — bonds not satisfied:",
				atom.atom_symbol,
				atom.bond_count, "/", atom.max_bond_count)
			return



	print("✅ Molecule is CHEMICALLY COMPLETE")
	completed_molecule = molecule
	print("🧪 [Workspace] Molecule ready for validation (waiting for button)")

func _on_molecule_completed(molecule: Array):
	print("🧪 [Workspace] Molecule completed!")

	for atom in molecule:
		print("   ⚛", atom.atom_symbol, "bonds:", atom.bonds.size())

	var recipe = Compound_Validation_Manager.validate_compound(molecule)

	if recipe:
		print("🌱 Compound created:", recipe.formula)
	else:
		print("⚠ Molecule not a valid compound")

func spawn_atom(symbol: String, spawn_pos: Vector2):
	# ✅ Check inventory first
	if InventoryData.atom_inventory.get(symbol, 0) <= 0:
		print("❌ Not enough", symbol, "atoms in inventory!")
		return

	# Consume 1 atom
	InventoryData.atom_inventory[symbol] -= 1
	print("📦 Atom consumed:", symbol, "Remaining:", InventoryData.atom_inventory[symbol])

	# Spawn atom normally
	if atom_layer == null:
		print("❌ Cannot spawn atom — AtomLayer missing")
		return

	var scene: PackedScene = null

	match symbol:
		"H":
			scene = preload("res://SCENE/Atoms/hydrogen.tscn")
		"C":
			scene = preload("res://SCENE/Atoms/carbon.tscn")
		"O":
			scene = preload("res://SCENE/Atoms/oxygen.tscn")
		"Na":
			scene = preload("res://SCENE/Atoms/sodium.tscn")
		"N":
			scene = preload("res://SCENE/Atoms/nitrogen.tscn")
		
		_:
			print("❌ Unknown atom symbol:", symbol)
			return

	var atom = scene.instantiate()
	atom_layer.add_child(atom)
	atom.global_position = spawn_pos
	print("⚛ Atom spawned:", symbol, "at", atom.global_position)

	register_atom(atom)

func return_all_atoms_to_inventory():

	print("🔄 Returning all workspace atoms + electrons to inventory...")

	# ----- Return Atoms -----
	for atom in workspace_atoms:

		if atom == null:
			continue

		var symbol = atom.atom_symbol

		if InventoryData.atom_inventory.has(symbol):
			InventoryData.atom_inventory[symbol] += 1
		else:
			InventoryData.atom_inventory[symbol] = 1

		print("📦 Refunded atom:", symbol)

		atom.queue_free()

	workspace_atoms.clear()


	# ----- Return Electrons -----
	for electron in workspace_electrons:

		if electron == null:
			continue

		InventoryData.electron_inventory["electron"] += 1
		print("⚡ Refunded electron")

		electron.queue_free()

	workspace_electrons.clear()

	print("✅ Workspace fully cleared")

func register_electron(electron):
	if electron in workspace_electrons:
		return

	workspace_electrons.append(electron)
	print("⚡ [Workspace] Electron registered")


func unregister_electron(electron):
	if electron in workspace_electrons:
		workspace_electrons.erase(electron)
		print("⚡ [Workspace] Electron unregistered")
