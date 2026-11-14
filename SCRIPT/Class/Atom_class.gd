#res://SCRIPT/Class/Atom_class.gd
class_name Atom
extends Node2D

const COLOR_NORMAL := Color.WHITE
const COLOR_BOND_MODE := Color.AQUAMARINE
const COLOR_SELECTED := Color.PINK
const COLOR_DIM := Color.GRAY


@export var buy_price : int = 10

@export var atom_name: String
@export var atom_symbol: String
@export var atomic_number: int
@export var electron_radius := 24.0

# CURRENT number of electrons in the outer shell
@export var valence_electrons: int = 0
# MAX electrons the atom can have in outer shell
@export var max_valence_electrons: int
# MAX bonds the atom can form
@export var max_bond_count: int
@export var charge: int = 0

var bond_count: int = 0
var selected_for_bond := false
var bonds: Array = [] # Stores atoms this one is bonded to


@onready var slots := $AttachPoints.get_children()

var electrons: Array = []
var slot_map := {} # Electron -> Slot

func _ready():
	add_to_group("atoms")

	var workspace := get_tree().get_first_node_in_group("workspace")
	if workspace:
		workspace.register_atom(self)
		print("⚛ Atom added to workspace:", atom_symbol)

	Interaction.mode_changed.connect(_on_mode_changed)


func _exit_tree():
	var workspace := get_tree().get_first_node_in_group("workspace")
	if workspace:
		workspace.unregister_atom(self)
		print("⚛ Atom removed from workspace:", atom_symbol)

func _on_mode_changed(mode):
	if has_node("DragComponent"):
		$DragComponent.can_drag = (mode == Interaction.Mode.ELECTRON)

	print("⚛ Atom drag:", "ON" if mode == Interaction.Mode.ELECTRON else "OFF")

func _process(_delta):
	update_visual()


# ------------------------
# Electron management
# ------------------------
func can_accept_electron() -> bool:
	return valence_electrons < max_valence_electrons

func get_free_slot() -> Node2D:
	for slot in slots:
		if slot_map.values().has(slot):
			print("⛔ Slot occupied:", slot.name)
			continue

		print("✅ Free slot found:", slot.name)
		return slot

	print("❌ No free slot available")
	return null

func get_best_slot(from_global_pos: Vector2) -> Node2D:
	var best_slot: Node2D = null
	var best_dist := INF

	for slot in slots:
		if slot_map.values().has(slot):
			print("⛔ Skipping occupied slot:", slot.name)
			continue

		var d = slot.global_position.distance_to(from_global_pos)
		print("📏 Slot", slot.name, "distance:", d)

		if d < best_dist:
			best_dist = d
			best_slot = slot

	if best_slot:
		print("⭐ Best slot chosen:", best_slot.name)
	else:
		print("❌ No best slot found")

	return best_slot

func attach_electron(electron: Electron, slot: Node2D):
	if electron in electrons:
		return

	if slot_map.values().has(slot):
		print("❌ Tried to attach to occupied slot:", slot.name)
		return

	electrons.append(electron)
	slot_map[electron] = slot
	valence_electrons += 1

	print("🟢 Electron attached to", slot.name,
		"|", valence_electrons, "/", max_valence_electrons)

func detach_electron(electron: Electron):
	if electron in electrons:
		electrons.erase(electron)
		slot_map.erase(electron)
		valence_electrons -= 1

		print("🔵 Electron removed:", valence_electrons, "/", max_valence_electrons)

		# 🚨 STRONGER RULE: Break bonds if valence electrons < max
		if valence_electrons < max_valence_electrons:
			print("💥 Valence not full → breaking all bonds")
			break_all_bonds()

# ------------------------
# Bonding
# ------------------------


func has_full_valence() -> bool:
	return valence_electrons >= max_valence_electrons


func can_bond() -> bool:

	if bond_count >= max_bond_count:
		print("❌", atom_symbol, "bond limit reached")
		return false

	return true


func form_bond(other_atom: Atom) -> bool:
	if not can_bond():
		print("❌", atom_symbol, "cannot form more bonds!")
		return false
	if not other_atom.can_bond():
		print("❌", other_atom.atom_symbol, "cannot form more bonds!")
		return false

	# Register the bond
	bond_count += 1
	bonds.append(other_atom)

	other_atom.bond_count += 1
	other_atom.bonds.append(self)

	print("🔗 Bond formed:", atom_symbol, "<->", other_atom.atom_symbol)
	return true

func break_bond(other_atom: Atom):
	if other_atom in bonds:
		bonds.erase(other_atom)
		bond_count = max(bond_count - 1, 0)
	if self in other_atom.bonds:
		other_atom.bonds.erase(self)
		other_atom.bond_count = max(other_atom.bond_count - 1, 0)
	print("🔗 Bond broken:", atom_symbol, "<->", other_atom.atom_symbol)

func break_all_bonds():
	print("💥 Breaking ALL bonds for:", atom_symbol)

	# Duplicate so we don't modify while iterating
	for bonded_atom in bonds.duplicate():
		if is_instance_valid(bonded_atom):
			# 🔹 Force break bond visually via BondManager
			for electron in electrons:
				if BondManager.is_electron_bonded(electron):
					var other_electron = BondManager.electron_bonds[electron]
					if other_electron.attached_atom == bonded_atom:
						BondManager.break_bond(electron)

			break_bond(bonded_atom)

	bonds.clear()
	bond_count = 0 

func on_atom_tapped():
	if Interaction.current_mode == Interaction.Mode.ELECTRON:
		Interaction.set_mode(Interaction.Mode.BOND)
	else:
		Interaction.set_mode(Interaction.Mode.ELECTRON)

func update_visual():
	# Drag selection highlight (highest priority)
	if has_node("DragComponent") and $DragComponent.is_selected():
		modulate = Color.CORNFLOWER_BLUE
		return

	# Bond selection
	if selected_for_bond:
		modulate = Color.BLUE
		return

	# Bond mode
	if Interaction.current_mode == Interaction.Mode.BOND:
		modulate = Color.AQUAMARINE
		return

	# Full valence
	if has_full_valence():
		modulate = Color.WHITE
		return

	# Base
	modulate = Color.GRAY

func get_unique_bonded_atoms() -> Array:
	var unique := []

	for bonded in bonds:
		if bonded not in unique:
			unique.append(bonded)

	print("🧬 Unique bonded atoms for", atom_symbol, "→",
		unique.map(func(a): return a.atom_symbol))

	return unique
