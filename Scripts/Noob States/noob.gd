extends CharacterBody2D
class_name Noob

@export var tilemap: TileMapLayer

func _physics_process(_delta):
	if velocity.x > 0:
		$Sprite2D.flip_h = false
	else:
		$Sprite2D.flip_h = true
	
	$AnimationPlayer.play("excited")
	move_and_slide()
