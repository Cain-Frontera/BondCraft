#res://SCRIPT/Atoms_scripts/Electron_area_2d.gd
class_name DetachOnTap
extends Area2D


@onready var electron := get_parent() as Electron


func _ready():
	if electron == null:
		push_error("DetachOnTap must be a child of Electron")


func _input_event(_viewport, event, _shape_idx):
	if event is InputEventScreenTouch and event.pressed:
		print("🖱 Electron tapped (DetachOnTap)")

		if Interaction.current_mode == Interaction.Mode.BOND:
			BondManager.select_electron(electron)
			print("⛔ Detach blocked (BOND mode)")
			return
		else:
			if electron.attached_atom:
				print("🔓 Detaching electron")
				electron.detach_from_atom()
