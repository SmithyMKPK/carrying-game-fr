extends Panel

func _ready():
	$"Lvl50Char HP Bar".max_value = Global.playerCurrentStats["HP"]
	$"Lvl50Char HP Bar".value = Global.playerCurrentStats["HP"]
	$"Lvl50Char MP Bar".max_value = Global.playerCurrentStats["MP"]
	$"Lvl50Char MP Bar".value = Global.playerCurrentStats["MP"]

func updateHPBar(damage):
	$"Lvl50Char HP Bar".value -= damage
	if $"Lvl50Char HP Bar".value >= Global.DEFAULTPLAYERSTATS["HP"]:
		$"Lvl50Char HP Bar".value = Global.DEFAULTPLAYERSTATS["HP"]

func updateManaBar(damage):
	$"Lvl50Char MP Bar".value -= damage
	if $"Lvl50Char MP Bar".value >= Global.DEFAULTPLAYERSTATS["MP"]:
		$"Lvl50Char MP Bar".value = Global.DEFAULTPLAYERSTATS["MP"]
