extends Control

func _ready():
	$"../Run GUI/Run Results".text = ""

func resetBattleUI():
	# Run GUI Stuffs
	$"../Run GUI".visible = false
	$"../Run GUI/Run Results".visible = true
	
	# Magic GUI Stuffs
	$"../Magic GUI".visible = false
	for child in $"../Magic GUI".get_children():
		child.visible = true
	
	# Fight GUI Stuffs
	$"../Fight GUI".visible = false
	$"../Fight GUI/Attack Label".visible = true
	$"../Fight GUI/Fight Bar".visible = false
	$"../Fight GUI/Fight Bar/Fight Dot".visible = true
	$"../Fight GUI/Light Attack Button".visible = true
	$"../Fight GUI/Heavy Attack Button".visible = true
	$"../Fight GUI/Attack Back Button".visible = true
	
	# Item GUI Stuffs
	$"../Item GUI".visible = false
	$"../Item GUI/Item Label".visible = true
	$"../Item GUI/Item Back Button".visible = true
	$"../Item GUI/Button Container".visible = true
	$"../Item GUI/You Button".visible = true
	$"../Item GUI/Noob Button".visible = true

func playerTurnChecker(isPlayerTurn):
	self.visible = isPlayerTurn
	$"../../General Text Label".visible = not isPlayerTurn
	if isPlayerTurn:
		resetBattleUI()
	
	if self.visible == false:
		for textboxChild in $"..".get_children():
			textboxChild.visible = false

func _on_run_button_pressed():
	var rng = RandomNumberGenerator.new()
	var runValue = rng.randi_range(1, 2)
	self.visible = false
	RunningAnimation.transition()
	await get_tree().create_timer(3).timeout
	RunningAnimation.on_running_transition_finished.emit()
	runResults(runValue)

func runResults(runValue):
	$"../Run GUI".visible = true
	if runValue % 2 == 1:
		$"../Run GUI/Run Results".text = "Run Successful :)"
		FadeTransition.transition()
		await FadeTransition.on_fade_transition_finished
		# End turn
		print("End turn")
	else:
		$"../Run GUI/Run Results".text = "Run unsuccessful :("
		await get_tree().create_timer(1).timeout
		BattleManager.turnCycle()

func _on_magic_button_pressed():
	self.visible = false
	$"../Magic GUI".visible = true

func _on_magic_back_button_pressed():
	$"../Magic GUI".visible = false
	self.visible = true

func _on_fight_button_pressed():
	self.visible = false
	$"../Fight GUI".visible = true

func _on_items_button_pressed():
	self.visible = false
	$"../Item GUI".visible = true
