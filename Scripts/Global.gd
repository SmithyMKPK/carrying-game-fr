extends Node

# Player Stuffs
const DEFAULTPLAYERSTATS = {
	"Speed": 50,
	"MHP": 100,
	"HP": 100,
	"MP": 80,
	"MMP": 80
	
}
var playerCurrentStats: Dictionary
var playerWeapon: WeaponData
var playerAtkScaling: float
var playerStatusEffects: Array

# NPC Stuffs
const DEFAULTNPCSTATS = {
	"Speed": 30,
	"MHP": 80,
	"HP": 80,
	"MP": 50,
	"MMP": 50
}
var noobCurrentStats: Dictionary
var npcLevel: int
var npcXP: int
var investmentPoints: int
var npcWeapon: WeaponData
var npcStatusEffects: Array

# General stuffs
var tempInventory: Array # List that goes in before the player recieves an item
var inventory: Array # Will be an array of dictionary keys/objects

# Functions
func resetDefaults():
	noobCurrentStats = DEFAULTNPCSTATS.duplicate(true)
	npcLevel = 1
	npcXP = 0
	investmentPoints = 0
	npcWeapon = load("res://Weapons/Standard 1 Sword.tres")
	npcStatusEffects = []
	playerCurrentStats = DEFAULTPLAYERSTATS.duplicate()
	playerWeapon = load("res://Weapons/Standard 50 Sword.tres")
	playerAtkScaling = 1.5
	playerStatusEffects = []
	
	inventory = [load("res://Items/Health Potion.tres"), 
	load("res://Items/Health Potion.tres"), 
	load("res://Items/Health Potion.tres"), 
	load("res://Items/Sandwitch.tres"), 
	load("res://Items/Sandwitch.tres"), 
	load("res://Items/Sandwitch.tres")]
	tempInventory = []
