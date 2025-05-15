extends Panel

func _ready():
	$"Lvl1Char HP Bar".max_value = Global.maxnpcHP
	$"Lvl1Char HP Bar".value = Global.npcHP
	$"Lvl1Char MP Bar".max_value = 100
	$"Lvl1Char MP Bar".value = 100
	$"Lvl1Char XP Bar".max_value = BattleManager.neededXPCalculator(Global.npcLevel)
	$"Lvl1Char XP Bar".value = Global.npcXP
	$"Lvl1Char Level Indicator Label".text = "LVL: " + str(Global.npcLevel)
