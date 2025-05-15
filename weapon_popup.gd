extends Control

@onready var weaponLabel = $"Weapon Label"
@onready var buttonContainer = $"MarginContainer/Button Container"

func _on_weapon_popup_pressed(playerOrNoob):
	self.visible = true
	# Player or noob determination
	var pn
	if playerOrNoob == "Player":
		pn = "Player"
		weaponLabel.text = "which player weapon would you like to equip?"
		for weaponData in WeaponIndex.weapons.values():
			if weaponData.whoUse == "Player" or weaponData.whoUse == "Player & Noob":
				var button = Button.new()
				button.text = weaponData.name
				button.connect("pressed", Callable(self, "_on_button_pressed").bind(button.text, pn))
				buttonContainer.add_child(button)
	elif playerOrNoob == "Noob":
		pn = "Noob"
		weaponLabel.text = "which noob weapon would you like to equip?"
		for weaponData in WeaponIndex.weapons.values():
			if weaponData.whoUse == "Noob" or weaponData.whoUse == "Player & Noob":
				var button = Button.new()
				button.text = weaponData.name
				button.connect("pressed", Callable(self, "_on_button_pressed").bind(button.text, pn))

func _on_button_pressed(buttonName, playerOrNoob):
	if playerOrNoob == "Player":
		Global.playerWeapon = WeaponIndex.weapons[buttonName]
		print("Successfully added " + str(WeaponIndex.weapons[buttonName]) + " to player equipped weapon.")
	elif playerOrNoob == "Noob":
		Global.npcWeapon = WeaponIndex.weapons[buttonName]
		print("Successfully added " + WeaponIndex.weapons[buttonName] + " to noob equipped weapon.")
	$"../..".visible = false
