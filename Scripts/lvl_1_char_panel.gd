extends Panel

func _ready():
	var noob = EnemyIndex.enemies.get("Noob")
	if noob:
		# HP Bar
		$"Lvl1Char HP Bar".max_value = Global.npcCurrentStats["HP"]
		$"Lvl1Char HP Bar".value = Global.npcCurrentStats["HP"]
		$"Lvl1Char MP Bar".max_value = Global.npcCurrentStats["MP"]
		$"Lvl1Char MP Bar".value = Global.npcCurrentStats["MP"]
		# XP Bar
		var xp_needed = BattleManager.neededXPCalculator(Global.npcLevel)
		$"Lvl1Char XP Bar".max_value = xp_needed
		$"Lvl1Char XP Bar".value = Global.npcXP
		# Level display
		$"Lvl1Char Level Indicator Label".text = "LVL: " + str(Global.npcLevel)


func updateHPBar(damage):
	$"Lvl1Char HP Bar".value -= damage
	if $"Lvl1Char HP Bar".value >= Global.DEFAULTPLAYERSTATS["HP"]:
		$"Lvl1Char HP Bar".value = Global.DEFAULTPLAYERSTATS["HP"]

func updateManaBar(damage):
	$"Lvl1Char MP Bar".value -= damage
	if $"Lvl1Char MP Bar".value >= Global.DEFAULTPLAYERSTATS["MP"]:
		$"Lvl1Char MP Bar".value = Global.DEFAULTPLAYERSTATS["MP"]
