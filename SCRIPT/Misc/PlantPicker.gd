#res://SCRIPT/Misc/PlantPicker.gd
extends Control

signal plant_selected(plant_scene: PackedScene, target_area: GrowArea)

# Export scenes
@export var h2o_scene: PackedScene
@export var co2_scene: PackedScene
@export var ch4_scene: PackedScene
@export var h2o2_scene: PackedScene
@export var h2_scene: PackedScene
@export var nah_scene: PackedScene
@export var nh3_scene: PackedScene
@export var ch3oh_scene: PackedScene
@export var ch2o_scene: PackedScene
@export var c3h8_scene: PackedScene
@export var c2h5oh_scene: PackedScene
@export var c2h6_scene: PackedScene

@onready var cancel_btn = $MarginContainer/VBoxContainer/Cancel
@onready var container = $MarginContainer/VBoxContainer/ScrollContainer/PlantContainer

var current_area: GrowArea = null
var plant_scenes := {}
var plant_buttons := {}

func _ready():
	hide()
	print("🌱 PlantPicker ready")

	if container == null:
		push_error("❌ PlantContainer not found! Check node path")
		return

	_build_scene_map()
	_generate_buttons()

	# Connect cancel
	if cancel_btn != null:
		cancel_btn.pressed.connect(_on_cancel_pressed)
	else:
		print("❌ Cancel button not found")


# -------------------------------------------------
# Build dictionary automatically from exports
# -------------------------------------------------
func _build_scene_map():
	plant_scenes = {
		"H2O": h2o_scene,
		"CO2": co2_scene,
		"CH4": ch4_scene,
		"H2O2": h2o2_scene,
		"H2": h2_scene,
		"NaH": nah_scene,
		"NH3": nh3_scene,
		"CH3OH": ch3oh_scene,
		"CH2O": ch2o_scene,
		"C3H8": c3h8_scene,
		"C2H5OH": c2h5oh_scene,
		"C2H6": c2h6_scene
	}


# -------------------------------------------------
# Generate buttons automatically
# -------------------------------------------------
func _generate_buttons():
	print("🚀 Generating buttons...")

	# Clear old buttons
	for child in container.get_children():
		child.queue_free()
	plant_buttons.clear()

	for formula in plant_scenes.keys():
		if plant_scenes[formula] == null:
			print("⚠️ Scene not assigned for", formula)
			continue

		var btn = Button.new()
		btn.name = formula
		btn.text = formula
		btn.custom_minimum_size = Vector2(106, 25)

		# Correct signal binding with a closure
		btn.pressed.connect(func(f=formula):
			_on_plant_pressed(f)
		)

		container.add_child(btn)
		plant_buttons[formula] = btn

	print("✅ Total buttons generated:", container.get_child_count())


# -------------------------------------------------
# Update button states
# -------------------------------------------------
func _update_buttons():
	print("🔄 Rebuilding plant list...")

	# Clear existing
	for child in container.get_children():
		child.queue_free()
	plant_buttons.clear()

	for formula in plant_scenes.keys():
		var count = InventoryData.inventory_data_item.get(formula, 0)
		if count <= 0:
			continue

		var scene = plant_scenes.get(formula)
		if scene == null:
			continue

		var btn = Button.new()
		btn.name = formula
		btn.text = "%s: %d" % [formula, count]
		btn.custom_minimum_size = Vector2(106, 25)

		btn.pressed.connect(func(f=formula):
			_on_plant_pressed(f)
		)

		container.add_child(btn)
		plant_buttons[formula] = btn
		print("🌱 Added button:", formula)


# -------------------------------------------------
# Plant logic
# -------------------------------------------------
func _on_plant_pressed(formula: String):
	if current_area == null:
		print("❌ No target grow area")
		return

	if InventoryData.inventory_data_item.get(formula, 0) <= 0:
		print("❌ Not enough", formula)
		return

	var scene: PackedScene = plant_scenes.get(formula)
	if scene == null:
		print("❌ Scene not assigned for", formula)
		return

	# Consume compound
	InventoryData.inventory_data_item[formula] -= 1
	print("📦 Consumed", formula)

	emit_signal("plant_selected", scene, current_area)

	current_area = null
	hide()


func open_for(area: GrowArea):
	current_area = area
	
	_update_buttons() # 🔥 refresh visibility before showing
	
	show()
	print("🌿 Picker opened for:", area)


func _on_cancel_pressed():
	current_area = null
	hide()
	print("❌ Planting canceled")
