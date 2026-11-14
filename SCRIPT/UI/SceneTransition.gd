extends Node

# Transtiton autoload
# Global name SceneTransition

@onready var fade_black : ColorRect = $CanvasLayer/Fade_Black
@onready var anim_player : AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	fade_black.hide()


func fade_out() -> void:
	fade_black.show()
	anim_player.play("Scene_Transition")
	
	await anim_player.animation_finished
	fade_black.hide()

func fade_in() -> void:
	fade_black.show()
	anim_player.play_backwards("Scene_Transition")
	
	await anim_player.animation_finished
	fade_black.hide()
