# res://SCRIPT/Class/customer.gd
extends Node2D
class_name Costumer

signal customer_finished

enum Rarity { COMMON, UNCOMMON, RARE, LEGENDARY }

@export var rarity : Rarity = Rarity.COMMON

var request_panel_ref: Control  # reference to the panel
@export var customer_name : String = "Customer"
@export var wait_time : float = 10.0
@export var buy_delay : float = 1.0 # minimum delay before auto-buy

var time_left : float = 0.0
var buy_timer : float = 0.0
var request : Dictionary = {}

var walk_speed := 100.0
var bob_time := 0.0

var target_position : Vector2
var end_position : Vector2

enum State { WALK_IN, WAITING, WALK_OUT }
var state : State = State.WALK_IN

# UI references
var name_label : Label
var request_label : Label
var progress_bar : ProgressBar

func _ready():
	_apply_rarity_modifiers()
	time_left = wait_time
	buy_timer = 0.0
	_generate_request()
	print("🧾 Request:", request)

func _process(delta):
	match state:
		State.WALK_IN:
			_move_to(target_position, delta, State.WAITING)
		
		State.WAITING:
			_handle_waiting(delta)
		
		State.WALK_OUT:
			_move_to(end_position, delta, null)


func _apply_rarity_modifiers():
	print("🎖 Applying rarity:", rarity)
	
	match rarity:
		Rarity.COMMON:
			wait_time = 10.0
		
		Rarity.UNCOMMON:
			wait_time = 12.0
		
		Rarity.RARE:
			wait_time = 15.0
		
		Rarity.LEGENDARY:
			wait_time = 20.0

func _move_to(destination: Vector2, delta: float, next_state):
	var direction = (destination - global_position).normalized()
	global_position += direction * walk_speed * delta
	
	bob_time += delta * 8.0
	position.y += sin(bob_time) * 1.5
	
	if global_position.distance_to(destination) < 5.0:
		global_position = destination
		
		if next_state == State.WAITING:
			state = next_state
			print("🧍 Customer state:", state)
			if request_panel_ref:
				request_panel_ref.visible = true  # show panel when waiting

func _handle_waiting(delta):
	time_left -= delta
	buy_timer += delta
	
	if progress_bar:
		progress_bar.value = (time_left / wait_time) * 100.0
	
	# Only auto-buy after buy_delay
	if buy_timer >= buy_delay:
		_try_auto_buy()
	
	if time_left <= 0:
		print("⏰ Timeout, walking out")
		_start_leaving()

func _generate_request():
	request.clear()
	var available_plants := []
	for key in InventoryData.plant_inventory.keys():
		if InventoryData.plant_inventory[key] > 0:
			available_plants.append(key)
	if available_plants.is_empty():
		print("❌ No plants available")
		return
	
	var max_items := 1

	match rarity:
		Rarity.COMMON:
			max_items = 1
		Rarity.UNCOMMON:
			max_items = 2
		Rarity.RARE:
			max_items = 3
		Rarity.LEGENDARY:
			max_items = 4

	var item_count = min(max_items, available_plants.size())

	for i in item_count:
		var plant = available_plants[randi() % available_plants.size()]
		var quantity = randi() % 1 + 1
		request[plant] = quantity
	
	_update_ui()

func _update_ui():
	if name_label:
		name_label.text = customer_name

		match rarity:
			Rarity.COMMON:
				name_label.modulate = Color.WHITE
			Rarity.UNCOMMON:
				name_label.modulate = Color(0.4, 0.8, 1.0)
			Rarity.RARE:
				name_label.modulate = Color(0.8, 0.4, 1.0)
			Rarity.LEGENDARY:
				name_label.modulate = Color(1.0, 0.8, 0.2)
	
	if request_label:
		var text := ""
		for key in request.keys():
			text += "%s x%d\n" % [key, request[key]]
		request_label.text = text

func _get_rarity_multiplier() -> float:
	match rarity:
		Rarity.COMMON:
			return 1.0
		Rarity.UNCOMMON:
			return 1.25
		Rarity.RARE:
			return 1.75
		Rarity.LEGENDARY:
			return 3.0
	
	return 1.0

func _try_auto_buy():
	if request.is_empty():
		return
	
	var fulfilled := true
	var total_earned := 0
	
	for key in request.keys():
		var needed = request[key]
		var available = InventoryData.plant_inventory.get(key, 0)
		
		if available >= needed:
			InventoryData.plant_inventory[key] -= needed
			print("💰 Sold:", key, "x", needed)
			
			# 🔥 Get price from Plant class
			var price := _get_plant_price(key)
			total_earned += price * needed
			
		else:
			fulfilled = false
	
	if fulfilled:
		var multiplier := _get_rarity_multiplier()
		var final_amount := int(total_earned * multiplier)
		
		print("💎 Base earned:", total_earned)
		print("🎖 Multiplier:", multiplier)
		print("💵 Final earned:", final_amount)
		
		InventoryData.add_money(final_amount)
		
		print("✅ Customer satisfied")
		_start_leaving()

func _start_leaving():
	state = State.WALK_OUT
	if request_panel_ref:
		request_panel_ref.visible = false  # hide panel when leaving
	emit_signal("customer_finished")


func _get_plant_price(plant_name: String) -> int:
	for plant in get_tree().get_nodes_in_group("plants"):
		if plant.plant_name == plant_name:
			print("🌱 Found plant price:", plant.sell_price)
			return plant.sell_price
	
	print("⚠ Price not found for:", plant_name)
	return 10
