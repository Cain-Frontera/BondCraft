#res://SCRIPT/Garden/Garden.gd
extends Node2D

const MAX_GRID_SIZE := 7

@export var base_rows := 3
@export var base_columns := 3

@export var grow_area_scene: PackedScene	
@export var grid_offset := Vector2.ZERO

@export var auto_fit_screen := true
@export var spacing_margin := 0.95 # 95% of screen used (prevents touching edges)

@onready var camera : Camera2D = $Camera2D
@onready var grow_area_container := $GrowAreas


var tile_spacing := 80

# -----------------------
# ZOOM + PAN SETTINGS
# -----------------------
var min_zoom := 1.0
var max_zoom := 2.0
var zoom_speed := 0.1

var is_dragging := false
var last_drag_position := Vector2.ZERO

var pinch_distance := 0.0

var active_touches := {}


func _ready():
	SceneTransition.fade_out()
	print("🌿 Garden ready")

	set_process_input(true)

	if auto_fit_screen:
		_calculate_spacing()

	_generate_grid()

func get_total_rows():
	var size = base_rows + InventoryData.garden_upgrade_data["extra_pots"]
	return clamp(size, base_rows, MAX_GRID_SIZE)

func get_total_columns():
	var size = base_columns + InventoryData.garden_upgrade_data["extra_pots"]
	return clamp(size, base_columns, MAX_GRID_SIZE)

func _calculate_spacing():

	var screen_size = get_viewport_rect().size

	print("📱 Screen size:", screen_size)

	var spacing_x = screen_size.x / get_total_columns()
	var spacing_y = screen_size.y / get_total_rows()

	tile_spacing = min(spacing_x, spacing_y) * spacing_margin

	print("📏 Auto tile spacing:", tile_spacing)


func _generate_grid():

	if grow_area_scene == null:
		push_error("❌ GrowArea scene not assigned")
		return

	print("🧱 Generating garden grid:", get_total_rows(), "x", get_total_columns())

	# Clear old
	for child in grow_area_container.get_children():
		child.queue_free()

	var total_width = (get_total_columns() - 1) * tile_spacing
	var total_height = (get_total_rows() - 1) * tile_spacing

	var offset_x = total_width / 2.0
	var offset_y = total_height / 2.0

	print("📐 Total width:", total_width)
	print("📐 Total height:", total_height)

	for y in range(get_total_rows()):
		for x in range(get_total_columns()):

			var area = grow_area_scene.instantiate()
			grow_area_container.add_child(area)

			var pos_x = x * tile_spacing - offset_x
			var pos_y = y * tile_spacing - offset_y

			area.position = Vector2(pos_x, pos_y) + grid_offset

			print("🟩 GrowArea created at:", area.position)

func refresh_garden():

	print("🔄 Refreshing garden grid")

	if auto_fit_screen:
		_calculate_spacing()

	_generate_grid()


func _input(event):

	# -----------------------
	# TOUCH START / END
	# -----------------------
	if event is InputEventScreenTouch:

		if event.pressed:
			active_touches[event.index] = event.position
			print("👆 Touch started:", event.index)
		else:
			active_touches.erase(event.index)
			print("✋ Touch ended:", event.index)

		# Reset pinch when fingers change
		if active_touches.size() < 2:
			pinch_distance = 0.0
			is_dragging = false


	# -----------------------
	# TOUCH MOVE
	# -----------------------
	if event is InputEventScreenDrag:

		active_touches[event.index] = event.position

		# ---------- ONE FINGER DRAG ----------
		if active_touches.size() == 1:

			is_dragging = true
			camera.position -= event.relative * camera.zoom
			print("📦 Camera moved:", camera.position)


		# ---------- TWO FINGER PINCH ----------
		elif active_touches.size() == 2:

			var positions = active_touches.values()

			var distance = positions[0].distance_to(positions[1])

			if pinch_distance == 0.0:
				pinch_distance = distance
				return

			var difference = distance - pinch_distance
			pinch_distance = distance

			var zoom_change = difference * 0.005
			var new_zoom = camera.zoom.x + zoom_change

			new_zoom = clamp(new_zoom, min_zoom, max_zoom)

			camera.zoom = Vector2(new_zoom, new_zoom)

			print("🔎 Zoom level:", new_zoom)
