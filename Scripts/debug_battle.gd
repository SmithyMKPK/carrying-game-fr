extends Node2D

@onready var enemyContainer = $EnemyContainer
@onready var fightUI = $"Battle UI/Player Textbox/Fight GUI"
@onready var weaponPopup = $"debug_battle_popup/Popup/Weapon Popup"

var enemyScene = preload("res://Scenes/enemy_scene.tscn")

func _ready():
	BattleManager.setBattleScene(self)
	fightUI.connect("attack_mode_selected", Callable(self, "_on_attack_mode_selected"))
	fightUI.connect("attack_phase_cancelled", Callable(self, "_on_attack_phase_cancelled"))

func _on_summon_enemy_button_pressed():
	if enemyContainer.get_child_count() != 4:
		var enemy = enemyScene.instantiate()
		enemyContainer.add_child(enemy)
		enemy.configure("Debug Enemy")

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


func _on_set_player_weapon_button_pressed():
	$debug_battle_popup.visible = true
	weaponPopup._on_weapon_popup_pressed("Player")


func _on_set_noob_weapon_button_pressed():
	$debug_battle_popup.visible = true
	weaponPopup._on_weapon_popup_pressed("Noob")
