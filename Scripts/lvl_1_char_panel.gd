extends Panel

func _ready():
	# HP Bar
	$"Lvl1Char HP Bar".max_value = Global.noobCurrentStats["HP"]
	$"Lvl1Char HP Bar".value = Global.noobCurrentStats["HP"]
	$"Lvl1Char MP Bar".max_value = Global.noobCurrentStats["MP"]
	$"Lvl1Char MP Bar".value = Global.noobCurrentStats["MP"]
	# XP Bar
	var xpNeeded = BattleManager.neededXPCalculator(Global.npcLevel)
	$"Lvl1Char XP Bar".max_value = xpNeeded
	$"Lvl1Char XP Bar".value = Global.npcXP
	# Level display
	$"Lvl1Char Level Indicator Label".text = "LVL: " + str(Global.npcLevel)


func updateHPBar(damage):
	$"Lvl1Char HP Bar".value -= damage
	if $"Lvl1Char HP Bar".value >= Global.noobCurrentStats["MHP"]:
		$"Lvl1Char HP Bar".value = Global.noobCurrentStats["MHP"]
	if $"Lvl1Char HP Bar".value <= 0:
		get_tree().change_scene_to_file("res://Scenes/game_over_scene.tscn")

func updateManaBar(damage):
	$"Lvl1Char MP Bar".value -= damage
	if $"Lvl1Char MP Bar".value >= Global.noobCurrentStats["MMP"]:
		$"Lvl1Char MP Bar".value = Global.noobCurrentStats["MMP"]
