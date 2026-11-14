#res://SCRIPT/UI/UI.gd
extends CanvasLayer

@onready var admin_panel : Panel = $AdminPanel
@onready var command_line : LineEdit = $AdminPanel/MarginContainer/ScrollContainer/Itembuttons/CommandLine
@onready var confirm_command_button : Button = $AdminPanel/MarginContainer/ScrollContainer/Itembuttons/ConfirmCommandButton

@onready var reset_panel : Panel = $ResetPanel
@onready var name_edit = $PlayerProfile/MarginContainer/ScrollContainer/VBoxContainer/PlayerNameEdit
@onready var money_label = $PlayerProfile/MarginContainer/ScrollContainer/VBoxContainer/MoneyLabel
@onready var level_label = $PlayerProfile/MarginContainer/ScrollContainer/VBoxContainer/LevelLabel
@onready var exp_bar = $PlayerProfile/MarginContainer/ScrollContainer/VBoxContainer/ExpBar

# Inventory containers
@onready var plant_container = $Inventory/Plant/ScrollContainer/VBoxContainer
@onready var atom_container = $Inventory/Atom/ScrollContainer/VBoxContainer
@onready var compound_container = $Inventory/Compound/ScrollContainer/VBoxContainer

# Shop containers
@onready var garden_upgrade_container = $Shop/Garden/ScrollContainer/VBoxContainer
@onready var atom_shop_container = $Shop/Atom/ScrollContainer/VBoxContainer
@export var atom_scenes : Array[PackedScene]
@export var electron_scene : PackedScene

# Level Up Panel
@onready var level_up_notification_panel : Panel = $LevelUpNotificationPanel
@onready var level_up_label : Label = $LevelUpNotificationPanel/MarginContainer/VBoxContainer/ScrollContainer/Label
@onready var close_level_up_panel_button : Button = $LevelUpNotificationPanel/MarginContainer/VBoxContainer/CloseButton

# tutorial panel 
@onready var tutorial_panel : Panel = $TutorialPanel
@onready var tutorial_label : Label = $TutorialPanel/MarginContainer/ScrollContainer/tutorialLabel
@onready var next_btn : Button = $TutorialPanel/HBoxContainer/NextButton
@onready var previous_btn : Button = $TutorialPanel/HBoxContainer/PreviousButton


# Updated tutorial data
var tutorial_data : Array = [

	{
		"message": "Welcome to BondCraft!",
		"action": "NONE"
	},

	{
		"message": "This is your inventory.\nPress I to open it anytime.",
		"action": "OPEN_INVENTORY"
	},

	{
		"message": "This is the Shop.\nYou can buy atoms here first.",
		"action": "OPEN_ATOM_SHOP"
	},

	{
		"message": "Now buy electrons separately from the Shop.",
		"action": "OPEN_ELECTRON_SHOP"
	},

	{
		"message": "Go to the Chemistry Workshop \nto create molecules.",
		"action": "GO_WORKSHOP"
	},

	{
		"message": "Now, press the Spawn Atom \nbutton and pick an atom to spawn into the workspace.",
		"action": "SPAWN_ATOM"
	},

	{
		"message": "Attach electrons to atoms \nto fill their valence shell.",
		"action": "NONE"
	},

	{
		"message": "Press ths Bonding Button to \nBond atoms together to \nform compounds like H2O. \nYou can bond by clicking an electron and \nclicking another electron, a line should appear ",
		"action": "NONE"
	},

	{
		"message": "Press the Validate compound \nbutton to see if you did it right",
		"action": "NONE"
	},

	{
		"message": "Then plant compounds in \nthe Garden to grow plants.",
		"action": "GO_GARDEN"
	},

	{
		"message": "Harvest and sell them for money!",
		"action": "NONE"
	},

	{
		"message": "Good luck, scientist!",
		"action": "END"
	}
]

