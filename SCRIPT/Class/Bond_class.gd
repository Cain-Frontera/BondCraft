#res://SCRIPT/Class/Bond_class.gd
class_name Bond
extends Node2D

var electron_a: Electron
var electron_b: Electron
var atom_a: Atom
var atom_b: Atom

var broken := false

@onready var line: Line2D = $Line2D

func setup(a: Electron, b: Electron):
	electron_a = a
	electron_b = b
	atom_a = a.attached_atom
	atom_b = b.attached_atom


func _ready():
	line.width = 2
	line.default_color = Color.WHITE

	line.clear_points()
	line.add_point(electron_a.global_position)
	line.add_point(electron_b.global_position)


func _process(_delta):
	if broken:
		return

	if not is_instance_valid(electron_a) or not is_instance_valid(electron_b):
		break_bond()
		return

	if electron_a.attached_atom == null or electron_b.attached_atom == null:
		break_bond()
		return

	line.set_point_position(0, electron_a.global_position)
	line.set_point_position(1, electron_b.global_position)


func break_bond():
	if broken:
		return
	broken = true

	print("💥 Bond broken")

	if is_instance_valid(atom_a) and is_instance_valid(atom_b):
		atom_a.break_bond(atom_b)

	queue_free()
