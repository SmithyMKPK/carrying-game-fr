extends Node2D

@onready var enemyContainer = $EnemyContainer
@onready var mainMenuGUI = $"Battle UI/Player Textbox/Main Menu GUI"
@onready var fightUI = $"Battle UI/Player Textbox/Fight GUI"
@onready var itemUI = $"Battle UI/Player Textbox/Item GUI"
@onready var weaponPopup = $"debug_battle_popup/Popup/Weapon Popup"
@onready var itemPopup = $"debug_battle_popup/Popup/Item Popup"

var enemyList = []
var enemyScene = preload("res://Scenes/enemy_scene.tscn")
var RNG = RandomNumberGenerator.new()

func _ready():
	BattleManager.connect("turn_cycle_complete", Callable(self, "_on_turn_cycle_complete"))
	BattleManager.connect("damage_finished", Callable(self, "_on_damage_finished"))
	BattleManager.connect("turn_declared", Callable(self, "_on_turn_declared"))
	BattleManager.connect("summon_attempt", Callable(self, "_on_summon_attempt"))
	BattleManager.connect("apply_noob_or_player_stat_effect", Callable(self, "_on_apply_noob_or_player_stat_effect"))
	BattleManager.connect("noob_select_move", Callable(self, "_on_noob_select_move"))
	BattleManager.connect("remove_noob_or_player_stat_effect", Callable(self, "_on_remove_noob_or_player_stat_effect"))
	BattleManager.connect("attack_dodged", Callable(self, "_on_attack_dodged"))
	BattleManager.connect("arrive_at_paralyzed_enemy", Callable(self, "_on_arrive_at_paralyzed_enemy"))
	BattleManager.connect("arrive_at_poison_burn_enemy", Callable(self, "_on_arrive_at_poison_burn_enemy"))
	fightUI.connect("attack_mode_selected", Callable(self, "_on_attack_mode_selected"))
	fightUI.connect("attack_phase_cancelled", Callable(self, "_on_attack_phase_cancelled"))
	itemUI.connect("item_used_on_target", Callable(self, "_on_item_used"))
	
	# LETS GET THIS BATTLE STARTED!!!!!!!!!
	BattleManager.turnDecider(enemyList)
	BattleManager.turnCycle()

func _on_summon_enemy_button_pressed():
	if enemyContainer.get_child_count() != 4:
		var enemy = enemyScene.instantiate()
		enemyContainer.add_child(enemy)
		enemy.configure("Debug Enemy")
		enemyList.append(enemy)
		enemy.connect("finished_applying_stats", Callable(self, "_on_finished_applying_stats"))
		enemy.connect("error_in_attack", Callable(self, "_on_error_in_attack"))
		enemy.connect("chosen_attack", Callable(self, "_on_chosen_attack"))
		BattleManager.turnDecider(enemyList)

func _on_attack_mode_selected(mode):
	BattleManager.currentMode = mode
	if enemyContainer.get_child_count() > 0:
		for enemy in enemyContainer.get_children():
			enemy.activateTargetingMode()
	else:
		print("No enemies on the field!")

func _on_attack_phase_cancelled():
	if enemyContainer.get_child_count() > 0:
		for enemy in enemyContainer.get_children():
			enemy.deactivateTargetingMode()
	else:
		print("No enemies on the field!")

func _on_damage_finished(target, damage):
	match target:
		"Player":
			$"Battle UI/Lvl50Char Panel".updateHPBar(damage)
			$"Battle UI/General Text Label".setText("Damage", damage, "Player", null)
			await get_tree().create_timer(3).timeout
			BattleManager.turnCycle()
		"Noob":
			$"Battle UI/Lvl1Char Panel".updateHPBar(damage)
			$"Battle UI/General Text Label".setText("Damage", damage, "Noob", null)
			await get_tree().create_timer(3).timeout
			BattleManager.turnCycle()
		_:
			for enemy in enemyContainer.get_children():
				if enemy == target:
					enemy.updateEnemyProgressBar(damage)
					enemy.damageDealtLabel.visible = true
					enemy.damageDealtLabel.text = str(damage)
					await get_tree().create_timer(3).timeout
					$"Battle UI/Player Textbox/Fight GUI/Fight Bar/Fight Dot/AnimationPlayer".stop()
					enemy.damageDealtLabel.visible = false
					BattleManager.turnCycle()

func _on_set_player_weapon_button_pressed():
	$debug_battle_popup.visible = true
	weaponPopup._on_weapon_popup_pressed("Player")

func _on_set_noob_weapon_button_pressed():
	$debug_battle_popup.visible = true
	weaponPopup._on_weapon_popup_pressed("Noob")

func _on_give_item_button_pressed():
	$debug_battle_popup.visible = true
	itemPopup._on_item_popup_pressed()

func _on_item_used(target, itemInfo):
	if itemInfo.turnPower > 0:
		BattleManager.applyItemEffect(itemInfo, target)
		itemUI.showStatusEffect(itemInfo)
	else:
		var result = BattleManager.applyItemEffect(itemInfo, target)

