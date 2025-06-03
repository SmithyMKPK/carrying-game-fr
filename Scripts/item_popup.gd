extends Control

@onready var itemPopup = $"Item Popup"
@onready var buttonContainer = $"MarginContainer2/Button Container"

func _on_item_popup_pressed():
	self.visible = true
	# First clears the pre-existing items
	for item in buttonContainer.get_children():
		item.queue_free()
		
	for itemData in ItemIndex.items.values():
		var button = Button.new()
		button.text = itemData.name
		button.connect("pressed", Callable(self, "_on_button_pressed").bind(button.text))
		buttonContainer.add_child(button)

func _on_button_pressed(buttonName):
	Global.inventory.append(ItemIndex.items[buttonName])
	self.visible = false
	$"../..".visible = false
	print("Successfully added " + str(ItemIndex.items[buttonName]) + " to inventory.")