func _handle_tutorial_step():
	var index = InventoryData.tutorial_step_index
	if index >= tutorial_data.size():
		return

	var action = tutorial_data[index]["action"]
	print("🧭 Tutorial action:", action)

	match action:
		"NONE":
			pass

		"OPEN_INVENTORY":
			inventory_is_open = true
			shop_is_open = false
			move_to_is_open = false
			$Inventory.visible = true
			$PlayerProfile.visible = true
			$Shop.visible = false
			move_to_container.visible = false
			print("📦 Inventory opened")

		"SPAWN_ATOM":
			print("🧪 Tutorial: Press the Spawn Atom button and select an atom")
			
			
		"OPEN_ATOM_SHOP":
			shop_is_open = true
			inventory_is_open = false
			move_to_is_open = false
			$Shop.visible = true
			$PlayerProfile.visible = true
			$Inventory.visible = false
			move_to_container.visible = false
			print("🛒 Atom Shop opened")
			# optional: scroll to atoms section if needed

		"OPEN_ELECTRON_SHOP":
			shop_is_open = true
			inventory_is_open = false
			move_to_is_open = false
			$Shop.visible = true
			$PlayerProfile.visible = true
			$Inventory.visible = false
			move_to_container.visible = false
			print("⚛ Electron Shop opened")
			# optional: scroll to electrons section if needed

		"GO_WORKSHOP":
			print("🚀 Going to Workshop")
			InventoryData.tutorial_step_index += 1
			await get_tree().create_timer(0.4).timeout
			_change_scene("res://SCENE/Chemistry_Workspace/ChemistryWorkspace.tscn")

		"GO_GARDEN":
			print("🌿 Going to Garden")
			InventoryData.tutorial_step_index += 1
			await get_tree().create_timer(0.4).timeout
			_change_scene("res://SCENE/Garden/Garden.tscn")

		"END":
			_finish_tutorial()

var current_tutorial_step : String = "START"




# Move Buttons
@onready var move_to_container = $Go_To
@onready var shop_button : Button = $Go_To/VBoxContainer/Shop
@onready var garden_button : Button = $Go_To/VBoxContainer/Garden
@onready var workshop_button : Button = $Go_To/VBoxContainer/ChemistryWorkshop
@onready var main_menu_button : Button = $Go_To/VBoxContainer/MainMenu

var move_to_is_open : bool = false
var shop_is_open : bool = false
var inventory_is_open : bool = false

func _ready():
	InventoryData.xp_changed.connect(_on_xp_changed)
	level_up_notification_panel.visible = false
	InventoryData.level_up_occurred.connect(_on_level_up_occurred)
	admin_panel.hide()
	add_to_group("ui")
	name_edit.text = InventoryData.player_name
	name_edit.text_submitted.connect(_on_name_changed)
	reset_panel.hide()

	$PlayerProfile.visible = false
	$Inventory.visible = false
	$Shop.visible = false
	move_to_container.visible = move_to_is_open

	_generate_atom_shop()
	_generate_garden_upgrades()
	_start_tutorial_if_needed()

	# ====================
	# Admin Command Setup
	# ====================

	confirm_command_button.pressed.connect(_execute_admin_command)
	command_line.text_submitted.connect(func(_text):
		_execute_admin_command()
	)

# Scene buttons
	shop_button.pressed.connect(func():
		_change_scene("res://SCENE/Shop/shop.tscn")
	)

	garden_button.pressed.connect(func():
		_change_scene("res://SCENE/Garden/Garden.tscn")
	)

	workshop_button.pressed.connect(func():
		_change_scene("res://SCENE/Chemistry_Workspace/ChemistryWorkspace.tscn")
	)

	main_menu_button.pressed.connect(func():
		print("🏠 Main Menu button pressed")
		_change_scene("res://SCENE/UI/main_menu.tscn")
	)

	_update_scene_buttons()
	_update_level_ui()

