class_name EnemyData

var name: String
var maxHealth: int
var speed: int
var xp: int
var moves: Array
var sprite: Texture
var atkScaling: float
var 
var itemDrop: WeaponData

func _init(_name: String, _maxHealth: int, _speed: int, _xp: int, _moves: Array, _sprite: Texture, _atkScaling: float):
	name = _name
	maxHealth = _maxHealth
	speed = _speed
	xp = _xp
	moves = _moves
	sprite = _sprite
	atkScaling = _atkScaling
