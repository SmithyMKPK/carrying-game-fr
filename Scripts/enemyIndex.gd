extends Node

const enemyData = preload("res://Scripts/enemies.gd")

var enemies = {
	"Debug Enemy": enemyData.new("Debug Enemy", 100, [
	{"name": "Slash", "type": "Physical", "Damage": 30},
	{"name": "Rock Throw", "type": "Physical", "Damage": 45},
	{"name": "Defend", "type": "Defense", "buff": "armor_up"},
	{"name": "Summon", "type": "special", "effect": "summon_ally"}], preload("res://icon.svg"), 1.25)
}

func getEnemyData(enemyName):
	return enemies.get(enemyName)
