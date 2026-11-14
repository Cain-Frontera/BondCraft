# res://SCRIPT/Shop/shop.gd
extends Node2D

@export var customer_scenes : Array[PackedScene] # MULTIPLE TYPES
@export var customer_weights : Array[int] = []


@export var name_data := [
	{"name": "George", "weight": 60},
	{"name": "Liam", "weight": 40},
	{"name": "Olivia", "weight": 30},
	{"name": "Zara", "weight": 15},
	{"name": "Cain", "weight": 5}
]

@onready var spawn_point = $CostumerSpawnPoint
@onready var customer_point = $CostumerPoint
@onready var end_point = $CostumerEndPoint

@onready var request_panel = $CanvasLayer/RequestPanel
@onready var name_label = $CanvasLayer/RequestPanel/ScrollContainer/VBoxContainer/NameLabel
@onready var request_label = $CanvasLayer/RequestPanel/ScrollContainer/VBoxContainer/RequestLabel
@onready var progress_bar = $CanvasLayer/RequestPanel/ScrollContainer/VBoxContainer/ProgressBar

@onready var stock_label = $CanvasLayer/StockPanel/ScrollContainer/Label

var plant_price_cache : Dictionary = {}
var shop_open : bool = true
var current_customer : Costumer = null

func _ready():
	print("🛒 Shop ready")

	_load_plant_prices()

	request_panel.visible = false
	_spawn_customer()
	_update_stock_label()



func _get_weighted_name() -> String:
	var total_weight := 0
	
	for entry in name_data:
		total_weight += entry["weight"]
	
	var random_value := randi() % total_weight
	print("🎲 Name roll:", random_value)
	
	var cumulative := 0
	
	for entry in name_data:
		cumulative += entry["weight"]
		if random_value < cumulative:
			print("⭐ Name chosen:", entry["name"])
			return entry["name"]
	
	print("⚠ Fallback name used")
	return "Customer"

func _spawn_customer():
	if !shop_open:
		print("🚫 Shop closed, no spawn")
		return

	if customer_scenes.is_empty():
		print("❌ No customer scenes assigned")
		return
	
		# --- Weighted random selection ---
	if customer_weights.size() != customer_scenes.size():
		print("❌ Weights and scenes size mismatch!")
		return

	var total_weight := 0
	for w in customer_weights:
		total_weight += w

	var random_value := randi() % total_weight
	print("🎲 Random value:", random_value)

	var cumulative := 0
	var chosen_index := 0

	for i in customer_weights.size():
		cumulative += customer_weights[i]
		if random_value < cumulative:
			chosen_index = i
			break

	print("⭐ Chosen index:", chosen_index)

	var random_scene = customer_scenes[chosen_index]
	current_customer = random_scene.instantiate()
	add_child(current_customer)
	
	current_customer.request_panel_ref = request_panel
	current_customer.global_position = spawn_point.global_position
	current_customer.target_position = customer_point.global_position
	current_customer.end_position = end_point.global_position
	
	# assign random name
	current_customer.customer_name = _get_weighted_name()
	
	# assign UI labels
	current_customer.name_label = name_label
	current_customer.request_label = request_label
	current_customer.progress_bar = progress_bar
	
	# 🔹 Force UI update now that labels exist
	current_customer._update_ui()
	
	current_customer.customer_finished.connect(_on_customer_finished)
	
	print("👤 Customer spawned:", current_customer.customer_name)


func _on_customer_finished():
	print("🔁 Customer finished, spawning next")
	_update_stock_label()
	_spawn_customer()


func _load_plant_prices():

	print("🌱 Loading plant prices...")

	var dir = DirAccess.open("res://SCENE/Plant") # ✅ FIXED PATH
	if dir == null:
		print("❌ Could not open plant directory")
		return

	dir.list_dir_begin()
	var file_name = dir.get_next()

	while file_name != "":

		if file_name.ends_with(".tscn"):

			var path = "res://SCENE/Plant/" + file_name
			print("📂 Loading scene:", path)

			var scene = load(path)
			if scene == null:
				print("❌ Failed to load:", path)
			else:
				var instance = scene.instantiate()

				print("🌿 Found plant:", instance.plant_name)
				print("💲 Sell price:", instance.sell_price)

				plant_price_cache[instance.plant_name] = instance.sell_price

				instance.queue_free()

		file_name = dir.get_next()

	dir.list_dir_end()

	print("🌱 Total cached plants:", plant_price_cache.size())


func _update_stock_label():

	print("📦 Updating stock label (no prices)...")

	var text := "STOCK:\n"

	for key in InventoryData.plant_inventory.keys():

		var amount = InventoryData.plant_inventory[key]

		if amount <= 0:
			continue

		print("🌿 Stock item:", key, "Amount:", amount)

		# ✅ No price display anymore
		text += "%s: %d\n" % [key, amount]

	stock_label.text = text

func _on_close_shop_button_pressed():
	shop_open = !shop_open
	
	print("🔒 Shop open state:", shop_open)
	
	if shop_open:
		print("🟢 Shop OPENED")
		$CanvasLayer/CloseShopButton.text = "Close Shop"
		_spawn_customer()
	else:
		print("🔴 Shop CLOSED")
		$CanvasLayer/CloseShopButton.text = "Open Shop"
	
	if !shop_open:
		if current_customer:
			print("🚶 Forcing customer to leave")
			current_customer._start_leaving()
