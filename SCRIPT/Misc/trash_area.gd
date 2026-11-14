#res://SCRIPT/Misc/trash_area.gd
extends Area2D

func _ready():
	area_entered.connect(_on_area_entered)
	print("🗑 TrashArea ready")


func _on_area_entered(area: Area2D):
	var node := area.get_parent()
	if node == null:
		return

	print("🗑 TrashArea touched by:", node.name)

	# Electron
	if node is Electron:
		var symbol = "electron" # lowercase to match InventoryData
		# You can remove the get_atom_symbol check, electrons don't have formulas
		# Only detach if attached to an atom OR atom is being deleted
		if node.attached_atom == null or node.attached_atom.is_queued_for_deletion():
			print("🗑 Returning Electron to inventory:", symbol)
			InventoryData.electron_inventory[symbol] += 1
			node.queue_free()
		else:
			print("⚠️ Electron attached to atom, not returning:", node.attached_atom.atom_symbol)
		return

		# Only detach if attached to an atom OR atom is being deleted
		if node.attached_atom == null or node.attached_atom.is_queued_for_deletion():
			print("🗑 Returning Electron to inventory:", symbol)
			InventoryData.electron_inventory[symbol] += 1
			node.queue_free()
		else:
			print("⚠️ Electron attached to atom, not returning:", node.attached_atom.atom_symbol)
		return

	# Atom  
	if node is Atom:

		var atom_symbol = node.atom_symbol
		print("🗑 Returning Atom to inventory:", atom_symbol)

		# 💥 BREAK ALL BONDS FIRST
		node.break_all_bonds()

		# 💥 BREAK ALL ELECTRON BONDS TOO
		for electron in node.electrons.duplicate():
			BondManager.break_bond(electron)

			print("🗑 Returning attached electron to inventory")

			if InventoryData.electron_inventory.has("electron"):
				InventoryData.electron_inventory["electron"] += 1
			else:
				InventoryData.electron_inventory["electron"] = 1

			electron.queue_free()

		# Return atom to inventory
		if InventoryData.atom_inventory.has(atom_symbol):
			InventoryData.atom_inventory[atom_symbol] += 1
		else:
			InventoryData.atom_inventory[atom_symbol] = 1

		node.queue_free()
		return
