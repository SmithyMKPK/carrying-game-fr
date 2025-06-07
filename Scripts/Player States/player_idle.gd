extends State
class_name PlayerIdle

@export var player: CharacterBody2D
@export var inventory: CanvasLayer

func Enter():
	player = get_tree().get_first_node_in_group("Player")

func Update(_delta: float):
	if Input.is_action_pressed("ui_left") or Input.is_action_pressed("ui_right") or Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_down"):
		Transitioned.emit(self, "move")
	else:
		player.get_node("AnimationPlayer").play("idle")
	if Input.is_action_pressed("Open Inventory"):
		inventory.visible = true
		Transitioned.emit(self, "enter inventory")

func Physics_Update(_delta: float):
	return
