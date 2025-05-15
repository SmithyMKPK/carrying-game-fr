extends Control
signal attack_mode_selected(type)
signal attack_phase_cancelled()

func _on_light_attack_button_pressed():
	$"Light Attack Button".visible = false
	$"Heavy Attack Button".visible = false
	$"Attack Label".text = "Which enemy are you targeting?"
	emit_signal("attack_mode_selected", "light")
	await BattleManager.enemy_targeted
	
	$"Attack Label".visible = false
	$"Attack Back Button".visible = false
	$"Fight Bar".visible = true
	animation_player_tracker()

func _on_heavy_attack_button_pressed():
	$"Light Attack Button".visible = false
	$"Heavy Attack Button".visible = false
	$"Attack Label".text = "Which enemy are you targeting?"
	emit_signal("attack_mode_selected", "heavy")
	await BattleManager.enemy_targeted
	
	$"Attack Label".visible = false
	$"Attack Back Button".visible = false
	$"Fight Bar".visible = true
	animation_player_tracker()

func animation_player_tracker():
	await get_tree().create_timer(0.5).timeout
	$"Fight Bar/Fight Dot/AnimationPlayer".play("Sliding Bar")

func _on_animation_player_animation_finished(anim_name):
	if anim_name == "Sliding Bar":
		print("Miss!")
		BattleTextAnimation.transition("miss_animation")
		# End turn
		await get_tree().create_timer(2).timeout
		print("Ended turn")

func _on_attack_back_button_pressed():
	if $"Attack Label".text == "Which enemy are you targeting?":
		# Go back to attack type selection
		$"Attack Label".text = "WHICH TYPE OF ATTACK WOULD YOU LIKE TO MAKE?"
		$"Light Attack Button".visible = true
		$"Heavy Attack Button".visible = true
		emit_signal("attack_phase_cancelled")
	else:
		# Go back to main menu
		self.visible = false
		$"../Main Menu GUI".visible = true


func _process(_delta):
	if Input.is_action_just_pressed("Select") && $"Fight Bar/Fight Dot/AnimationPlayer".current_animation == "Sliding Bar":
		BattleManager.meleedamageCalculator($"Fight Bar/Fight Dot/AnimationPlayer".current_animation_position)
		$"Fight Bar/Fight Dot/AnimationPlayer".pause()
		await get_tree().create_timer(2).timeout
		# End turn
		print("Ended turn")