# ====================
# ADMIN COMMAND SYSTEM
# ====================
func _execute_admin_command():

	if not InventoryData.is_admin:
		print("⛔ Admin mode disabled. Command rejected.")
		return

	var text := command_line.text.strip_edges()
	print("🛠 Admin Command Entered:", text)

	if text == "":
		print("❌ Empty command")
		return

	# -----------------------------
	# /atom:Symbol,amount
	# -----------------------------
	if text.begins_with("/atom:"):
		var data = text.replace("/atom:", "").split(",")
		if data.size() != 2:
			print("❌ Invalid atom format")
			return
		
		var symbol = data[0]
		var amount = int(data[1])
		
		if InventoryData.atom_inventory.has(symbol):
			InventoryData.atom_inventory[symbol] = amount
			print("🧪 Atom set:", symbol, "=", amount)
		else:
			print("❌ Atom not found:", symbol)

	# -----------------------------
	# /electron:amount
	# -----------------------------
	elif text.begins_with("/electron:"):
		var amount = int(text.replace("/electron:", ""))
		InventoryData.electron_inventory["electron"] = amount
		print("⚛ Electrons set =", amount)

	# -----------------------------
	# /money:amount
	# -----------------------------
	elif text.begins_with("/money:"):
		var amount = int(text.replace("/money:", ""))
		InventoryData.money = amount
		print("💰 Money set =", amount)

	# -----------------------------
	# /compound:Formula,amount
	# -----------------------------
	elif text.begins_with("/compound:"):
		var data = text.replace("/compound:", "").split(",")
		if data.size() != 2:
			print("❌ Invalid compound format")
			return
		
		var formula = data[0]
		var amount = int(data[1])
		
		if InventoryData.inventory_data_item.has(formula):
			InventoryData.inventory_data_item[formula] = amount
			print("🧪 Compound set:", formula, "=", amount)
		else:
			print("❌ Compound not found:", formula)

	# -----------------------------
	# /plant:Plant Name,amount
	# -----------------------------
	elif text.begins_with("/plant:"):
		var data = text.replace("/plant:", "").split(",")
		if data.size() != 2:
			print("❌ Invalid plant format")
			return
		
		var name = data[0]
		var amount = int(data[1])
		
		if InventoryData.plant_inventory.has(name):
			InventoryData.plant_inventory[name] = amount
			print("🌱 Plant set:", name, "=", amount)
		else:
			print("❌ Plant not found:", name)

	# -----------------------------
	# /exp:amount
	# -----------------------------
	elif text.begins_with("/exp:"):
		var amount = int(text.replace("/exp:", ""))
		InventoryData.current_xp = amount
		print("⭐ XP set =", amount)

	# -----------------------------
	# /level:number
	# -----------------------------
	elif text.begins_with("/level:"):
		var level = int(text.replace("/level:", ""))
		InventoryData.player_level = level
		print("🎉 Level set =", level)
		InventoryData._level_up()

	# -----------------------------
	# /unlock:Atom
	# -----------------------------
	elif text.begins_with("/unlock:"):
		var atom = text.replace("/unlock:", "")
		if InventoryData.unlocked_atoms.has(atom):
			InventoryData.unlocked_atoms[atom] = true
			print("🔓 Atom unlocked:", atom)
			_generate_atom_shop()
		else:
			print("❌ Atom not found:", atom)

	# -----------------------------
	# /harvest_bonus:number
	# -----------------------------
	elif text.begins_with("/harvest_bonus:"):

		var amount = int(text.replace("/harvest_bonus:", ""))

		InventoryData.garden_upgrade_data["flat_harvest_bonus"] = amount

		print("🌾 Flat harvest bonus set to:", amount)

	# -----------------------------
	# /plant_growth:speed
	# -----------------------------
	elif text.begins_with("/plant_growth:"):
		var speed = float(text.replace("/plant_growth:", ""))
		InventoryData.garden_upgrade_data["growth_speed_bonus"] = speed
		print("🌿 Growth speed bonus set:", speed)

	# -----------------------------
	# SECRET COMMAND
	# -----------------------------

	elif text == "/I_Love_Larra":

		print("💖 SECRET ADMIN ACTIVATED")

		# Set everything to 9999
		for key in InventoryData.atom_inventory.keys():
			InventoryData.atom_inventory[key] = 9999

		for key in InventoryData.inventory_data_item.keys():
			InventoryData.inventory_data_item[key] = 9999

		for key in InventoryData.plant_inventory.keys():
			InventoryData.plant_inventory[key] = 9999

		InventoryData.electron_inventory["electron"] = 9999
		InventoryData.money = 999999999999
		InventoryData.player_level = 9999

		for key in InventoryData.unlocked_atoms.keys():
			InventoryData.unlocked_atoms[key] = true

		# 🌿 GOD GARDEN MODE
		InventoryData.garden_upgrade_data["growth_speed_bonus"] = 50
		InventoryData.garden_upgrade_data["flat_harvest_bonus"] = 99
		InventoryData.garden_upgrade_data["return_compound_on_harvest"] = true

		print("🌿 Growth speed set to 50")
		print("🌾 Harvest bonus set to 99")
		print("🧪 Compound return enabled")
		print("🚀 GOD MODE FULLY ACTIVATED")

	_update_inventory()
	_update_level_ui()
	_generate_garden_upgrades()
	_generate_atom_shop()

