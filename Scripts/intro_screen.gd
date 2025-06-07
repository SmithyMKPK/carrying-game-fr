extends Control

var listofSplashText = ["Still working on it!", 
"IP. 92.28.211.234",
"One of the splash texts is from a reddit Copypasta", 
"If ya know me, you know that I bring up dead memes...", 
"Made with way too many YouTube tutorials!", 
"Made for the Sitta Games Gamejam!", 
"You should totally play Fish Piece after this...", 
"Hi! Hello! How are you?", 
"This game is totally going on my portfolio",
"Did you know that this game taught me state machines?",
"Probably made with semi-optimized code",
"This is a mid Minecraft reference",
"Yo have you seen what that noob can do?",
"Dont get any funny ideas. I'm watching you."]
var RNG = RandomNumberGenerator.new()

func _ready():
	var splashText = listofSplashText[randi_range(0, len(listofSplashText) - 1)]
	$"Splash Text Label".text = splashText

func _on_play_demo_button_pressed():
	Global.resetDefaults()
	get_tree().change_scene_to_file("res://Scenes/main_demo_world.tscn")

func _on_options_button_pressed():
	var label = Label.new()
	label.text = "In Development..."
	label.position = Vector2(448.0, 200)
	self.add_child(label)
	await get_tree().create_timer(2.0).timeout
	label.queue_free()

func _on_credits_button_pressed():
	for child in self.get_children():
		child.visible = false
	
	$"Any other Screen/Other Menus Label".text = "CREDITS"
	$"Any other Screen".visible = true
	$"Any other Screen/Credits Stuffs".visible = true

func _on_patch_notes_button_pressed():
	for child in self.get_children():
		child.visible = false
	
	$"Any other Screen/Other Menus Label".text = "PATCH NOTES"
	$"Any other Screen".visible = true
	$"Any other Screen/Patch Notes Stuffs".visible = true

func _on_back_button_pressed():
	for child in self.get_children():
		child.visible = true
	
	for child in $"Any other Screen".get_children():
		if child is VBoxContainer:
			child.visible = false
	
	$"Any other Screen".visible = false
