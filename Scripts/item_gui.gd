extends Control

@onready var buttonContainer = $"Button Container"
@onready var itemLabel = $"Item Label"
@onready var youButton = $"You Button"
@onready var noobButton = $"Noob Button"

signal item_used_on_target(target: String, itemInfo)

var lastPressedButton: Button = null

func _on_visibility_changed():
	if self.visible == true:
		itemLabel.text = "items"
		# First clears the pre-existing items
		for item in buttonContainer.get_children():
			item.queue_free()
		
		# Checks whether your inventory is completely clean
		if len(Global.inventory) > 0:
			for item in Global.inventory:
				var button = Button.new()
				button.text = item.name
				button.connect("pressed", Callable(self, "_on_button_pressed").bind(item, button))
				buttonContainer.add_child(button)
		else:
			print("No items")
			return
	else:
		return # So the program doesn't waste resources doing the same thing twice

func _on_button_pressed(itemInfo, button):
	var base = itemInfo.name + " replenishes " + str(itemInfo.itemPower) + (" HP" if itemInfo.type == "HP" else " MP")
	if itemInfo.turnPower > 0:
		itemLabel.text = base + " over " + str(itemInfo.turnPower) + " turns." + " (press again to use)"
	else:
		itemLabel.text = base + "." + " (press again to use)"
	
	if button == lastPressedButton:
		buttonContainer.visible = false
		itemLabel.text = "Who would you like to use " + itemInfo.name + "on?"
		youButton.visible = true
		noobButton.visible = true
		youButton.connect("pressed", Callable(self, "_on_you_button_pressed").bind(itemInfo))
		noobButton.connect("pressed", Callable(self, "_on_noob_button_pressed").bind(itemInfo))
	else:
		lastPressedButton = button
		return

func _on_you_button_pressed(itemInfo):
	emit_signal("item_used_on_target", "Player", itemInfo)
func _on_noob_button_pressed(itemInfo):
	emit_signal("item_used_on_target", "Player", itemInfo)

func showStatusEffect(target, itemInfo):
	var textureRect = TextureRect.new()
	var texture
	match itemInfo.type:
		"HP":
			texture = preload("res://icon.svg") # HP Up symbol
			print("HP UP")
		"MP":
			texture = preload("res://icon.svg") # MP Up symbol
			print("MP UP")
	match target:
		"Player":
			$"../../Player Status Effects".add_child(textureRect)
		"Noob":
			$"../../Noob Status Effects".add_child(textureRect)

func updateHealthBar(damage):
	pass

func _on_item_back_button_pressed():
	if itemLabel.text != "items":
		# Go back to attack type selection
		itemLabel.text = "items"
		youButton.visible = true
		noobButton.visible = true
	else:
		# Go back to main menu
		self.visible = false
		$"../Main Menu GUI".visible = true
