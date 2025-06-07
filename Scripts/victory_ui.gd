extends Control

var currScreen = 1 # Screen 1 - General Results. Screen 2 - Level Up. Screen 3 - Item Drops
var oldLevel
var originalInvestmentPoints

func _on_visibility_changed():
	if self.visible:
		oldLevel = Global.npcLevel
		$"Victory UI Animation Player".play("animation_sliding_text")
	else:
		return

func _on_victory_ui_animation_player_animation_finished(anim_name):
	if anim_name == "animation_sliding_text":
		tweentoFirstScreenTarget()
	elif anim_name == "screen_one_shift_to_screen_two":
		$"Victory Panel/Victory Screen One Container".visible = false
		currScreen = 2
		tweentoSecondScreenTarget()
	elif anim_name == "screen_two_shift_to_screen_three":
		$"Victory Panel/Victory Screen Two Container".visible = false
		currScreen = 3
		createDroppedItemLabels()

func _on_next_button_pressed():
	if currScreen == 1:
		$"Victory Panel/Victory Screen Two Container".visible = true
		$"Victory UI Animation Player".play("screen_one_shift_to_screen_two")
	if currScreen == 2:
		match $"Victory Panel/Victory Screen Two Container/Max HP Stat Bar Container/Base HP Bar".value:
			5:
				Global.noobCurrentStats["MHP"] = 80
			6:
				Global.noobCurrentStats["MHP"] = 85
			7:
				Global.noobCurrentStats["MHP"] = 90
			8:
				Global.noobCurrentStats["MHP"] = 95
			9:
				Global.noobCurrentStats["MHP"] = 100
			10:
				Global.noobCurrentStats["MHP"] = 110
		match $"Victory Panel/Victory Screen Two Container/Max MP Stat Bar Container/Base MP Bar".value:
			5:
				Global.noobCurrentStats["MMP"] = 55
			6:
				Global.noobCurrentStats["MMP"] = 60
			7:
				Global.noobCurrentStats["MMP"] = 65
			8:
				Global.noobCurrentStats["MMP"] = 70
			9:
				Global.noobCurrentStats["MMP"] = 75
			10:
				Global.noobCurrentStats["MMP"] = 80
		$"Victory Panel/Victory Screen Three Container".visible = true
		$"Victory UI Animation Player".play("screen_two_shift_to_screen_three")
	if currScreen == 3:
		get_tree().change_scene_to_file("res://Scenes/main_demo_world.tscn")

func _on_decrease_max_hp_button_pressed():
	updateIncreaseDecreaseStatBars("HP", "Dec")

func _on_increase_max_hp_button_pressed():
	updateIncreaseDecreaseStatBars("HP", "Inc")

func _on_decrease_max_mp_button_pressed():
	updateIncreaseDecreaseStatBars("MP", "Dec")

func _on_increase_max_mp_button_pressed():
	updateIncreaseDecreaseStatBars("MP", "Inc")

func tweentoFirstScreenTarget():
	var tween = get_tree().create_tween()
	tween.tween_method(_update_enemies_killed, 0, BattleManager.enemiesKilled, 1.5)
	tween.tween_method(_update_damage_dealt, 0, BattleManager.damageDealt, 1.5)
	tween.tween_method(_update_damage_taken, 0, BattleManager.damageTaken, 1.5)
	tween.tween_method(_update_xp_earned, 0, Global.npcXP, 1.5)
	await get_tree().create_timer(6.0).timeout
	$"Victory Panel/Next Button".visible = true

func tweentoSecondScreenTarget():
	var tween = get_tree().create_tween()
	tween.tween_method(_update_levels_gained, 0, calculateXP(), 1.5)
	await updateXPLabels()

func _update_enemies_killed(value):
	$"Victory Panel/Victory Screen One Container/Enemies Defeated Counter Label".text = "Enemies Defeated:\n%s" % [value]
func _update_damage_dealt(value):
	$"Victory Panel/Victory Screen One Container/Damage Dealt Label".text = "Damage Dealt:\n%s" % [value]
func _update_damage_taken(value):
	$"Victory Panel/Victory Screen One Container/Damage Taken Label".text = "Damage Taken:\n%s" % [value]
func _update_xp_earned(value):
	$"Victory Panel/Victory Screen One Container/XP Earned Label".text = "XP Earned:\n%s" % [value]
func _update_levels_gained(value):
	$"Victory Panel/Victory Screen Two Container/Levels Gained Label".text = "Levels gained:\n%s" % [value]

func calculateXP():
	var levelProfit
	var xpNeeded = BattleManager.neededXPCalculator(Global.npcLevel)
	
	while Global.npcXP >= xpNeeded:
		Global.npcLevel += 1
		Global.investmentPoints += 1
		Global.npcXP -= xpNeeded
		xpNeeded = BattleManager.neededXPCalculator(Global.npcLevel)
	
	levelProfit = Global.npcLevel - oldLevel
	originalInvestmentPoints = Global.investmentPoints
	return levelProfit

func updateXPLabels():
	if Global.investmentPoints > 0:
		for child in $"Victory Panel/Victory Screen Two Container".get_children():
			child.visible = true
			$"Victory Panel/Next Button".visible = false
			updateIPLabel()
	else:
		$"Victory Panel/Next Button".visible = true
	await get_tree().create_timer(1.5).timeout

func updateIncreaseDecreaseStatBars(hpmp, incdec):
	var statBar = $"Victory Panel/Victory Screen Two Container/Max HP Stat Bar Container/Base HP Bar" if hpmp == "HP" else $"Victory Panel/Victory Screen Two Container/Max MP Stat Bar Container/Base MP Bar"
	
	if Global.investmentPoints <= originalInvestmentPoints:
		if incdec == "Inc" && statBar.value != 10 && Global.investmentPoints != 0:
			statBar.value += 1
			Global.investmentPoints -= 1
			updateIPLabel()
		elif incdec == "Dec":
			if statBar.value > 5:
				statBar.value -= 1
				Global.investmentPoints += 1
				updateIPLabel()
	
	if Global.investmentPoints == 0:
		$"Victory Panel/Next Button".visible = true

func updateIPLabel():
	$"Victory Panel/Victory Screen Two Container/Investment Points Label".text = "IP'S: %s" % [Global.investmentPoints]

func createDroppedItemLabels():
	for itemDrop in Global.tempInventory:
		var mainLabel = Label.new()
		mainLabel.text = itemDrop.name
		var subtextLabel = Label.new()
		subtextLabel.text = itemDrop.desc
		mainLabel.add_theme_font_size_override("font_size", 20)
		subtextLabel.add_theme_font_size_override("font_size", 10)
		$"Victory Panel/Victory Screen Three Container/Label Container".add_child(mainLabel)
		$"Victory Panel/Victory Screen Three Container/Label Container".add_child(subtextLabel)
		Global.inventory.append(itemDrop)
	await get_tree().create_timer(1.5).timeout
	$"Victory Panel/Next Button".visible = true
	