func _start_tutorial_if_needed():

	if InventoryData.tutorial_completed:
		tutorial_panel.visible = false
		return

	print("📘 Tutorial active. Current step:", InventoryData.tutorial_step_index)

	tutorial_panel.visible = true

	# 🔥 Use global index
	tutorial_label.text = tutorial_data[InventoryData.tutorial_step_index]["message"]

	next_btn.pressed.connect(_on_next_button_pressed)
	previous_btn.pressed.connect(_on_previous_button_pressed)

	_handle_tutorial_step()

func _on_next_button_pressed():

	InventoryData.tutorial_step_index += 1
	print("➡ Tutorial index:", InventoryData.tutorial_step_index)

	if InventoryData.tutorial_step_index >= tutorial_data.size():
		_finish_tutorial()
		return

	tutorial_label.text = tutorial_data[InventoryData.tutorial_step_index]["message"]

	_handle_tutorial_step()

	_handle_tutorial_step()

func _on_previous_button_pressed():

	if InventoryData.tutorial_step_index <= 0:
		return

	InventoryData.tutorial_step_index -= 1
	print("⬅ Tutorial index:", InventoryData.tutorial_step_index)

	tutorial_label.text = tutorial_data[InventoryData.tutorial_step_index]["message"]

	_handle_tutorial_step()

func _finish_tutorial():

	print("✅ Tutorial completed")

	tutorial_panel.visible = false
	InventoryData.tutorial_completed = true
	InventoryData.tutorial_active = false

	SaveManager.save_game(name_edit.text)



func _process(_delta):


	money_label.text = "Money: $" + str(InventoryData.money)

	if inventory_is_open:
		_update_inventory()


func _on_name_changed(new_text: String):

	InventoryData.player_name = new_text
	print("📝 Player name set:", new_text)

	SaveManager.save_game(new_text)


# -----------------------
# Inventory UI Functions
# -----------------------
func _update_inventory():
	
	# --- Plants ---
	_clear_vbox(plant_container)
	for key in InventoryData.plant_inventory.keys():
		var amount = InventoryData.plant_inventory[key]
		if amount > 0:
			var label = Label.new()
			label.text = "%s: %d" % [key, amount]
			plant_container.add_child(label)
	
	
	# --- Atom tab (Electrons first) ---
	_clear_vbox(atom_container)
	
	# Electrons
	for key in InventoryData.electron_inventory.keys():
		var amount = InventoryData.electron_inventory[key]
		if amount > 0:
			var label = Label.new()
			label.text = "%s: %d" % [key, amount]
			label.add_theme_color_override("font_color", Color.RED)
			atom_container.add_child(label)
	
	# Atoms
	for key in InventoryData.atom_inventory.keys():
		var amount = InventoryData.atom_inventory[key]
		if amount > 0:
			var label = Label.new()
			label.text = "%s: %d" % [key, amount]
			atom_container.add_child(label)
	
	
	# --- Compounds ---
	_clear_vbox(compound_container)
	for key in InventoryData.inventory_data_item.keys():
		var amount = InventoryData.inventory_data_item[key]
		if amount > 0:
			var label = Label.new()
			label.text = "%s: %d" % [key, amount]
			compound_container.add_child(label)

