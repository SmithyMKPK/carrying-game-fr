extends Control

@onready var progressBar = $"Enemy Sprite/ProgressBar"
@onready var enemyNameLabel = $"Enemy Sprite/Enemy Name"
@onready var enemySprite = $"Enemy Sprite"
@onready var damageDealtLabel = $"Enemy Sprite/Damage Dealt Label"

var enemyData
var RNG = RandomNumberGenerator.new()
var baseStats = {}
var currentStats = {}
var statusEffects = []

signal finished_applying_stats()
signal error_in_attack(type)

func configure(enemyName):
	var data = load("res://Enemies/%s.tres" % [enemyName])
	enemyData = data
	baseStats["HP"] = data.maxHealth
	baseStats["Speed"] = data.speed
	
	progressBar.max_value = data.maxHealth
	progressBar.value = data.maxHealth
	enemyNameLabel.text = data.name
	enemySprite.texture = data.sprite
	
	currentStats = baseStats.duplicate()

func activateTargetingMode():
	$"Enemy Sprite/Select Enemy Button".disabled = false

func deactivateTargetingMode():
	$"Enemy Sprite/Select Enemy Button".disabled = true

func _on_select_enemy_button_pressed():
	BattleManager.reportEnemyTargeted(self)
	$"Enemy Sprite/Select Enemy Button".disabled = true

func updateEnemyProgressBar(damage):
	progressBar.value -= damage

func chooseAttack():
	var randomAttackIndex = randi_range(0, self.enemyData.moves.size() - 1)
	if self.enemyData.moves[randomAttackIndex].type == "Defense" or self.enemyData.moves[randomAttackIndex].type == "Special":
		BattleManager.npcMoveCalculator(self.enemyData.moves[randomAttackIndex], self.enemyData.atkScaling, self, self.enemyNameLabel.text)
	else:
		BattleManager.npcMoveCalculator(self.enemyData.moves[randomAttackIndex], self.enemyData.atkScaling, chooseTarget(), self.enemyNameLabel.text)

func chooseTarget():
	var target = randi_range(0, 1)
	return "Player" if target == 0 else "Noob"

func applyStatusEffect(effectName, turnPower, icon):
	# Checks if the effect already exists
	for effect in statusEffects:
		if effect["name"] == effectName:
			statusEffects.erase(effect)
			emit_signal("error_in_attack", effectName)
			return
	
	var newEffect = {
	"name":  effectName,
	"turnPower": turnPower,
	"icon": load(icon)
	}
	statusEffects.append(newEffect)
	updateStatusIcons()
	match effectName:
		"Burn":
			currentStats["Speed"] *= 1.25
		"Paralysis":
			pass
		"Poison":
			pass
		"Defense":
			pass
	
	if effectName == "Defense":
		await get_tree().create_timer(3).timeout
		emit_signal("finished_applying_stats")

func updateStatusIcons():
	var container = $"Enemy Sprite/Enemy Status Effects"
	for child in container.get_children():
		child.queue_free()
	
	for effect in statusEffects:
		var icon = TextureRect.new()
		icon.texture = effect["icon"]
		icon.name = effect["name"]
		icon.tooltip_text = str(effect["turnPower"]) + " turns left"
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		container.add_child(icon)

func removeStatusEffect(effectName):
	for child in $"Enemy Sprite/Enemy Status Effects".get_children():
		if child["name"] == effectName:
			child.queue_free()
			match effectName:
				"Burn":
					currentStats["Speed"] = baseStats["Speed"]

func dropItem():
	var chance = enemyData.itemDropChance * 100
	var dropRNGCalculation = RNG.randf_range(1, 100)
	
	if dropRNGCalculation <= chance:
		Global.tempInventory.append(enemyData.itemDrop)
		print("Dropped %s" % [enemyData.itemDrop.name])
