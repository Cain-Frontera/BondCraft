# res://SCRIPT/Misc/AtomPicker.gd
extends Control

signal atom_selected(symbol: String)

@onready var hydrogen_btn = $MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/Hydrogen
@onready var carbon_btn = $MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/Carbon
@onready var oxygen_btn = $MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/Oxygen
@onready var sodium_btn = $MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/Sodium
@onready var nitrogen_btn = $MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/Nitrogen


func _ready():
	hide()
	print("🧪 AtomPicker ready")
	_update_buttons()

func _process(_delta):
	_update_buttons()  # Update buttons every frame to reflect inventory changes

func _update_buttons():
	# Hydrogen
	var h_count = InventoryData.atom_inventory.get("H", 0)
	hydrogen_btn.visible = h_count > 0
	hydrogen_btn.disabled = h_count <= 0
	hydrogen_btn.text = "Hydrogen: %d" % h_count

	# Carbon
	var c_count = InventoryData.atom_inventory.get("C", 0)
	carbon_btn.visible = c_count > 0
	carbon_btn.disabled = c_count <= 0
	carbon_btn.text = "Carbon: %d" % c_count

	# Oxygen
	var o_count = InventoryData.atom_inventory.get("O", 0)
	oxygen_btn.visible = o_count > 0
	oxygen_btn.disabled = o_count <= 0
	oxygen_btn.text = "Oxygen: %d" % o_count

	# Sodium
	var na_count = InventoryData.atom_inventory.get("Na", 0)
	sodium_btn.visible = na_count > 0
	sodium_btn.disabled = na_count <= 0
	sodium_btn.text = "Sodium: %d" % na_count

	# Nitrogen
	var n_count = InventoryData.atom_inventory.get("N", 0)
	nitrogen_btn.visible = n_count > 0
	nitrogen_btn.disabled = n_count <= 0
	nitrogen_btn.text = "Nitrogen: %d" % n_count

func _on_atom_button_pressed(symbol: String):
	if InventoryData.atom_inventory.get(symbol, 0) <= 0:
		print("❌ Cannot select", symbol, "- no atoms left!")
		return

	print("🧪 Atom selected:", symbol)
	emit_signal("atom_selected", symbol)
	hide()


func _on_cancel_pressed() -> void:
	print("❌ Atom selection canceled")
	hide()

func _on_hydrogen_pressed() -> void:
	_on_atom_button_pressed("H")

func _on_carbon_pressed() -> void:
	_on_atom_button_pressed("C")

func _on_oxygen_pressed() -> void:
	_on_atom_button_pressed("O")

func _on_sodium_pressed() -> void:
	_on_atom_button_pressed("Na")

func _on_nitrogen_pressed() -> void:
	_on_atom_button_pressed("N")
