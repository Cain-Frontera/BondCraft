# res://SCRIPT/Managers/Bond_Manager.gd
extends Node

var first_electron: Electron = null

# 🔐 Electron → Electron bond map
var electron_bonds := {}		# Electron : Electron
var bond_nodes := {}			# Electron : Bond


func select_electron(e: Electron):
	DragComponent.force_clear_all()

	if e.attached_atom == null:
		print("❌ Electron has no atom")
		return

	print("👆 Tapped electron:", e.name, "Atom:", e.attached_atom.atom_symbol)

	# First pick
	if first_electron == null:
		first_electron = e
		print("🟦 First electron selected:", e.name)
		return

	# Same electron → cancel
	if first_electron == e:
		print("↩ Selection canceled")
		first_electron = null
		return

	# 🔁 SAME PAIR → BREAK
	if is_bonded_pair(first_electron, e):
		print("💥 Same electrons tapped again → breaking bond")
		break_bond(first_electron)
		first_electron = null
		return

	# 🚫 Either electron already bonded
	if is_electron_bonded(first_electron) or is_electron_bonded(e):
		print("⚠ One electron already bonded → blocked")
		first_electron = null
		return

	# 🔗 Try bond
	try_bond_electrons(first_electron, e)
	first_electron = null


func try_bond_electrons(a: Electron, b: Electron):
	print("🔍 Attempt bond:")
	print("   A:", a.name, "Atom:", a.attached_atom.atom_symbol)
	print("   B:", b.name, "Atom:", b.attached_atom.atom_symbol)

	if a.attached_atom == b.attached_atom:
		print("❌ Same atom — cannot bond")
		return

	var atom_a := a.attached_atom
	var atom_b := b.attached_atom

	if not atom_a.has_full_valence() or not atom_b.has_full_valence():
		print("❌ Atoms must have full valence before bonding")
		return

	if not atom_a.can_bond() or not atom_b.can_bond():
		print("❌ Bond limit reached")
		return

	# Register atom bond
	atom_a.form_bond(atom_b)

	var workspace := get_tree().get_first_node_in_group("workspace")
	if workspace:
		print("📡 Notifying workspace about bond")
		workspace.check_molecule_completion(atom_a)

	# Register electron bond
	electron_bonds[a] = b
	electron_bonds[b] = a

	print("🧬 ELECTRON BONDED:", a.name, "<->", b.name)

	draw_bond_visual(a, b)


func break_bond(e: Electron):
	if not electron_bonds.has(e):
		print("⚠ Electron has no bond")
		return

	var other = electron_bonds[e]
	print("💥 BREAKING ELECTRON BOND:",
		e.electron_id, "<->", other.electron_id)

	# Atom logic
	if is_instance_valid(e.attached_atom) and is_instance_valid(other.attached_atom):
		e.attached_atom.break_bond(other.attached_atom)

	# 💣 Kill the bond line EXACTLY
	if bond_nodes.has(e):
		var bond = bond_nodes[e]
		if is_instance_valid(bond):
			bond.queue_free()
			print("🧹 Bond line removed")

	# Clear maps
	electron_bonds.erase(e)
	electron_bonds.erase(other)
	bond_nodes.erase(e)
	bond_nodes.erase(other)


func is_electron_bonded(e: Electron) -> bool:
	return electron_bonds.has(e)


func is_bonded_pair(a: Electron, b: Electron) -> bool:
	return electron_bonds.get(a) == b


func draw_bond_visual(a: Electron, b: Electron):
	var bond := preload("res://SCENE/Atoms/Bond.tscn").instantiate()
	bond.setup(a, b)

	get_tree().current_scene.add_child(bond)

	# 🔐 Track bond node
	bond_nodes[a] = bond
	bond_nodes[b] = bond

	print("📎 Bond node registered for:", a.electron_id, "<->", b.electron_id)


func is_selected(e: Electron) -> bool:
	return first_electron == e


func clear_selection():
	first_electron = null
