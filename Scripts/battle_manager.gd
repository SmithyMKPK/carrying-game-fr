extends Node

var targetEnemy: Node = null
var currentMode: String = ""
var combatMode: String = ""
var RNG = RandomNumberGenerator.new()
var speedList = []
var currentTurnIndex = 0
var enemiesKilled = 0
var damageDealt = 0
var damageTaken = 0
signal enemy_targeted(enemy)
signal damage_finished(target, damage)
signal turn_declared(target)
signal turn_cycle_complete()
signal summon_attempt(target)
signal apply_noob_or_player_stat_effect(noobPlayer)
signal remove_noob_or_player_stat_effect(noobPlayer, effect)
signal arrive_at_status_effected_enemy(target, damage, effect)
signal finished_attack(attackName, fighterName)
signal attack_dodged(target)
signal stat_healed(noobPlayerEnemy, value, manaHP)
signal mana_attack_failed()

# Keeps the targeted enemy to determine current status effects, damage resistences, etc
func reportEnemyTargeted(enemy):
	targetEnemy = enemy
	emit_signal("enemy_targeted", enemy)

# For when the player decides to play stabby stabby
func meleedamageCalculator(time):
	var weaponUsed = Global.playerWeapon
	var weaponScaling = Global.playerAtkScaling
	var damage = 0.0
	var isCrit = critDamageCalculator()
	var didDodge = dodgedCalculator()
	var isHeavy = heavyLightBonus()
	var defenseMultiplier
	var critMultiplier = 1.5 if isCrit else 1.0
	var heavyMultiplier = 1.10 if isHeavy else 1.0
	var rngFactor = RNG.randf_range(0.95, 1.05)
	
	if didDodge:
		BattleTextAnimation.transition("dodged_animation")
		emit_signal("attack_dodged", targetEnemy)
		return
	if targetEnemy.statusEffects.has("Defense"):
		defenseMultiplier = 0.5
	else:
		defenseMultiplier = 1.0
	
	# Timingerror will take the absolute value of the distance between the player's click and the "sweet spot" of the attack
	var timingError = abs(time - 2.0)
	# TimingMinigameResults, by using clamp, always ensures that the value will always return as a value in between 0.01 and 1.0.
	var timingMinigameResults = clamp(1.0 - (timingError / 2.0), 0.01, 1.0)
	if weaponUsed != null:
		damage = snappedf((weaponUsed.atkPwr * weaponScaling) * timingMinigameResults * critMultiplier * heavyMultiplier * defenseMultiplier * rngFactor, 0.01)
		damageDealt = damage
		emit_signal("finished_attack", "heavy attack" if isHeavy == true else "light attack", "Player")
		emit_signal("damage_finished", targetEnemy, damage)
	else:
		emit_signal("finished_attack", "heavy attack" if isHeavy == true else "light attack", "Player")
		emit_signal("damage_finished", targetEnemy, damage)
		print("No weapon found")

# For when the mobs + noob decide to play stabby stabby
func npcMoveCalculator(selectedMove, atkScaling, target, npcName):
	var isCrit = critDamageCalculator()
	var didDodge = dodgedCalculator()
	var damage = 0.0
	var isBuffed = false
	
	if str(target) == "Player":
		if statChecker(Global.playerStatusEffects, "Defense"):
			isBuffed = true
	elif str(target) == "Noob":
		if statChecker(Global.npcStatusEffects, "Defense"):
			isBuffed = true
	var defenseMultiplier = 0.5 if isBuffed else 1.0
	var critMultiplier = 1.5 if isCrit else 1.0
	var rngFactor = RNG.randf_range(0.95, 1.05)
	
	match selectedMove["type"]:
		"Physical", "Elemental":
			if didDodge:
				emit_signal("attack_dodged", target)
				BattleTextAnimation.transition("dodged_animation")
				return
			damage = snappedf((atkScaling * selectedMove["damage"]) * critMultiplier * defenseMultiplier * rngFactor, 0.01)
			if str(npcName) != "Noob":
				damageTaken += damage
			else:
				damageDealt += damage
			
			if selectedMove["type"] == "Elemental":
				var elements = ["Burn", "Paralysis", "Poison"]
				var durations = {
					"Burn": 3,
					"Paralysis": 2,
					"Poison": 5
				}
				var chosenElementIndex = elementalEffectCalculator()
				if chosenElementIndex <= elements.size():
					var chosenElement = elements[chosenElementIndex]
					var spritePath = ""
					match chosenElement:
						"Burn":
							spritePath = "res://Assets/Burn Sprite.png"
						"Poison":
							spritePath = "res://Assets/Revamped Poison Sprite.png"
						"Paralysis":
							spritePath = "res://Assets/Paralysis Sprite.png"
					var duration = durations[chosenElement]
					if str(target) in ["Noob", "Player"]:
						emit_signal("apply_noob_or_player_stat_effect", target, chosenElement, duration, spritePath)
					else:
						target.applyStatusEffect(chosenElement, duration, spritePath)
			emit_signal("finished_attack", selectedMove["name"], npcName)
			emit_signal("damage_finished", target, damage)
		"Defense":
			if str(target) == "Noob":
				emit_signal("finished_attack", selectedMove["name"], target)
				emit_signal("apply_noob_or_player_stat_effect", target, "Defense", 2, "res://Assets/Shield.png")
			else:
				emit_signal("finished_attack", selectedMove["name"], target.enemyNameLabel.text)
				target.applyStatusEffect("Defense", 2, "res://Assets/Shield.png")
		"Special":
			match selectedMove["name"]:
				"Summon":
					emit_signal("finished_attack", selectedMove["name"], target.enemyNameLabel.text)
					emit_signal("summon_attempt", target)
				"Slash itself":
					emit_signal("finished_attack", selectedMove["name"], npcName)
					emit_signal("damage_finished", target, Global.DEFAULTNPCSTATS["HP"] * 0.1)

