#res://SCRIPT/UI/spawn_atom_button.gd
extends Button

@export var atom_picker: Control
@export var spawn_point: Marker2D

func _ready():
	atom_picker.atom_selected.connect(_on_atom_selected)
	print("🧪 SpawnAtomButton ready")

func _pressed():
	print("🧪 Open Atom Picker")
	atom_picker.show()

func _on_atom_selected(symbol: String):
	print("🧪 Atom selected from picker:", symbol)

	if spawn_point == null:
		print("❌ SpawnPoint not assigned")
		return

	var workspace = get_tree().get_first_node_in_group("workspace")
	if workspace == null:
		print("❌ WorkspaceManager not found")
		return

	workspace.spawn_atom(symbol, spawn_point.global_position)
