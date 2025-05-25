extends Panel

func _ready():
	$"Lvl50Char HP Bar".max_value = Global.playerCurrentStats["HP"]
	$"Lvl50Char HP Bar".value = Global.playerCurrentStats["HP"]
	$"Lvl50Char MP Bar".max_value = Global.playerCurrentStats["MP"]
	$"Lvl50Char MP Bar".value = Global.playerCurrentStats["MP"]

func updateHPBar(damage):
	$"Lvl50Char HP Bar".value -= damage
