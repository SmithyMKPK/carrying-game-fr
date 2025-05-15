extends Control

func _ready():
	$"../Run GUI/Run Results".text = ""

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
		# End turn
		print("End turn")

func _on_magic_button_pressed():
	self.visible = false
	$"../Magic GUI".visible = true

func _on_magic_back_button_pressed():
	$"../Magic GUI".visible = false
	self.visible = true

func _on_fight_button_pressed():
	self.visible = false
	$"../Fight GUI".visible = true