func _on_turn_declared(person):
	if person is Control:
		mainMenuGUI.playerTurnChecker(false)
		BattleManager.updateEffects(person)
		print("ENEMY TURN")
		person.chooseAttack()
	elif person == "Player":
		mainMenuGUI.playerTurnChecker(true)
		BattleManager.updateEffects(person)
		print("PLAYER TURN")
	elif person == "Noob":
		mainMenuGUI.playerTurnChecker(false)
		print("NOOB TURN")
		BattleManager.updateEffects(person)
		BattleManager.noobTurnCalculator(50, noobSelectEnemy())
	else:
		print("Unknown turn holder: ", person)

func _on_summon_attempt(target):
	if enemyContainer.get_child_count() != 4:
		var enemy = enemyScene.instantiate()
		var enemyName = target.get_node("Enemy Sprite/Enemy Name")
		enemyContainer.add_child(enemy)
		enemy.configure(enemyName.text)
		enemy.connect("finished_applying_stats", Callable(self, "_on_finished_applying_stats"))
		enemy.connect("error_in_attack", Callable(self, "_on_error_in_attack"))
		enemy.connect("chosen_attack", Callable(self, "_on_chosen_attack"))
		enemyList.append(enemy)
		await get_tree().create_timer(3).timeout
		BattleManager.turnCycle()
	else:
		$"Battle UI/General Text Label".setText("Failed", null, null, "Max enemies reached")
		await get_tree().create_timer(3).timeout
		BattleManager.turnCycle()

func _on_turn_cycle_complete():
	BattleManager.turnDecider(enemyList)

func _on_finished_applying_stats():
	BattleManager.turnCycle()

func _on_error_in_attack(effect):
	$"Battle UI/General Text Label".setText("Failed", null, effect, "Already equipped stat")
	await get_tree().create_timer(3).timeout
	BattleManager.turnCycle()

func _on_chosen_attack(attack, enemyName):
	$"Battle UI/General Text Label".setText("Announce Attack", null, enemyName, attack["name"])

func noobSelectEnemy():
	var enemies = enemyContainer.get_children()
	var randomEnemy = RNG.randi_range(0, len(enemies) - 1)
	var selectedEnemy = enemies[randomEnemy]
	return selectedEnemy

func _on_apply_noob_or_player_stat_effect(noobPlayer, effect, turnPower, icon):
	var newEffect = {
	"name":  effect,
	"turnPower": turnPower,
	"icon": load(icon)
	}
	if noobPlayer == "Noob":
		Global.npcStatusEffects.append(newEffect)
		updatePlayerNoobStatusIcons("Noob")
	elif noobPlayer == "Player":
		Global.playerStatusEffects.append(newEffect)
		updatePlayerNoobStatusIcons("Player")
	await get_tree().create_timer(3).timeout
	BattleManager.turnCycle()

func updatePlayerNoobStatusIcons(noobPlayer):
	var container = $"Battle UI/Noob Status Effects" if noobPlayer == "Noob" else $"Battle UI/Player Status Effects"
	var statusEffects = Global.playerStatusEffects if noobPlayer == "Player" else Global.npcStatusEffects
	for child in container.get_children():
		child.queue_free()
	
	for effect in statusEffects:
		var icon = TextureRect.new()
		icon.texture = effect["icon"]
		icon.name = effect["name"]
		icon.tooltip_text = str(effect["turnPower"]) + " turns left"
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		container.add_child(icon)


func _on_noob_select_move(attack):
	$"Battle UI/General Text Label".setText("Announce Attack", null, "Noob", attack["name"])

func _on_remove_noob_or_player_stat_effect(playerNoob, effect):
	if playerNoob == "Player":
		if $"Battle UI/Player Status Effects".has_node(effect):
			$"Battle UI/Player Status Effects".get_node(effect).queue_free()
	else:
		if $"Battle UI/Noob Status Effects".has_node(effect):
			$"Battle UI/Noob Status Effects".get_node(effect).queue_free()

func _on_attack_dodged():
	await get_tree().create_timer(3).timeout
	BattleManager.turnCycle()

func _on_arrive_at_paralyzed_enemy(target):
	$"Battle UI/General Text Label".setText("Paralysis Announcement", null, target, null)
	await get_tree().create_timer(3).timeout
	BattleManager.turnCycle()

func _on_arrive_at_poison_burn_enemy(target, damage, burnPoison):
	if str(target) == "Noob":
		$"Battle UI/Lvl1Char Panel".updateHPBar(damage)
	elif str(target) == "Player":
		$"Battle UI/Lvl50Char Panel".updateHPBar(damage)
	else:
		target.updateEnemyProgressBar(damage)
	await get_tree().create_timer(1).timeout
	$"Battle UI/General Text Label".setText("Burn / Poison Announcement", damage, target, burnPoison)
