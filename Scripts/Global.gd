extends Node

# Player Stuffs
const DEFAULTPLAYERSTATS = {
	"Speed": 50,
	"HP": 100,
	"MP": 80
}
var playerCurrentStats = DEFAULTPLAYERSTATS.duplicate()
var playerWeapon
var playerAtkScaling = 1.5
var playerStatusEffects = []

# NPC Stuffs
const DEFAULTNPCSTATS = {
	"Speed": 30,
	"HP": 80,
	"MP": 50
}
var npcCurrentStats = DEFAULTNPCSTATS.duplicate()
var npcLevel = 1
var npcXP = 0
var investmentPoints = 0
var npcWeapon
var npcStatusEffects = []

# General stuffs
var tempInventory = [] # List that goes in before the player recieves an item
var inventory = [] # Will be an array of dictionary keys/objects
