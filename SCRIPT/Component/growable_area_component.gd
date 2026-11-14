#res://SCRIPT/Component/growable_area_component.gd
extends Area2D
class_name GrowArea

@onready var plant_picker = get_node("/root/Garden/UI/PlantPicker")

var current_plant: Plant = null


func _ready():
	print("🟩 GrowArea ready")

	if plant_picker == null:
		push_error("❌ PlantPicker not found")
	else:
		plant_picker.plant_selected.connect(_on_plant_selected)
		print("📡 Connected to PlantPicker")


func _input_event(viewport, event, shape_idx):
	if event is InputEventScreenTouch and event.pressed:

		print("🖱️ GrowArea tapped")

		# EMPTY → PLANT
		if current_plant == null:
			print("🌱 Opening plant picker")
			plant_picker.open_for(self)

		# HAS PLANT → HARVEST
		else:
			print("🌿 Attempting harvest")

			if current_plant.harvest():
				# Add harvested plant to inventory
				var plant_name = current_plant.name  # Assumes the plant scene is named "H2O Plant", "CO2 Plant", etc.
				if InventoryData.plant_inventory.has(plant_name):
					InventoryData.plant_inventory[plant_name] += 1
					print("📦 Added to plant inventory:", plant_name, "Total:", InventoryData.plant_inventory[plant_name])
				else:
					print("⚠️ Unknown plant name:", plant_name)

				print("🗑️ Clearing grow area")
				current_plant.queue_free()
				current_plant = null


func _on_plant_selected(scene: PackedScene, target_area):

	print("📩 plant_selected signal received")

	if target_area != self:
		print("🚫 Not this grow area")
		return

	if current_plant != null:
		print("⚠️ Already occupied")
		return

	var new_plant = scene.instantiate()

	add_child(new_plant)

	current_plant = new_plant

	print("🌿 Plant instantiated:", new_plant.name)

	new_plant.plant()