func statChecker(effects, effectName) -> bool:
	for effect in effects:
		if effect["name"] == effectName:
			return true
	return false

# LETS GO GAMBLING!!!
func critDamageCalculator() -> bool:
	var crit
	crit = RNG.randi_range(1, 24)
	if crit == 2:
		print("Critical hit!")
		return true
	else:
		return false

# LETS GO GAMBLING V2~
func dodgedCalculator() -> bool:
	var maxRoll = 12 if combatMode == "Light" else 8 # Change back to 8 when done debugging 
	var missValue = RNG.randi_range(1, maxRoll)
	var miss = (missValue == maxRoll)
	combatMode = ""
	if miss:
		return true
	return false

# LETS GO GAMBLING V3~
func elementalEffectCalculator() -> int:
	var chanceofGettingElement = RNG.randi_range(1, 40) # Change back to 100 when finished debugging
	var chosenElementIndex = RNG.randi_range(0, 2)
	if chanceofGettingElement <= 40: # 40 percent chance of proccing an effect
		return chosenElementIndex
	else:
		return 100 # Need a value that's greater than the amount of effects that will be in the game

func heavyLightBonus():
	if currentMode == "heavy":
		return true
	else:
		return false

func updateEffects(target):
	var effects = getStatusEffects(target)
	var stats
	var skipTurn = false
	if str(target) == "Player":
		stats = Global.DEFAULTPLAYERSTATS
	elif str(target) == "Noob":
		stats = Global.DEFAULTNPCSTATS
	else:
		stats = target.baseStats
	
	for effect in effects.duplicate(): # Duplicated to actually remove the few that are needed
		match effect["name"]:
			"Burn":
				var burnDmg = 0.05 * stats["HP"]
				emit_signal("arrive_at_status_effected_enemy", target, burnDmg, "burned")
			"Poison":
				var poisonDmg = 0.08 * stats["HP"]
				emit_signal("arrive_at_status_effected_enemy", target, poisonDmg, "poisoned")
			"Paralysis":
				skipTurn = true
				emit_signal("arrive_at_status_effected_enemy", target, null, "paralyzed")
			"HP UP":
				var healDmg = 0.2 * stats["HP"]
				emit_signal("arrive_at_status_effected_enemy", target, healDmg, "HP UP")
			"MP UP":
				var healDmg = 0.2 * stats["MP"]
				emit_signal("arrive_at_status_effected_enemy", target, healDmg, "MP UP")
		
		effect["turnPower"] -= 1
		if effect["turnPower"] <= 0:
			effects.erase(effect)
			if str(target) in ["Player", "Noob"]:
				emit_signal("remove_noob_or_player_stat_effect", str(target), effect["name"])
			else:
				target.removeStatusEffect(effect["name"])
	
	updateStatusData(target, effects)
	return skipTurn

# Getter for stat effects
func getStatusEffects(target):
	if str(target) == "Player":
		return Global.playerStatusEffects
	elif str(target) == "Noob":
		return Global.npcStatusEffects
	else:
		return target.statusEffects

# Setter for stat effects
func updateStatusData(target, newEffects):
	if str(target) == "Player":
		Global.playerStatusEffects = newEffects
	elif str(target) == "Noob":
		Global.npcStatusEffects = newEffects
	else:
		target.statusEffects = newEffects

func sortBySpeed(a, b):
	return b["speed"] < a["speed"]
