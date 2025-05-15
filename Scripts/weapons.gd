class_name WeaponData

var name: String
var whoUse: String
var type: String
var desc: String
var atkPwr: float

func _init(_name: String, _type: String, _atkPwr: float, _whoUse: String, _desc: String):
	name = _name
	type = _type
	atkPwr = _atkPwr
	whoUse = _whoUse
	desc = _desc
