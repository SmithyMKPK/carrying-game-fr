class_name EnemyData

var name: String
var maxHealth: int
var moves: Array
var sprite: Texture
var atkScaling: float

func _init(_name: String, _maxHealth: int, _moves: Array, _sprite: Texture, _atkScaling: float):
	name = _name
	maxHealth = _maxHealth
	moves = _moves
	sprite = _sprite
	atkScaling = _atkScaling
