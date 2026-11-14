#res://SCRIPT/Class/Electron_Class.gd
class_name Electron
extends Node2D

signal detached

static var NEXT_ID := 0
var electron_id := -1



const COLOR_ACTIVE := Color.RED
const COLOR_DIM := Color.GRAY
const COLOR_NORMAL := Color.WHITE

var pulse_tween: Tween
var attached_atom: Atom = null
var start_position: Vector2

@export var orbital_offset := 18.0
@export var buy_price : int = 1

func _ready():
	electron_id = NEXT_ID
	NEXT_ID += 1

	print("⚡ Electron created with ID:", electron_id)

	start_position = global_position
	Interaction.mode_changed.connect(_on_mode_changed)

	# 🔥 Register to workspace
	var workspace = get_tree().get_first_node_in_group("workspace")
	if workspace:
		workspace.register_electron(self)
		print("⚡ Electron registered to workspace")
	else:
		print("❌ Workspace not found")
	

func _exit_tree():
	var workspace = get_tree().get_first_node_in_group("workspace")
	if workspace:
		workspace.unregister_electron(self)
		print("⚡ Electron unregistered from workspace")

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventScreenTouch and event.pressed:
		if Interaction.current_mode == Interaction.Mode.BOND:
			BondManager.select_electron(self)
			return

		if Interaction.current_mode == Interaction.Mode.ELECTRON and attached_atom != null:
			detach_from_atom()

func _on_mode_changed(mode):
	if has_node("DragComponent"):
		$DragComponent.can_drag = (mode == Interaction.Mode.ELECTRON)

	print("🔁 Electron drag:", "ON" if mode == Interaction.Mode.ELECTRON else "OFF")

func update_visual():
	# Drag selection highlight
	if has_node("DragComponent") and $DragComponent.is_selected():
		modulate = Color.CYAN
		stop_pulse()
		return

	# Bond selection
	if BondManager.is_selected(self):
		modulate = Color.GREEN
		stop_pulse()
		return

	# Bond mode
	if Interaction.current_mode == Interaction.Mode.BOND:
		if attached_atom == null:
			modulate = Color.AQUA
		else:
			modulate = Color.AQUAMARINE
		stop_pulse()
		return

	# Electron mode
	if attached_atom != null:
		modulate = Color.WHITE
		stop_pulse()
	else:
		modulate = Color.GRAY
		start_pulse()

func _on_area_2d_area_entered(area: Area2D) -> void:
	if attached_atom != null:
		return

	var atom := area.get_parent()
	while atom and not (atom is Atom):
		atom = atom.get_parent()

	if atom == null:
		print("❌ Not an atom")
		return

	print("✅ Atom detected:", atom.atom_symbol)
	print("Electrons:", atom.electrons.size(), "/", atom.max_valence_electrons)

	if atom.can_accept_electron():
		print("🟢 Accepting electron")
		attach_to_atom(atom)
	else:
		print("🔴 Rejecting electron")
		reject()

func reject() -> void:
	pass
	#global_position = start_position
	# this is disabled since its annoying

func detach_from_atom():

	if attached_atom == null:
		return

	print("⚡ Detaching electron:", electron_id)

	# 💥 If this electron has a bond → break it
	if BondManager.is_electron_bonded(self):
		print("💣 Electron had bond → breaking")
		BondManager.break_bond(self)

	emit_signal("detached")

	var world_pos := global_position
	attached_atom.detach_electron(self)

	reparent(get_tree().current_scene)
	global_position = world_pos
	attached_atom = null

	if has_node("DragComponent"):
		$DragComponent.enable_drag()

# ------------------------
# Attach
# ------------------------
func attach_to_atom(atom: Atom):
	if attached_atom != null or not atom.can_accept_electron():
		return

	var slot := atom.get_best_slot(global_position)
	if slot == null:
		return

	print("➡ Attaching to slot:", slot.name)

	attached_atom = atom
	atom.attach_electron(self, slot)

	call_deferred("_attach_to_atom_deferred", atom, slot)

# This runs safely after the physics callback
func _attach_to_atom_deferred(atom: Atom, slot: Node2D):
	print("🔗 Reparenting electron to slot:", slot.name)

	reparent(slot)

	# Push electron outward from atom center
	var outward_dir := slot.position.normalized()
	if outward_dir == Vector2.ZERO:
		outward_dir = Vector2.UP

	position = outward_dir * orbital_offset


	if has_node("DragComponent"):
		var drag := $DragComponent
		drag.force_deselect_and_disable()   # 👈 HERE

	var tween = create_tween()
	tween.tween_property(
		self,
		"position",
		position,
		0.1
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)



func attach_to_specific_slot(atom: Atom, slot_index: int):
	if slot_index >= atom.slots.size():
		return

	var slot := atom.slots[slot_index]
	if slot in atom.slot_map.values():
		print("❌ Slot occupied!")
		return

	attached_atom = atom
	atom.attach_electron(self, slot)
	reparent(atom)
	position = slot.position

	if has_node("DragComponent"):
		$DragComponent.can_drag = false
	if has_node("Area2D"):
		$Area2D.call_deferred("set_monitoring", false)
		$Area2D.call_deferred("set_monitorable", false)

func _process(_delta):
	update_visual()

func start_pulse():
	if pulse_tween:
		return

	pulse_tween = create_tween()
	pulse_tween.set_loops()
	pulse_tween.tween_property(self, "scale", Vector2.ONE * 1.15, 0.4)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse_tween.tween_property(self, "scale", Vector2.ONE, 0.4)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func stop_pulse():
	if pulse_tween:
		pulse_tween.kill()
		pulse_tween = null
	scale = Vector2.ONE
