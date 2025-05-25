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

# Keeps the targeted enemy to determine current status effects, damage resistences, etc
func reportEnemyTargeted(enemy):
	targetEnemy = enemy
	emit_signal("enemy_targeted", enemy)

# For when the player decides to play stabby stabby
func meleedamageCalculator(time):
	var weaponUsed = Global.playerWeapon
	var weaponScaling = Global.playerAtkScaling
	var damage = 0.0
	
	# Timingerror will take the absolute value of the distance between the player's click and the "sweet spot" of the attack
	var timingError = abs(time - 2.0)
	# TimingMinigameResults, by using clamp, always ensures that the value will always return as a value in between 0.01 and 1.0.
	var timingMinigameResults = clamp(1.0 - (timingError / 2.0), 0.01, 1.0)
	if weaponUsed != null:
		damage = snappedf((weaponUsed.atkPwr * weaponScaling) * timingMinigameResults * critDamageCalculator() * heavyLightBonus() * dodgedCalculator() * RNG.randf_range(0.95, 1.05), 0.01)
		print(damage)
		emit_signal("damage_finished", targetEnemy, damage)
	else:
		emit_signal("damage_finished", targetEnemy, damage)
		print("No weapon found")

# For when the mobs + noob decide to play stabby stabby
func npcMoveCalculator(selectedMove, atkScaling, target):
	var damage = 0.0
	match selectedMove["type"]:
		"Physical":
			var isBuffed
			if str(target) == "Player":
				if statChecker(Global.playerStatusEffects, "Defense"):
					isBuffed = true
			elif str(target) == "Noob":
				if statChecker(Global.npcStatusEffects, "Defense"):
					isBuffed = true
			var defenseMultiplier = 0.5 if isBuffed else 1.0
			damage = snappedf((atkScaling * selectedMove["Damage"]) * critDamageCalculator() * dodgedCalculator() * defenseMultiplier * RNG.randf_range(0.95, 1.05), 0.01)
			print(damage)
			emit_signal("damage_finished", target, damage)
		"Defense":
			if str(target) == "Noob":
				# Allows Debug Battle to set the respective stat to the player/noob
				emit_signal("apply_noob_or_player_stat_effect", target, "Defense", 2, "res://Assets/Shield.png") 
			else:
				target.applyStatusEffect("Defense", 2, "res://Assets/Shield.png")
		"Special":
			match selectedMove["name"]:
				"Summon":
					emit_signal("summon_attempt", target)
		"Elemental":
			pass # This can occur in this function but with slightly different calculations

func statChecker(effects, effectName) -> bool:
	for effect in effects:
		if effect["name"] == effectName:
			return true
	return false

# LETS GO GAMBLING!!!
func critDamageCalculator() -> float:
	var crit
	crit = RNG.randi_range(1, 24)
	if crit == 2:
		print("Critical hit!")
		return 1.5
	else:
		return 1.0

# LETS GO GAMBLING V2~
func dodgedCalculator() -> int:
	var maxRoll = 12 if combatMode == "Light" else 8
	var missValue = RNG.randi_range(1, maxRoll)
	var miss = (missValue == maxRoll)
	combatMode = ""
	if miss:
		BattleTextAnimation.transition("dodged_animation")
		return 0
	return 1

func heavyLightBonus():
	if currentMode == "Heavy":
		return 1.10
	else:
		return 1

func updateEffects(target):
	var effects = getStatusEffects(target)
	
	for effect in effects.duplicate(): # Duplicated to actually remove the few that are needed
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
	turnOrder.append({"speed": Global.playerSpeed, "actor": "Player"})
	turnOrder.append({"speed": EnemyIndex.enemies["Noob"].speed, "actor": "Noob"})
	
	# Appending speed for each enemy
	for enemy in enemyList:
		turnOrder.append({"speed": enemy.enemyData.speed, "actor": enemy})
	
	# Use sort_custom to organize which terms are the slowest
	turnOrder.sort_custom(sortBySpeed)
	
	print("CURRENT TURN ORDER:")
	for entry in turnOrder:
		print("Actor: ", entry["actor"], " Speed: ", entry["speed"])
	
	speedList = turnOrder

func turnCycle():
	if currentTurnIndex >= speedList.size():
		currentTurnIndex = 0 # Effectively starts a new round
		print(currentTurnIndex)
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
	RandomNum = 75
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
