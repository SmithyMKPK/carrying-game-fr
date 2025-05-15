extends CanvasLayer

@onready var textLabel = $Label
@onready var animationPlayer = $Label/AnimationPlayer

func _ready():
	textLabel.visible = false

func transition(anim_name):
	textLabel.visible = true
	animationPlayer.play(anim_name)


func _on_animation_player_animation_finished(_anim_name):
	textLabel.visible = false
