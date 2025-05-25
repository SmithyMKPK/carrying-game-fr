extends Panel

func _ready():
	var noob = EnemyIndex.enemies.get("Noob")
	if noob:
		# HP Bar
		$"Lvl1Char HP Bar".max_value = noob.maxHealth
		$"Lvl1Char HP Bar".value = noob.maxHealth
		# MP Bar (static for now)
		$"Lvl1Char MP Bar".max_value = 100
		$"Lvl1Char MP Bar".value = 100
		# XP Bar
		var xp_needed = BattleManager.neededXPCalculator(Global.npcLevel)
		$"Lvl1Char XP Bar".max_value = xp_needed
		$"Lvl1Char XP Bar".value = Global.npcXP
		# Level display
		$"Lvl1Char Level Indicator Label".text = "LVL: " + str(Global.npcLevel)


func updateHPBar(damage):
	$"Lvl1Char HP Bar".value -= damage
