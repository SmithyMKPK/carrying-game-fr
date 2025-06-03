extends Control
signal start_magic_attack(magicAttack)
signal turn_on_enemy_buttons(type) # Type will be null and get checked in debug_battle. This signal also works at the same time for regular attack states
signal attack_phase_cancelled()

var pn

func _on_divine_healing_button_pressed():
	emit_signal("start_magic_attack", "Divine Healing")

func _on_judegement_button_pressed():
	for button in $".".get_children():
		button.visible = false
		if button.text == "Back":
			button.visible = true
	
	$"Magic Label".visible = true
	$"Magic Label".text = "Which enemy are you targeting?"
	emit_signal("turn_on_enemy_buttons", null)
	await BattleManager.enemy_targeted
	emit_signal("start_magic_attack", "Judgement")

func _on_heavens_wrath_button_pressed():
	emit_signal("start_magic_attack", "Heavens Wrath")

func _on_sacred_mana_spring_button_pressed():
	emit_signal("start_magic_attack", "Sacred Mana Spring")

func _on_magic_back_button_pressed():
	if $"Magic Label".text == "Which enemy are you targeting?":
		# Go back to attack type selection
		$"Magic Label".text = "Magic"
		for child in self.get_children():
			child.visible = true
		emit_signal("attack_phase_cancelled")
	else:
		# Go back to main menu
		self.visible = false
		$"../Main Menu GUI".visible = true