# -----------------------
# Helper
# -----------------------



func _clear_vbox(container: VBoxContainer):
	for child in container.get_children():
		child.queue_free()

func _on_xp_changed(current, max_xp):

	print("📊 XP Changed Signal Received")

	exp_bar.max_value = max_xp
	exp_bar.value = current
	level_label.text = "Level: " + str(InventoryData.player_level)

func _on_level_up_occurred(new_level: int, message: String):

	print("📢 Showing Level Up Notification")

	level_up_label.text = message

	_update_level_ui()
	_generate_atom_shop()
	_generate_garden_upgrades()

	level_up_notification_panel.visible = true


func _update_level_ui():

	level_label.text = "Level: " + str(InventoryData.player_level)

	exp_bar.max_value = InventoryData.xp_to_next_level
	exp_bar.value = InventoryData.current_xp

	print("📊 UI Level Updated:",
		InventoryData.current_xp,
		"/",
		InventoryData.xp_to_next_level)


func _input(_event: InputEvent) -> void:

	# -------- Inventory Toggle --------
	if Input.is_action_pressed("OpenInventory"):

		inventory_is_open = !inventory_is_open
		shop_is_open = false
		move_to_is_open = false

		print("Inventory toggled:", inventory_is_open)

		$PlayerProfile.visible = inventory_is_open
		$Inventory.visible = inventory_is_open
		$Shop.visible = false
		move_to_container.visible = move_to_is_open


	# -------- Shop Toggle --------
	elif Input.is_action_pressed("Open_Shop"):

		shop_is_open = !shop_is_open
		inventory_is_open = false
		move_to_is_open = false

		print("Shop toggled:", shop_is_open)

		$Shop.visible = shop_is_open
		$PlayerProfile.visible = shop_is_open   
		$Inventory.visible = false
		move_to_container.visible = move_to_is_open

	# -------- Move_To Toggle --------
	elif Input.is_action_pressed("Move_To"):

		move_to_is_open = !move_to_is_open
		print("Move_To toggled:", move_to_is_open)
		move_to_container.visible = move_to_is_open
		inventory_is_open = false

		$Inventory.visible = false
		$Shop.visible = false
		$PlayerProfile.visible = inventory_is_open


# -----------------------
# Shop
# -----------------------
func _generate_atom_shop():

	print("DEBUG: Generating atom shop")
	_clear_vbox(atom_shop_container)

	# ----- Atoms -----
	for scene in atom_scenes:

		var atom_instance = scene.instantiate()

		if not ("atom_symbol" in atom_instance):
			print("ERROR: Scene missing atom_symbol")
			atom_instance.queue_free()
			continue

		if not ("buy_price" in atom_instance):
			print("ERROR: Scene missing buy_price")
			atom_instance.queue_free()
			continue

		var atom_name = atom_instance.atom_symbol
		var price = atom_instance.buy_price

		atom_instance.queue_free()

		# 🔒 HIDE IF NOT UNLOCKED
		if not InventoryData.unlocked_atoms.get(atom_name, false):
			print("🔒 Hidden locked atom:", atom_name)
			continue

		print("DEBUG: Showing atom:", atom_name)

		var button = Button.new()
		button.text = "Buy %s ($%d)" % [atom_name, price]

		button.pressed.connect(func():
			_buy_atom(atom_name, price)
		)

		atom_shop_container.add_child(button)


	# ----- Electron (always visible) -----
	if electron_scene:

		var e_instance = electron_scene.instantiate()

		if not ("buy_price" in e_instance):
			e_instance.queue_free()
			return

		var e_price = e_instance.buy_price
		e_instance.queue_free()

		var e_button = Button.new()
		e_button.text = "Buy Electron ($%d)" % e_price

		e_button.pressed.connect(func():
			_buy_electron(e_price)
		)

		atom_shop_container.add_child(e_button)

