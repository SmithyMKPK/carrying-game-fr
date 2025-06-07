extends State
class_name PlayerEnterInventory

@export var player: CharacterBody2D
@export var inventory: CanvasLayer

func Enter():
	player = get_tree().get_first_node_in_group("Player")
	player.velocity = Vector2.ZERO

func Update(_delta: float):
	if Input.is_action_pressed("Open Inventory"):
		inventory.visible = false
		Transitioned.emit(self, "idle")
	else:
		inventory.visible = true

func Physics_Update(_delta: float):
	player.velocity = Vector2.ZERO