func turnDecider(enemyList):
	var turnOrder = []
	
	# Appending speed for the Player + NPC
	turnOrder.append({"speed": Global.playerCurrentStats["Speed"], "actor": "Player"})
	turnOrder.append({"speed": Global.npcCurrentStats["Speed"], "actor": "Noob"})
	
	# Appending speed for each enemy
	for enemy in enemyList:
		turnOrder.append({"speed": enemy.currentStats["Speed"], "actor": enemy})
	
	# Use sort_custom to organize which terms are the slowest
	turnOrder.sort_custom(sortBySpeed)
	speedList = turnOrder

func turnCycle():
	if currentTurnIndex >= len(speedList):
		currentTurnIndex = 0 # Effectively starts a new round
		emit_signal("turn_cycle_complete")
	var currentTurn = speedList[currentTurnIndex]["actor"]
	if currentTurn is Control:
		emit_signal("turn_declared", currentTurn)
	elif currentTurn == "Player":
		emit_signal("turn_declared", "Player")
	elif currentTurn == "Noob":
		emit_signal("turn_declared", "Noob")
	else:
		print("No clue what this is dumbo")
	
	currentTurnIndex += 1

func noobTurnCalculator(RandomNum, target):
	var noob = load("res://Enemies/noob.tres")
	var wepPower = Global.npcWeapon.atkPwr if Global.npcWeapon != null else 0
	
	RandomNum = 55
	
	# Establishes chances for moves
	if RandomNum >= 1 && RandomNum < 50:
		npcMoveCalculator(noob.moves[0], wepPower, target, "Noob") # noob.moves[0] = "Slash"
	elif RandomNum >= 50 && RandomNum < 75:
		if manaCalculator("Noob", 10) == true:
			npcMoveCalculator(noob.moves[1], wepPower, target, "Noob") # noob.moves[1] = "Elemental Slash"
		else:
			return
	elif RandomNum >= 75 && RandomNum < 95:
		npcMoveCalculator(noob.moves[2], null, "Noob", "Noob") # noob.moves[2] = "Defend"
	else:
		npcMoveCalculator(noob.moves[3], null, "Noob", "Noob") # noob.moves[3] = "Attack itself"

func manaCalculator(noobPlayer, manaValue):
	var stats = Global.npcCurrentStats if noobPlayer == "Noob" else Global.playerCurrentStats
	stats["MP"] -= manaValue
	if stats["MP"] >= 0:
		emit_signal("stat_healed", noobPlayer, manaValue, "Mana") 
		return true
	stats["MP"] += manaValue
	emit_signal("mana_attack_failed")
	return false

func healParty(target):
	if target == "Player" || target == "Noob":
		Global.playerCurrentStats["HP"] = Global.DEFAULTPLAYERSTATS["HP"]
		Global.npcCurrentStats["HP"] = Global.DEFAULTNPCSTATS["HP"]
		emit_signal("stat_healed", target, null, "HP") # Set to null because healParty heals one person of used by an enemy and everyone if used by the player.
	else:
		emit_signal("stat_healed", target, target.baseStats["HP"], "HP")

func magicAttackDamageCalculator(magicAttack, enemyList):
	var damage = 0.0
	var isCrit = critDamageCalculator()
	var didDodge = dodgedCalculator()
	var defenseMultiplier
	var critMultiplier = 1.5 if isCrit else 1.0
	var rngFactor = RNG.randf_range(0.95, 1.05)
	var enemyTargets = enemyList
	var listofDamage = []
	
	if enemyTargets == null:
		if didDodge:
			BattleTextAnimation.transition("dodged_animation")
			emit_signal("attack_dodged", targetEnemy)
			return
		if targetEnemy.statusEffects.has("Defense"):
			defenseMultiplier = 0.5
		else:
			defenseMultiplier = 1.0
	else: # Hardcoded solution for specific Heavens Wrath
		for enemy in enemyTargets:
			if enemy.statusEffects.has("Defense"):
				defenseMultiplier = 0.5
			else:
				defenseMultiplier = 1.0
			damage = snappedf(30 * critMultiplier * defenseMultiplier * RNG.randf_range(0.95, 1.05), 0.01)
			damageDealt += damage
			listofDamage.append(damage)
		emit_signal("finished_attack", magicAttack, "Player")
		emit_signal("damage_finished", enemyTargets, listofDamage) # Hard-code an all enemies solution
		return 
	match magicAttack:
		"Judgement":
			damage = snappedf(55 * critMultiplier * defenseMultiplier * rngFactor, 0.01)
			damageDealt += damage
			emit_signal("finished_attack", magicAttack, "Player")
			emit_signal("damage_finished", targetEnemy, damage)

# Post battle
func neededXPCalculator(level):
	var npcNeededXP = level * 150
	return npcNeededXP
