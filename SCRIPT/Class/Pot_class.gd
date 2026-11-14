#res://SCRIPT/Garden/Pot_class.gd
extends Node2D
class_name Pot

# ───────────── PROPERTIES ─────────────
@export var pot_name: String = "Generic Pot"
@export var pot_type: String = "clay" # could be "clay", "ceramic", "plastic", etc.
@export var size: Vector2 = Vector2(64, 64) # visual scale or collision size
@export var decor_value: int = 1 # optional value for scoring or aesthetics

@export var drag_component : PotDragComponent

func _ready():
	add_to_group("pots")
	print("🪴 Pot ready:", pot_name, "| Type:", pot_type)

	if drag_component:
		drag_component.target = self
	else:
		pass
		#push_error("Pot class needs a PotDragComponent child node")
