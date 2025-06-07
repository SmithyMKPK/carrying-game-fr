extends State
class_name PlayerMove

@export var player: CharacterBody2D
@export var moveSpeed = 200.0
@export var inventory: CanvasLayer
var velocity: Vector2 = Vector2.ZERO
var tilemap: TileMapLayer = null
var enemyTimer = 0.0
var RNG = RandomNumberGenerator.new()

func Enter():
	player = get_tree().get_first_node_in_group("Player")
	tilemap = player.tilemap

func Update(_delta: float):
	if !Input.is_action_pressed("ui_left") && !Input.is_action_pressed("ui_right") && !Input.is_action_pressed("ui_up") && !Input.is_action_pressed("ui_down"):
		Transitioned.emit(self, "idle")
	else:
		player.get_node("AnimationPlayer").play("walking")
	if Input.is_action_pressed("Open Inventory"):
		inventory.visible = true
		Transitioned.emit(self, "enter inventory")

func Physics_Update(delta: float):
	var xDirection = Input.get_axis("ui_left", "ui_right")
	var yDirection = Input.get_axis("ui_up", "ui_down")
	var currentSpeed = moveSpeed * get_tile_speed()
	if xDirection:
		player.velocity.x = xDirection * currentSpeed
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, moveSpeed)
	if yDirection:
		player.velocity.y = yDirection * currentSpeed
	else:
		player.velocity.y = move_toward(player.velocity.y, 0, moveSpeed)
	
	player.move_and_slide()
	battleCheck(delta)

func get_tile_speed():
	if not tilemap:
		return 1
	
	var cell := tilemap.local_to_map(player.position)
	var data: TileData = tilemap.get_cell_tile_data(cell)
	
	if data:
		var tileSpeed: float = data.get_custom_data("tile_speed")
		if tileSpeed > 0:
			return tileSpeed
	return 1

func battleCheck(delta):
	if !tilemap:
		return
	
	var cell := tilemap.local_to_map(player.position)
	var data: TileData = tilemap.get_cell_tile_data(cell)
	
	if data && data.get_custom_data("can_enemy_spawn"):
		enemyTimer += delta
		if enemyTimer >= 5: # Change this back to ten for your sanity :pray:
			if RNG.randf_range(0,59) <= 5:
				print("Battle Start")
				Transitioned.emit(self, "battle start")
				enemyTimer = 0.0
