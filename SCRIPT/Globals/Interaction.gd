#res://SCRIPT/Global/Interaction.gd
extends Node

enum Mode {
	ELECTRON,
	BOND
}

var current_mode := Mode.ELECTRON

signal mode_changed(new_mode)

func _process(_delta):
	if Input.is_action_just_pressed("Change_mode"):
		if current_mode == Mode.ELECTRON:
			set_mode(Mode.BOND)
		else:
			set_mode(Mode.ELECTRON)

	# 🧪 TEMP: validate compound with a key
	if Input.is_action_just_pressed("ui_accept"):
		print("🧪 VALIDATE BUTTON PRESSED")

		var atoms := get_tree().get_nodes_in_group("atoms")
		print("🔎 Atoms found:", atoms.size())

		Compound_Validation_Manager.validate_compound(atoms)


func set_mode(mode: Mode):
	if current_mode == mode:
		return

	current_mode = mode

	# 🔒 Kill all dragging when entering bond mode
	if mode == Mode.BOND:
		DragComponent.force_clear_all()

	# 🔁 Also clear bond selection when leaving bond mode
	if mode == Mode.ELECTRON:
		BondManager.clear_selection()

	print("🔀 MODE CHANGED TO:",
		"ELECTRON" if mode == Mode.ELECTRON else "BOND")

	emit_signal("mode_changed", mode)
