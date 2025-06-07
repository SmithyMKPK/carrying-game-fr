extends CharacterBody2D
class_name Player
@export var tilemap: TileMapLayer
@export var fadeinOutAnimation: AnimationPlayer


func _physics_process(_delta):
	if velocity.x > 0:
		$Sprite2D.flip_h = false
	else:
		$Sprite2D.flip_h = true
