extends CanvasLayer

@onready var invBox = $"Inventory Panel/Inventory Scroll Container/Inventory VBox"
@onready var invDesLabel = $"Inventory Panel/Description Label"
var inventory = Global.inventory
var currentPressedButton


func buttonMaker():
	for item in inventory:
		var button = Button.new()
		button.text = item.name
		button.tooltip_text = item.desc
		button.connect("pressed", Callable(self, "_on_button_pressed").bind(item))
		invBox.add_child(button)

func setValues():
	$"Inventory Panel/You Container/Player HP Label".text = "HP: %d / %d" % [Global.playerCurrentStats["HP"], Global.DEFAULTPLAYERSTATS["HP"]]
	$"Inventory Panel/You Container/Player MP Label".text = "HP: %d / %d" % [Global.playerCurrentStats["MP"], Global.DEFAULTPLAYERSTATS["MP"]]
	$"Inventory Panel/You Container/Player Current Weapon".text = "Current Weapon: %s" % [Global.playerWeapon.name]
	$"Inventory Panel/Noob Container/Noob HP Label".text = "HP: %d / %d" % [Global.noobCurrentStats["HP"], Global.noobCurrentStats["MHP"]]
	$"Inventory Panel/Noob Container/Noob MP Label".text = "MP: %d / %d" % [Global.noobCurrentStats["MP"], Global.noobCurrentStats["MMP"]]
	$"Inventory Panel/Noob Container/Noob Current Weapon".text = "Current Weapon: %s" % [Global.npcWeapon.name]
	$"Inventory Panel/Noob Container/Noob Attack Power Label".text = "Atk Pwr: %d" % [Global.npcWeapon.atkPwr]
	$"Inventory Panel/Noob Container/Noob Level Label".text = "Lvl: %d" % [Global.npcLevel]
	$"Inventory Panel/Noob Container/Noob XP Label".text = "XP: %d" % [Global.npcXP]

func applyStatEffects(playerNoob):
	var person = Global.noobCurrentStats if playerNoob == "Noob" else Global.playerCurrentStats
	if currentPressedButton.type == "MP":
		person["MP"] += currentPressedButton.itemPower
		if person["MP"] > person["MMP"]:
			person["MP"] = person["MMP"]
	elif currentPressedButton.type == "HP":
		person["HP"] += currentPressedButton.itemPower
		if person["HP"] > person["MHP"]:
			person["HP"] = person["MHP"]
	currentPressedButton = null
	setValues()

func _on_button_pressed(item):
	currentPressedButton = item
	if item is ItemData:
		invDesLabel.text = "Type: %s \n Amount: %d \n Description: %s" % [item.type, item.itemPower, item.desc]
	elif item is WeaponData:
		invDesLabel.text = "Atk Pwr: %d \n Who Can Use It: %s \n Description: %s" % [item.atkPwr, item.whoUse, item.desc]

func _on_use_button_pressed():
	if currentPressedButton == null:
		return
	invDesLabel.text = "Who would you like to use it?"
	
	if currentPressedButton is WeaponData:
		var whoUse = currentPressedButton.whoUse
		$"Inventory Panel/You Button".disabled = whoUse != "Player"
		$"Inventory Panel/Noob Button".disabled = whoUse != "Noob"
		return
	$"Inventory Panel/You Button".disabled = false
	$"Inventory Panel/Noob Button".disabled = false

func _on_you_button_pressed():
	for child in inventory:
		if currentPressedButton.name == child.name:
			Global.inventory.erase(child)
			break
	for button in invBox.get_children():
		if button.text == currentPressedButton.name:
			button.queue_free()
			break
	
	if currentPressedButton is ItemData:
		applyStatEffects("Player")
	elif currentPressedButton is WeaponData:
		Global.playerWeapon = currentPressedButton
		currentPressedButton = null
		setValues()
	$"Inventory Panel/You Button".disabled = true
	$"Inventory Panel/Noob Button".disabled = true
	invDesLabel.text = "Done!"

func _on_noob_button_pressed():
	for child in inventory:
		if currentPressedButton.name == child.name:
			Global.inventory.erase(child)
			break
	for button in invBox.get_children():
		if button.text == currentPressedButton.name:
			button.queue_free()
			break
	
	if currentPressedButton is ItemData:
		applyStatEffects("Noob")
	elif currentPressedButton is WeaponData:
		Global.npcWeapon = currentPressedButton
		currentPressedButton = null
		setValues()
	$"Inventory Panel/You Button".disabled = true
	$"Inventory Panel/Noob Button".disabled = true
	invDesLabel.text = "Done!"

func _on_cancel_button_pressed():
	currentPressedButton = null
	$"Inventory Panel/You Button".disabled = true
	$"Inventory Panel/Noob Button".disabled = true
	invDesLabel.text = "Canceled :("

func _on_visibility_changed():
	if self.visible:
		for child in invBox.get_children():
			child.queue_free()
		buttonMaker()
		setValues()
