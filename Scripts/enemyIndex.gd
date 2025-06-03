extends Node

const enemyData = preload("res://Scripts/enemies.gd")

var enemies = {
	"Debug Enemy": enemyData.new("Debug Enemy", 100, 40, 1000, [
	{"name": "Slash", "type": "Physical", "Damage": 30},
	{"name": "Rock Throw", "type": "Physical", "Damage": 45},
	{"name": "Defend", "type": "Defense", "buff": "armor_up"},
	{"name": "Summon", "type": "Special", "effect": "summon_ally"}], preload("res://icon.svg"), 1.25),
	"Noob": enemyData.new("Noob", 100, 35, 0, [
	{"name": "Slash", "type": "Physical", "Damage": 1},
	{"name": "Elemental Slash", "type": "Elemental", "Damage": 1},
	{"name": "Defend", "type": "Defense", "buff": "armor_up"},
	{"name": "Slash itself", "type": "Special", "effect": "-10% Health"}], preload("res://icon.svg"), 1) # Noob is a special case that shouldn't have any extra atk scaling
}

func getEnemyData(enemyName) -> EnemyData:
	return enemies.get(enemyName)
