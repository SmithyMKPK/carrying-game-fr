extends State
class_name NoobFollow

@export var noob: CharacterBody2D
@export var moveSpeed = 30
var player: CharacterBody2D
var RNG = RandomNumberGenerator.new()
var tilemap: TileMapLayer = null
var idleProximityTime = 0.0

func Enter():
	player = get_tree().get_first_node_in_group("Player")
	tilemap = noob.tilemap
	RNG.randomize()

func Physics_Update(delta: float):
	var direction = player.global_position - noob.global_position
	
	if direction.length() > 150:
		noob.velocity = direction.normalized() * moveSpeed * get_tile_speed()
	else:
		noob.velocity = Vector2()
		idleProximityTime += delta
		
		if idleProximityTime >= 3.0:
			if RNG.randf_range(0,59) <= 5:
				Transitioned.emit(self, "idle")
				idleProximityTime = 0.0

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
