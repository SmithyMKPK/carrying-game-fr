extends Node2D

@onready var enemyContainer = $EnemyContainer
@onready var mainMenuGUI = $"Battle UI/Player Textbox/Main Menu GUI"
@onready var fightUI = $"Battle UI/Player Textbox/Fight GUI"
@onready var itemUI = $"Battle UI/Player Textbox/Item GUI"
@onready var magicUI = $"Battle UI/Player Textbox/Magic GUI"
@onready var weaponPopup = $"debug_battle_popup/Popup/Weapon Popup"
@onready var itemPopup = $"debug_battle_popup/Popup/Item Popup"

var enemyList = []
var enemyScene = preload("res://Scenes/enemy_scene.tscn")
var RNG = RandomNumberGenerator.new()
var enemiesKilled = 0
var xpEarned = 0

func _ready():
	BattleManager.connect("turn_cycle_complete", Callable(self, "_on_turn_cycle_complete"))
	BattleManager.connect("damage_finished", Callable(self, "_on_damage_finished"))
	BattleManager.connect("turn_declared", Callable(self, "_on_turn_declared"))
	BattleManager.connect("summon_attempt", Callable(self, "_on_summon_attempt"))
	BattleManager.connect("apply_noob_or_player_stat_effect", Callable(self, "_on_apply_noob_or_player_stat_effect"))
	BattleManager.connect("remove_noob_or_player_stat_effect", Callable(self, "_on_remove_noob_or_player_stat_effect"))
	BattleManager.connect("attack_dodged", Callable(self, "_on_attack_dodged"))
	BattleManager.connect("arrive_at_status_effected_enemy", Callable(self, "_on_arrive_at_status_effected_enemy"))
	BattleManager.connect("finished_attack", Callable(self, "_on_finished_attack"))
	BattleManager.connect("stat_healed", Callable(self, "_on_stat_healed"))
	BattleManager.connect("mana_attack_failed", Callable(self, "_on_mana_attack_failed"))
	fightUI.connect("turn_on_enemy_buttons", Callable(self, "_on_turn_on_enemy_buttons"))
	fightUI.connect("attack_phase_cancelled", Callable(self, "_on_attack_phase_cancelled"))
	itemUI.connect("item_used_on_target", Callable(self, "_on_item_used"))
	magicUI.connect("start_magic_attack", Callable(self,"_on_start_magic_attack"))
	magicUI.connect("turn_on_enemy_buttons", Callable(self, "_on_turn_on_enemy_buttons"))
	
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
		BattleManager.turnDecider(enemyList)

func _on_turn_on_enemy_buttons(mode):
	if mode != null:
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
	var targetIndex = 0
	match target:
		"Player":
			await $"Battle UI/General Text Label".move_dialogue_finished
			$"Battle UI/Lvl50Char Panel".updateHPBar(damage)
			$"Battle UI/General Text Label".setText("Damage", damage, "Player", null)
			await get_tree().create_timer(3).timeout
		"Noob":
			await $"Battle UI/General Text Label".move_dialogue_finished
			$"Battle UI/Lvl1Char Panel".updateHPBar(damage)
			$"Battle UI/General Text Label".setText("Damage", damage, "Noob", null)
			await get_tree().create_timer(3).timeout
		_:
			if is_instance_valid(target):
				for enemy in enemyContainer.get_children():
					if enemy == target:
						await $"Battle UI/General Text Label".move_dialogue_finished
						enemy.updateEnemyProgressBar(damage)
						enemy.damageDealtLabel.visible = true
						enemy.damageDealtLabel.text = str(damage)
						await get_tree().create_timer(3).timeout
						$"Battle UI/Player Textbox/Fight GUI/Fight Bar/Fight Dot/AnimationPlayer".stop()
						enemy.damageDealtLabel.visible = false
						if enemy.progressBar.value <= 0:
							clearDeadEnemy(target)
			else:
				await $"Battle UI/General Text Label".move_dialogue_finished
				$"Battle UI/Player Textbox/Fight GUI/Fight Bar/Fight Dot/AnimationPlayer".stop()
				for enemy in target:
					enemy.updateEnemyProgressBar(damage[targetIndex])
					enemy.damageDealtLabel.visible = true
					enemy.damageDealtLabel.text = str(damage[targetIndex])
					await get_tree().create_timer(3).timeout
					if enemy.progressBar.value <= 0:
						clearDeadEnemy(enemy)
					enemy.damageDealtLabel.visible = false
					targetIndex += 1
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

