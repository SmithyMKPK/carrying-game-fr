extends State
class_name NoobIdle

@export var noob: CharacterBody2D
@export var moveSpeed = 30.0

var moveDirection = Vector2.ZERO
var wanderTime: float
var player: CharacterBody2D
var tilemap: TileMapLayer = null

func randomizeWander():
	moveDirection = Vector2(randf_range(-1,1), randf_range(-1,1))
	wanderTime = randf_range(2,5)

func Enter():
	player = get_tree().get_first_node_in_group("Player")
	tilemap = noob.tilemap
	randomizeWander()

func Update(delta: float):
	if wanderTime > 0:
		wanderTime -= delta
	else:
		Transitioned.emit(self, "follow")

func Physics_Update(_delta: float):
	if noob:
		noob.velocity = moveDirection * moveSpeed * get_tile_speed()
	else:
		return

func get_tile_speed():
	if not tilemap:
		return 1
	
	var cell = tilemap.local_to_map(player.position)
	var data: TileData = tilemap.get_cell_tile_data(cell)
	
	if data:
		var tile_speed: float = data.get_custom_data("tile_speed")
		if tile_speed > 0:
			return tile_speed
	return 1
