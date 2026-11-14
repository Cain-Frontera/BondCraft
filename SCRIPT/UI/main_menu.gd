extends Node2D

@onready var reset_panel : Panel = $UIMainMenu/ResetPanel

func _ready() -> void:
	reset_panel.hide()
	await SceneTransition.fade_out()
	SaveManager.load_game()
	print("🎮 Main Menu ready")


func _on_play_pressed() -> void:
	print("▶ Play pressed")

	print("💾 Saving before scene change...")
	SaveManager.save_game(InventoryData.player_name)

	await SceneTransition.fade_in()

	print("🎬 Changing to Shop scene")
	get_tree().change_scene_to_file("res://SCENE/Shop/shop.tscn")



	await SceneTransition.fade_out()

func _on_quit_pressed() -> void:
	print("❌ Quit pressed")
	await SceneTransition.fade_in()

	print("💾 Saving before quit...")
	SaveManager.save_game(InventoryData.player_name)

	print("👋 Quitting game")
	get_tree().quit()



func _on_reset_save_button_pressed() -> void:

	print("⚠ Reset button pressed")
	reset_panel.show()


func _on_yes_pressed() -> void:
	SaveManager.reset_save()
	reset_panel.hide()
	

func _on_no_pressed() -> void:
	reset_panel.hide()


func _on_acivate_admin_pressed() -> void:

	InventoryData.is_admin = !InventoryData.is_admin

	print("🔐 Admin toggled:", InventoryData.is_admin)

	if InventoryData.is_admin:
		print("🟢 ADMIN MODE ENABLED")
	else:
		print("🔴 ADMIN MODE DISABLED")

	SaveManager.save_game(InventoryData.player_name)