func _on_turn_declared(person):
	var skip = BattleManager.updateEffects(person)
	if person is Control:
		mainMenuGUI.playerTurnChecker(false)
		if skip:
			return
		print("ENEMY TURN")
		person.chooseAttack()
	elif person == "Player":
		mainMenuGUI.playerTurnChecker(true)
		if skip:
			return
		print("PLAYER TURN")
	elif person == "Noob":
		mainMenuGUI.playerTurnChecker(false)
		if skip:
			return
		print("NOOB TURN")
		BattleManager.noobTurnCalculator(randi_range(1, 100), noobSelectEnemy())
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
	var statusEffects = {}
	statusEffects = {"Noob": Global.npcStatusEffects, "Player": Global.playerStatusEffects}
	
	# Checks if the effect already exists
	if noobPlayer != "Both":
		for effectName in statusEffects[noobPlayer]:
			if effectName["name"] == effect:
				statusEffects.erase(effectName)
				_on_error_in_attack(effectName)
				return
	else:
		for effectName in statusEffects["Noob"]:
			if effectName["name"] == effect:
				statusEffects.erase(effectName)
				_on_error_in_attack(effectName)
				return
		for effectName in statusEffects["Player"]:
			if effectName["name"] == effect:
				statusEffects.erase(effectName)
				_on_error_in_attack(effectName)
				return
	
	var newEffect = {
	"name":  effect,
	"turnPower": turnPower,
	"icon": load(icon)
	}
	if noobPlayer == "Noob":
		Global.npcStatusEffects.append(newEffect)
		await $"Battle UI/General Text Label".move_dialogue_finished
		updatePlayerNoobStatusIcons("Noob")
		await get_tree().create_timer(3).timeout
	elif noobPlayer == "Player":
		Global.playerStatusEffects.append(newEffect)
		await $"Battle UI/General Text Label".move_dialogue_finished
		updatePlayerNoobStatusIcons("Player")
		await get_tree().create_timer(3).timeout
	else:
		Global.playerStatusEffects.append(newEffect)
		Global.npcStatusEffects.append(newEffect)
		updatePlayerNoobStatusIcons("Player")
		updatePlayerNoobStatusIcons("Noob")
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

func _on_remove_noob_or_player_stat_effect(playerNoob, effect):
	if playerNoob == "Player":
		if $"Battle UI/Player Status Effects".has_node(effect):
			$"Battle UI/Player Status Effects".get_node(effect).queue_free()
	else:
		if $"Battle UI/Noob Status Effects".has_node(effect):
			$"Battle UI/Noob Status Effects".get_node(effect).queue_free()

func _on_attack_dodged(target):
	var targetName = target
	if str(target) != "Player" and str(target) != "Noob":
		targetName = target.enemyNameLabel.text
	mainMenuGUI.playerTurnChecker(false)
	$"Battle UI/General Text Label".setText("Dodge Announcement", null, targetName, null)
	$"Battle UI/Player Textbox/Fight GUI/Fight Bar/Fight Dot/AnimationPlayer".stop()
	await get_tree().create_timer(3).timeout
	BattleManager.turnCycle()

func _on_arrive_at_status_effected_enemy(target, damage, effect):
	match effect:
		"paralyzed":
			if str(target) != "Player":
				$"Battle UI/General Text Label".setText("Paralysis Announcement", null, target.enemyNameLabel.text if str(target) != "Noob" else "Noob", null)
				await get_tree().create_timer(3).timeout
				BattleManager.turnCycle()
			else:
				mainMenuGUI.playerTurnChecker(false)
				$"Battle UI/General Text Label".setText("Paralysis Announcement", null, "You", null)
				await get_tree().create_timer(3).timeout
				BattleManager.turnCycle()
		"burned", "poisoned":
			if str(target) == "Noob":
				Global.npcCurrentStats["HP"] -= damage
				$"Battle UI/Lvl1Char Panel".updateHPBar(damage)
			elif str(target) == "Player":
				Global.playerCurrentStats["HP"] -= damage
				$"Battle UI/Lvl50Char Panel".updateHPBar(damage)
			else:
				target.currentStats["HP"] -= damage
				target.updateEnemyProgressBar(damage)
				$"Battle UI/General Text Label".setText("Burn / Poison Announcement", damage, target, effect)
		"HP UP", "MP UP":
			if str(target) == "Noob":
				Global.npcCurrentStats["HP" if effect == "HP UP" else "MP"] += damage
				if Global.npcCurrentStats["HP" if effect == "HP UP" else "MP"] > Global.DEFAULTNPCSTATS["HP" if effect == "HP UP" else "MP"]:
					Global.npcCurrentStats["HP" if effect == "HP UP" else "MP"] = Global.DEFAULTNPCSTATS["HP" if effect == "HP UP" else "MP"]
				if effect == "HP UP":
					$"Battle UI/Lvl1Char Panel".updateHPBar(damage * -1)
				else:
					$"Battle UI/Lvl1Char Panel".updateManaBar(damage * -1)
			elif str(target) == "Player":
				print(Global.playerCurrentStats["MP"])
				Global.playerCurrentStats["HP" if effect == "HP UP" else "MP"] += damage
				print(Global.playerCurrentStats["MP"])
				if Global.playerCurrentStats["HP" if effect == "HP UP" else "MP"] > Global.DEFAULTPLAYERSTATS["HP" if effect == "HP UP" else "MP"]:
					Global.playerCurrentStats["HP" if effect == "HP UP" else "MP"] = Global.DEFAULTPLAYERSTATS["HP" if effect == "HP UP" else "MP"]
				$"Battle UI/Lvl50Char Panel".updateHPBar(damage * - 1)
				if effect == "HP UP":
					$"Battle UI/Lvl50Char Panel".updateHPBar(damage * -1)
				else:
					$"Battle UI/Lvl50Char Panel".updateManaBar(damage * -1)
			else:
				target.currentStats["HP" if effect == "HP UP" else "MP"] += damage
				if target.currentStats["HP" if effect == "HP UP" else "MP"] > target.baseStats["HP" if effect == "HP UP" else "MP"]:
					target.currentStats["HP" if effect == "HP UP" else "MP"] = target.baseStats["HP" if effect == "HP UP" else "MP"]
				target.updateEnemyProgressBar(damage)

