#res://SCRIPT/Class/Plant_class.gd
extends Node2D
class_name Plant

@export var particles: CPUParticles2D

@export var pulse_speed: float = 6.0
@export var pulse_strength: float = 0.05

@export var sway_speed: float = 2.0
@export var sway_strength: float = 5.0
@export var plant_name: String
@export var compound_formula: String
@export var growth_time: float = 5.0
@export var sell_price: int = 10 # base price just incase i forgot to set in the inspector
@export var max_scale: float = 1.0
@export var start_scale: float = 0.2

@export var sprite: Sprite2D 
@export var timer: Timer 

var growth_progress: float = 0.0
var is_growing := false
var is_ready := false
var time_passed: float = 0.0

func _ready():
	add_to_group("plants")

	if particles:
		particles.emitting = false

	print("🌱 Plant ready:", plant_name)
	scale = Vector2.ONE * start_scale
	var speed_bonus = InventoryData.garden_upgrade_data["growth_speed_bonus"]
	timer.wait_time = max(0.5, growth_time - speed_bonus)
	timer.timeout.connect(_on_growth_finished)


func plant():
	print("🌿 Planting:", plant_name)
	is_growing = true
	timer.start()


func _process(delta):
	time_passed += delta

	if is_growing:
		growth_progress += delta
		var percent = clamp(growth_progress / growth_time, 0.0, 1.0)

		var current_scale = lerp(start_scale, max_scale, percent)
		scale = Vector2.ONE * current_scale

	elif is_ready:
		# Pulse when fully grown
		var pulse = sin(time_passed * pulse_speed) * pulse_strength
		scale = Vector2.ONE * (max_scale + pulse)


func _on_growth_finished():
	print("✨ Plant fully grown:", plant_name)

	is_growing = false
	is_ready = true

	if particles:
		particles.emitting = true

	timer.stop()

func update_growth_visual():

	print("🌱 Restoring plant growth:", plant_name)

	var percent = clamp(growth_progress / growth_time, 0.0, 1.0)

	if percent >= 1.0:
		is_growing = false
		is_ready = true
		scale = Vector2.ONE * max_scale

		if particles:
			particles.emitting = true
	else:
		is_growing = true
		is_ready = false
		scale = Vector2.ONE * lerp(start_scale, max_scale, percent)

		timer.wait_time = growth_time - growth_progress
		timer.start()

func harvest() -> bool:

	if not is_ready:
		print("⛔ Plant not ready")
		return false

	print("🌾 Harvesting:", plant_name)

	if not InventoryData.plant_inventory.has(plant_name):
		print("❌ Plant key missing in inventory:", plant_name)
		return false

	var amount_to_add = 1

	# Flat bonus
	var flat_bonus = InventoryData.garden_upgrade_data.get("flat_harvest_bonus", 0)
	amount_to_add += flat_bonus
	print("🌾 Flat bonus:", flat_bonus)

	# Chance bonus
	var chance = InventoryData.garden_upgrade_data.get("extra_harvest_chance", 0.0)
	if randf() < chance:
		amount_to_add += 1
		print("✨ Chance bonus triggered!")

	print("📦 Final harvest amount:", amount_to_add)

	InventoryData.plant_inventory[plant_name] += amount_to_add
	print("📦 Inventory now:", InventoryData.plant_inventory[plant_name])

	# Return compound if upgrade enabled
	if InventoryData.garden_upgrade_data.get("return_compound_on_harvest", false):
		if InventoryData.inventory_data_item.has(compound_formula):
			InventoryData.inventory_data_item[compound_formula] += amount_to_add
			print("🧪 Compound returned:", compound_formula, "x", amount_to_add)

	queue_free()
	return true
