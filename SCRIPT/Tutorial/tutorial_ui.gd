# res://SCRIPT/Tutorial/tutorial_ui.gd
extends CanvasLayer

@onready var anim_player : AnimationPlayer = $AnimationPlayer
@onready var next_button : Button = $NextButton
@onready var dialogue_panel : Panel = $DialoguePanel
@onready var dialogue_label : Label = $DialoguePanel/ScrollContainer/DialogueLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
