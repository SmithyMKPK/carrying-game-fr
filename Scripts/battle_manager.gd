extends Node

var targetEnemy: Node = null
var currentMode: String = ""
var combatMode: String = ""
var RNG = RandomNumberGenerator.new()
var speedList = []
var currentTurnIndex = 0
signal enemy_targeted(enemy)
signal damage_finished(target, damage)
signal turn_declared(target)
signal turn_cycle_complete()
signal summon_attempt(target)
signal noob_select_move(move)
signal apply_noob_or_player_stat_effect(noobPlayer)
signal remove_noob_or_player_stat_effect(noobPlayer, effect)
signal arrive_at_paralyzed_enemy(target)
signal arrive_at_poison_burn_enemy(target, damage, burnPoison)
signal attack_dodged()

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
		emit_signal("attack_dodged")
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
		emit_signal("damage_finished", targetEnemy, damage)
	else:
		emit_signal("damage_finished", targetEnemy, damage)
		print("No weapon found")

# For when the mobs + noob decide to play stabby stabby
func npcMoveCalculator(selectedMove, atkScaling, target):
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
				BattleTextAnimation.transition("dodged_animation")
				emit_signal("attack_dodged")
				return
			damage = snappedf((atkScaling * selectedMove["Damage"]) * critMultiplier * defenseMultiplier * rngFactor, 0.01)
			
			if selectedMove["type"] == "Elemental":
				var elements = ["Burn", "Paralysis", "Poison"]
				var durations = {
					"Burn": 3,
					"Paralysis": 2,
					"Poison": 5
				}
				var chosenElementIndex = elementalEffectCalculator()
				if chosenElementIndex < elements.size():
					var chosenElement = elements[chosenElementIndex]
					var spritePath = ""
					match chosenElement:
						"Burn":
							spritePath = "res://Assets/Burn Sprite.png"
						"Poison":
							spritePath = "res://Assets/Poison Sprite.png"
						"Paralysis":
							spritePath = "res://Assets/Paralysis Sprite.png"
					var duration = durations[chosenElement]
					if str(target) in ["Noob", "Player"]:
						emit_signal("apply_noob_or_player_stat_effect", target, chosenElement, duration, spritePath)
					else:
						target.applyStatusEffect(chosenElement, duration, spritePath)
			emit_signal("damage_finished", target, damage)
		"Defense":
			if str(target) == "Noob":
				emit_signal("apply_noob_or_player_stat_effect", target, "Defense", 2, "res://Assets/Shield.png")
			else:
				target.applyStatusEffect("Defense", 2, "res://Assets/Shield.png")
		"Special":
			if selectedMove["name"] == "Summon":
				emit_signal("summon_attempt", target)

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
	var maxRoll = 12 if combatMode == "Light" else 8
	var missValue = RNG.randi_range(1, maxRoll)
	var miss = (missValue == maxRoll)
	combatMode = ""
	if miss:
		return true
	return false

# LETS GO GABLING V3~
func elementalEffectCalculator() -> int:
	var chanceofGettingElement = RNG.randi_range(1, 100)
	var chosenElementIndex = RNG.randi_range(0, 2)
	if chanceofGettingElement <= 40: # 40 percent chance of proccing an effect
		return chosenElementIndex
	else:
		return 100 # Need a value that's greater than the amount of effects that will be in the game

func heavyLightBonus():
	if currentMode == "Heavy":
		return true
	else:
		return false

func updateEffects(target):
	var effects = getStatusEffects(target)
	var stats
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
				stats["HP"] -= burnDmg
				emit_signal("arrive_at_poison_burn_enemy", target, burnDmg, "burned")
			"Poison":
				var poisonDmg = 0.08 * stats["HP"]
				stats["HP"] -= poisonDmg
				emit_signal("arrive_at_poison_burn_enemy", target, poisonDmg, "poisoned")
			"Paralysis":
				emit_signal("arrive_at_paralyzed_enemy", target)
		
		effect["turnPower"] -= 1
		if effect["turnPower"] <= 0:
			effects.erase(effect)
			if str(target) in ["Player", "Noob"]:
				emit_signal("remove_noob_or_player_stat_effect", str(target), effect["name"])
			else:
				target.removeStatusEffect(effect["name"])
	
	updateStatusData(target, effects)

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
	
	print("CURRENT TURN ORDER:")
	for entry in turnOrder:
		print("Actor: ", entry["actor"], " Speed: ", entry["speed"])
	
	speedList = turnOrder

func turnCycle():
	if currentTurnIndex >= speedList.size():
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
	var noob = EnemyIndex.enemies["Noob"]
	var wepPower = Global.npcWeapon.atkPwr if Global.npcWeapon != null else 0
	# Establishes chances for moves
	if RandomNum >= 1 && RandomNum < 50:
		npcMoveCalculator(noob.moves[0], wepPower, target) # noob.moves[0] = "Slash"
		emit_signal("noob_select_move", noob.moves[0])
	elif RandomNum >= 50 && RandomNum < 75:
		npcMoveCalculator(noob.moves[1], wepPower, target) # noob.moves[1] = "Elemental Slash"
		emit_signal("noob_select_move", noob.moves[1])
	elif RandomNum >= 75 && RandomNum < 95:
		npcMoveCalculator(noob.moves[2], null, "Noob") # noob.moves[2] = "Defend"
		emit_signal("noob_select_move", noob.moves[2])
	else:
		npcMoveCalculator(noob.moves[3], null, "Noob") # noob.moves[3] = "Attack itself"
		emit_signal("noob_select_move", noob.moves[3])

# Post battle / enemy defeated function to be called/worked on WAY later
func neededXPCalculator(level):
	var npcNeededXP = level * 100
	return npcNeededXP
