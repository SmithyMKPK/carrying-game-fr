extends Panel

func _ready():
	$"Lvl50Char HP Bar".max_value = Global.maxPlayerHP
	$"Lvl50Char HP Bar".value = Global.playerHP
	$"Lvl50Char MP Bar".max_value = Global.maxPlayerMP
	$"Lvl50Char MP Bar".value = Global.playerMP

func updateHPBar(damage):
	$"Lvl50Char HP Bar".value -= damage
