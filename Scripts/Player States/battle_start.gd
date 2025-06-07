extends State
class_name BattleStart

@export var player: CharacterBody2D
@export var inventory: CanvasLayer
@export var fadeinOutAnimation: AnimationPlayer

func Enter():
	player = get_tree().get_first_node_in_group("Player")
	player.velocity = Vector2.ZERO
	fadeinOutAnimation = player.fadeinOutAnimation
	fadeinOutAnimation.play("fade_out")
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://Scenes/the_real_battle.tscn")

func Update(_delta: float):
	pass

func Physics_Update(_delta: float):
	player.velocity = Vector2.ZERO
