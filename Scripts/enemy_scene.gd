extends Control

@onready var progressBar = $"Enemy Sprite/ProgressBar"
@onready var enemyNameLabel = $"Enemy Sprite/Enemy Name"
@onready var enemySprite = $"Enemy Sprite"


func configure(enemyName):
	var data = EnemyIndex.getEnemyData(enemyName)
	
	progressBar.max_value = data.maxHealth
	progressBar.value = data.maxHealth
	enemyNameLabel.text = data.name
	enemySprite.texture = data.sprite

func activateTargetingMode():
	$"Enemy Sprite/Select Enemy Button".disabled = false

func deactivateTargetingMode():
	$"Enemy Sprite/Select Enemy Button".disabled = true

func _on_select_enemy_button_pressed():
	BattleManager.reportEnemyTargeted(self)
	$"Enemy Sprite/Select Enemy Button".disabled = true