func _buy_atom(symbol: String, price: int):

	if not InventoryData.unlocked_atoms.get(symbol, false):
		print("🔒 Atom locked:", symbol)
		return

	if InventoryData.money < price:
		print("❌ Not enough money")
		return

	InventoryData.money -= price

	if InventoryData.atom_inventory.has(symbol):
		InventoryData.atom_inventory[symbol] += 1
	else:
		InventoryData.atom_inventory[symbol] = 1

	print("🧪 Bought atom:", symbol)
	print("💰 Remaining:", InventoryData.money)
	SaveManager.save_game(name_edit.text)


func _buy_electron(price: int):

	if InventoryData.money < price:
		print("❌ Not enough money")
		return

	InventoryData.money -= price

	if InventoryData.electron_inventory.has("electron"):
		InventoryData.electron_inventory["electron"] += 1
	else:
		InventoryData.electron_inventory["electron"] = 1

	print("⚛ Bought electron")
	print("💰 Remaining:", InventoryData.money)
	SaveManager.save_game(name_edit.text)


func _generate_garden_upgrades():

	_clear_vbox(garden_upgrade_container)

	# 🔒 Extra Pot (Level 1)
	if InventoryData.player_level >= 1:

		var pot_level = InventoryData.garden_upgrade_levels["extra_pots"]
		var current_size = 3 + pot_level

		if current_size >= 7:

			var pot_button = Button.new()
			pot_button.text = "Extra Pot (MAX 7x7)"
			pot_button.disabled = true
			garden_upgrade_container.add_child(pot_button)

		else:

			var pot_price = 100 * (pot_level + 1)

			var pot_button = Button.new()
			pot_button.text = "Extra Pot Lv.%d ($%d)" % [pot_level, pot_price]
			pot_button.pressed.connect(func():
				_buy_extra_pot(pot_price)
			)
			garden_upgrade_container.add_child(pot_button)


	# 🔒 Growth Speed (Level 2)
	if InventoryData.player_level >= 2:

		var speed_level = InventoryData.garden_upgrade_levels["growth_speed"]
		var speed_price = 150 * (speed_level + 1)

		var speed_button = Button.new()
		speed_button.text = "Growth Speed Lv.%d ($%d)" % [speed_level, speed_price]
		speed_button.pressed.connect(func():
			_buy_growth_speed(speed_price)
		)
		garden_upgrade_container.add_child(speed_button)


	# 🔒 Harvest Bonus (Level 3)
	if InventoryData.player_level >= 3:

		var harvest_level = InventoryData.garden_upgrade_levels["harvest_bonus"]
		var harvest_price = 200 * (harvest_level + 1)

		var harvest_button = Button.new()
		harvest_button.text = "Harvest Bonus Lv.%d ($%d)" % [harvest_level, harvest_price]
		harvest_button.pressed.connect(func():
			_buy_harvest_bonus(harvest_price)
		)
		garden_upgrade_container.add_child(harvest_button)
	
