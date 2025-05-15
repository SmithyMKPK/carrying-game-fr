extends Node

const WeaponData = preload("res://Scripts/weapons.gd")

var weapons = {
	# Three types: Normal, Magic, and Elemental. Elemental will have a chance of a stat effect proccing
	
	# Default Player Sword
	"Standard 50Sword": WeaponData.new("Standard 50Sword", "Normal", 20.0, "Player", "Always gotta start somewhere; even as a powerful warrior."),
	# Default Noob Sword
	"Standard 1Sword": WeaponData.new("Standard 1Sword", "Normal", 1.0, "Noob & Player", "A noob's favorite (and only) weapon."),
	# Default Player Staff
	"Stardard Magic Staff": WeaponData.new("Standard Magic Staff", "Magic", 20.0, "Player", "For whenever you feel like being a wizard."),
	
	# First domain - Goblin drops
		# Goblin Mage Staff
		"Goblin Mage Staff": WeaponData.new("Goblin Mage Staff", "Magic", 30.0, "Player", "A tool dropped by the Goblin mages. It possesses greater powers than your typical staff."),
		# Goblin Grunt Sword
		"Goblin Grunt Sword": WeaponData.new("Goblin Grunt Sword", "Normal", 3.0, "Noob & Player", "A lightweight sword that used to be weilded by a golbin; now yours to keep."),
		# Goblin Mercenary Sword
		"Goblin Mercenary Sword": WeaponData.new("Goblin Mercenary Sword", "Normal", 30.0, "Player", "A greatsword made by a formidable goblin mercenary."),
		# Apprentice Elementalist Sword
		"Apprentice Elementalist Sword": WeaponData.new("Apprentice Elementalist Sword", "Elemental", 5.0, "Noob", "An enchanted rainbow sword that possess the powers of each element."),
	# Second domain - Elder drops
		# Wisdom sword
		"Wisdom Sword": WeaponData.new("Wisdom Sword", "Normal", 35.0, "Player", "A sword wielded by one of the Elders. Said to keep its durability through the wisdom of those who have weilded it."),
		# Elder Scroll
		"Elder Scroll": WeaponData.new("Elder Scroll", "Normal", 1.0, "Noob", "Regardless of the familiar name, this weapon summons a plethorea of weapons at the start of each battle."),
		# Elder Ring
		"Elder Ring": WeaponData.new("Elder Ring", "Magic", 35.0, "Player", "Regardless of the VERY fimiliar name, this ring seems to have the same qualities as many staffs and can be used to create magic."),
		# Ele-Phant
		"Ele-Phant": WeaponData.new("Ele-Phant", "Elemental", 10.0, "Noob", "Despite the name, it possess the ability to emit the elements.")
}
