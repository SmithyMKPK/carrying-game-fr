extends CanvasLayer

signal on_running_transition_finished

@onready var runningLabel = $Label
@onready var animationPlayer = $AnimationPlayer

func _ready():
	runningLabel.visible = false
	animationPlayer.animation_finished.connect(_on_animation_finished)

func _on_animation_finished(anim_name):
	if anim_name == "Running_Animation":
		runningLabel.visible = false

func transition():
	runningLabel.visible = true
	animationPlayer.play('Running_Animation')
