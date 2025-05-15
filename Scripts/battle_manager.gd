extends Node

var currentBattleScene: Node = null
var targetEnemy: Node = null
var currentMode: String = ""
var combatMode: String = ""
var RNG = RandomNumberGenerator.new()
signal enemy_targeted(enemy)

# Sets the scene so the program knows not to load any additional battle scene
func setBattleScene(scene):
	currentBattleScene = scene

# Keeps the targeted enemy to determine current status effects, damage resistences, etc
func reportEnemyTargeted(enemy):
	targetEnemy = enemy
	print(targetEnemy)
	emit_signal("enemy_targeted", enemy)

func meleedamageCalculator(time):
	var weaponUsed = Global.playerWeapon
	var weaponScaling = Global.playerAtkScaling
	var damage = 0.0
	
	# Timingerror will take the absolute value of the distance between the player's click and the "sweet spot" of the attack
	var timingError = abs(time - 2.0)
	# TimingMinigameResults, by using clamp, always ensures that the value will always return as a value in between 0.01 and 1.0.
	var timingMinigameResults = clamp(1.0 - (timingError / 2.0), 0.01, 1.0)
	if weaponUsed != null:
		damage = (weaponUsed.atkPwr * weaponScaling) * timingMinigameResults * critDamageCalculator() * heavyLightBonus() * dodgedCalculator()
		print(damage)
	else:
		print("No weapon found")
		print(damage)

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
	var missValue
	if combatMode == "Light":
		missValue = RNG.randi_range(1, 12)
		if missValue == 12:
			BattleTextAnimation.transition("dodged_animation")
			combatMode = ""
			return 0
		else:
			combatMode = ""
			return 1
	else:
		missValue = RNG.randi_range(1, 8)
		if missValue == 8:
			BattleTextAnimation.transition("dodged_animation")
			combatMode = ""
			return 0
		else:
			combatMode = ""
			return 1

func heavyLightBonus():
	if currentMode == "Heavy":
		return 1.10
	else:
		return 1



# Post battle / enemy defeated function to be called/worked on WAY later
func neededXPCalculator(level):
	var npcNeededXP = level * 100
	return npcNeededXP
