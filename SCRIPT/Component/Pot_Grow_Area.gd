extends Area2D
class_name PotGrowArea

signal plant_added(plant_node)
signal plant_removed()

var current_plant: Node = null
var plant_picker_ref = null  # Optional, can be set by parent pot or garden

func _ready():
	input_event.connect(Callable(self, "_on_input_event"))
	print("🟩 PotGrowArea ready")

func _on_input_event(viewport, event, shape_idx):
	if event is InputEventScreenTouch and event.pressed:
		if current_plant == null:
			if plant_picker_ref:
				plant_picker_ref.open_for(self)
			else:
				print("📌 No plant picker assigned")
		else:
			if current_plant.has_method("harvest") and current_plant.harvest():
				current_plant.queue_free()
				current_plant = null
				emit_signal("plant_removed")
				print("🗑️ Plant removed from pot")

func add_plant(plant_node: Node):
	if current_plant != null:
		print("⚠️ Pot already has a plant")
		return

	add_child(plant_node)
	current_plant = plant_node
	emit_signal("plant_added", plant_node)
	print("🌿 Plant added to pot:", plant_node.name)
