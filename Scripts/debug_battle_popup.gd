extends Control

func _on_back_button_pressed():
	self.visible = false
	for child in $"Popup/Weapon Popup/MarginContainer/Button Container".get_children():
		child.queue_free()
	for child in $"Popup/Item Popup/MarginContainer2/Button Container".get_children():
		child.queue_free()