func _on_debug_battle_popup_visibility_changed():
	var isVisible = $"debug_battle_popup".visible
	for child in $"Button Container".get_children():
		if child is Button:
			child.disabled = isVisible

func _on_item_used(target, itemInfo):
	var stats = Global.playerCurrentStats if target == "Player" else Global.npcCurrentStats
	var baseStats = Global.DEFAULTPLAYERSTATS if target == "Player" else Global.DEFAULTNPCSTATS
	var itemType = itemInfo.type
	var turnPower = itemInfo.turnPower
	var itemPower = itemInfo.itemPower
	
	if itemType == "HP":
		stats["HP"] += itemPower
		if stats["HP"] > baseStats["HP"]:
			stats["HP"] = baseStats["HP"] 
	else:
		stats["MP"] += itemPower
		if stats["MP"] > baseStats["MP"]:
			stats["MP"] = baseStats["MP"]
	
	if turnPower > 0:
		$"Battle UI/General Text Label".setText("Heal Announcement", itemPower, target, itemType)
		_on_apply_noob_or_player_stat_effect(target, "MP UP" if itemType == "MP" else "HP UP", turnPower, "res://Assets/HP Up Icon.png" if itemType == "HP" else "res://Assets/MP UP Icon.png")
		return
	$"Battle UI/General Text Label".setText("Heal Announcement", itemPower, target, itemType)
	_on_stat_healed(target, itemPower * -1, "Mana")
	await get_tree().create_timer(3).timeout
	BattleManager.turnCycle()

func _on_finished_attack(attackName, fighterName):
	mainMenuGUI.playerTurnChecker(false)
	$"Battle UI/General Text Label".setText("Announce Attack", null, fighterName, attackName)

func _on_stat_healed(noobPlayerTarget, value, manaHP):
	var mpBar = $"Battle UI/Lvl1Char Panel" if str(noobPlayerTarget) == "Noob" else $"Battle UI/Lvl50Char Panel"
	if manaHP == "Mana":
		mpBar.updateManaBar(value)
		return
	if manaHP == "HP":
		match noobPlayerTarget:
			"Player", "Noob":
				$"Battle UI/Lvl1Char Panel".updateHPBar(Global.DEFAULTNPCSTATS["HP"] * -1) # -1 is used in both because updateHPBar is defaulted to subtract
				$"Battle UI/Lvl50Char Panel".updateHPBar(Global.DEFAULTPLAYERSTATS["HP"] * -1)
	await get_tree().create_timer(3).timeout
	BattleManager.turnCycle()

func _on_start_magic_attack(magicAttack):
	match magicAttack:
		"Divine Healing":
			if BattleManager.manaCalculator("Player", randi_range(30, 35)) == true:
				mainMenuGUI.playerTurnChecker(false)
				$"Battle UI/General Text Label".setText("Announce Attack", null, "Player", magicAttack)
				await $"Battle UI/General Text Label".move_dialogue_finished
				BattleManager.healParty("Player")
			else:
				return
		"Judgement":
			if BattleManager.manaCalculator("Player", 20) == true:
				BattleManager.magicAttackDamageCalculator(magicAttack, null)
			else:
				return
		"Heavens Wrath":
			if BattleManager.manaCalculator("Player", randi_range(40, 45)) == true:
				BattleManager.magicAttackDamageCalculator(magicAttack, enemyList)
			else:
				return
		"Sacred Mana Spring":
			if BattleManager.manaCalculator("Player", 25) == true:
				$"Battle UI/General Text Label".setText("Announce Attack", null, "Player", "Sacred Mana Spring")
				mainMenuGUI.playerTurnChecker(false)
				await $"Battle UI/General Text Label".move_dialogue_finished
				_on_apply_noob_or_player_stat_effect("Both", "MP UP", 5, "res://Assets/MP UP Icon.png")

func _on_mana_attack_failed():
	$"Battle UI/General Text Label".setText("Failed", null, null, "not enough Mana!")

func clearDeadEnemy(enemy):
	enemyList.erase(enemy)
	enemiesKilled += 1
	enemy.dropItem()
	xpEarned += enemy.enemyData.xp
	enemy.queue_free()
	BattleManager.turnDecider(enemyList)


func _on_end_battle_button_pressed():
	BattleManager.enemiesKilled = enemiesKilled
	$"Battle UI/Victory UI".visible = true
	Global.npcXP += xpEarned
