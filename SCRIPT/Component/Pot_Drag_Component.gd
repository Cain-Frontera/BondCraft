#res://SCRIPT/Component/Pot_Drag_Component.gd
extends Area2D
class_name PotDragComponent

# ───────────── GLOBAL SELECTION ─────────────
static var current_selected: PotDragComponent = null

@export var target: Node2D

@export var follow_speed := 18.0
@export var stop_distance := 6.0
@export var max_speed := 600.0

var can_drag := true
var selected := false
var finger_down := false
var finger_pos := Vector2.ZERO

func _ready():
	if target == null:
		target = get_parent() as Node2D
	print("🪴 PotDragComponent ready for:", target.name)

	input_event.connect(_on_area_input) # connect self's input_event

# ─────────────────────────────
# GLOBAL INPUT (finger anywhere)
# ─────────────────────────────
func _input(event):
	var garden := get_tree().get_first_node_in_group("garden")
	if not garden or garden.current_mode != garden.GameMode.DECOR:
		return

	if not selected or not can_drag:
		return

	if event is InputEventScreenTouch:
		finger_down = event.pressed
		if finger_down:
			finger_pos = event.position
		else:
			deselect()
	elif event is InputEventScreenDrag and finger_down:
		finger_pos = event.position

func _process(delta):
	if not selected or not finger_down:
		return

	var dir := finger_pos - target.global_position
	var dist := dir.length()
	if dist < stop_distance:
		return

	dir = dir.normalized()
	var speed = min(dist * follow_speed, max_speed)
	target.global_position += dir * speed * delta

# ─────────────────────────────
# SELECTION (TOUCH ONLY)
# ─────────────────────────────
func _on_area_input(_viewport, event, _shape_idx):
	if not can_drag:
		return

	if event is InputEventScreenTouch and event.pressed:
		if current_selected and current_selected != self:
			current_selected.deselect()
		select()
		finger_down = true
		finger_pos = event.position

func select():
	selected = true
	current_selected = self
	print("🟢 Pot drag selected:", target.name)

func deselect():
	if not selected:
		return
	selected = false
	finger_down = false
	if current_selected == self:
		current_selected = null
	print("🔴 Pot drag released:", target.name)

func force_deselect_and_disable():
	deselect()
	can_drag = false

func enable_drag():
	can_drag = true

func is_selected() -> bool:
	return selected

static func force_clear_all():
	if current_selected:
		current_selected.deselect()