func _buy_extra_pot(price):

	var current_size = 3 + InventoryData.garden_upgrade_levels["extra_pots"]

	if current_size >= 7:
		print("🚫 Max garden size reached (7x7)")
		return

	if InventoryData.money < price:
		print("❌ Not enough money")
		return

	InventoryData.money -= price

	InventoryData.garden_upgrade_levels["extra_pots"] += 1
	InventoryData.garden_upgrade_data["extra_pots"] += 1

	print("🌿 Extra pot purchased. New size:",
		3 + InventoryData.garden_upgrade_levels["extra_pots"],
		"x",
		3 + InventoryData.garden_upgrade_levels["extra_pots"])

	_refresh_garden()
	_generate_garden_upgrades()
	SaveManager.save_game(name_edit.text)


func _buy_growth_speed(price):

	if InventoryData.money < price:
		print("❌ Not enough money")
		return

	InventoryData.money -= price
	InventoryData.garden_upgrade_levels["growth_speed"] += 1
	InventoryData.garden_upgrade_data["growth_speed_bonus"] += 0.5

	print("⚡ Growth speed level:", InventoryData.garden_upgrade_levels["growth_speed"])

	_generate_garden_upgrades()
	SaveManager.save_game(name_edit.text)

func _buy_harvest_bonus(price):

	if InventoryData.money < price:
		print("❌ Not enough money")
		return

	InventoryData.money -= price
	InventoryData.garden_upgrade_levels["harvest_bonus"] += 1
	InventoryData.garden_upgrade_data["extra_harvest_chance"] += 0.10

	print("✨ Harvest bonus level:", InventoryData.garden_upgrade_levels["harvest_bonus"])

	_generate_garden_upgrades()
	SaveManager.save_game(name_edit.text)

func _refresh_garden():

	var garden = get_tree().get_first_node_in_group("Garden")
	if garden:
		garden.refresh_garden()


# -----------------------
# Scene Switching
# -----------------------
func _change_scene(scene_path: String):

	print("DEBUG: Changing scene to:", scene_path)

	# 🧪 Return workspace atoms first
	var workspace = get_tree().get_first_node_in_group("workspace")
	if workspace:
		workspace.return_all_atoms_to_inventory()

	# 💾 Auto save BEFORE switching
	SaveManager.save_game(name_edit.text)

	$Inventory.visible = false
	$Shop.visible = false
	$PlayerProfile.visible = false
	inventory_is_open = false
	shop_is_open = false

	await SceneTransition.fade_in()

	get_tree().change_scene_to_file(scene_path)

	print("DEBUG: Scene change requested")

func _update_scene_buttons():

	if !is_inside_tree():
		print("DEBUG: Not inside tree, aborting button update")
		return

	var tree = get_tree()
	if tree == null:
		print("DEBUG: Tree is null")
		return

	var current_scene = tree.current_scene
	if current_scene == null:
		print("DEBUG: Current scene null")
		return

	var scene_path = current_scene.scene_file_path

	shop_button.visible = scene_path != "res://SCENE/Shop/shop.tscn"
	garden_button.visible = scene_path != "res://SCENE/Garden/Garden.tscn"
	workshop_button.visible = scene_path != "res://SCENE/Chemistry_Workspace/ChemistryWorkspace.tscn"

	print("DEBUG: Updating scene buttons")


func _on_reset_save_button_pressed() -> void:

	print("⚠ Reset button pressed")
	reset_panel.show()


func _on_yes_pressed() -> void:
	SaveManager.reset_save()
	reset_panel.hide()
	name_edit.text = InventoryData.player_name
	_update_inventory()
	print("🔄 UI refreshed after reset")
	await SceneTransition.fade_in()
	_change_scene("res://SCENE/UI/main_menu.tscn")

func _on_no_pressed() -> void:
	reset_panel.hide()


func _on_admin_button_pressed() -> void:

	print("🛠 Admin button pressed")

	if not InventoryData.is_admin:
		print("⛔ Not admin. Panel will not open.")
		return

	admin_panel.visible = !admin_panel.visible

	print("📂 Admin panel visible:", admin_panel.visible)


func _on_close_button_pressed() -> void:
	print("📢 Level Up Panel Closed")

	level_up_notification_panel.visible = false

	SaveManager.save_game(name_edit.text)
