# res://SCRIPT/UI/spawn_electron_button.gd
extends Button

@export var electron_scene: PackedScene
@export var electron_layer: Node2D
@export var spawn_point: Marker2D

func _ready():
	_update_button_text()
	set_process(true)

func _process(_delta):
	_update_button_text()

func _update_button_text():
	var count = InventoryData.electron_inventory.get("electron", 0)
	text = "Spawn \n Electron: %d" % count
	disabled = count <= 0
	visible = count > 0

func _pressed():
	print("⚡ Spawn Electron button pressed")

	var count = InventoryData.electron_inventory.get("electron", 0)
	if count <= 0:
		print("❌ No electrons left to spawn!")
		return

	if electron_scene == null:
		print("❌ Electron scene not assigned")
		return

	if electron_layer == null or spawn_point == null:
		print("❌ ElectronLayer or SpawnPoint not assigned")
		return

	# Consume 1 electron
	InventoryData.electron_inventory["electron"] -= 1
	print("📦 Electron consumed. Remaining:", InventoryData.electron_inventory["electron"])

	# Spawn electron
	var electron = electron_scene.instantiate()
	electron_layer.add_child(electron)
	electron.global_position = spawn_point.global_position
	print("⚡ Electron spawned at", electron.global_position)
