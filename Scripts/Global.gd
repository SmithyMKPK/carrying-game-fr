extends Node

# Player Stuffs
var maxPlayerHP = 100.0
var maxPlayerMP = 80.0
var playerHP = 100.0
var playerMP = 80.0
var playerSpeed = 50
var playerWeapon
var playerAtkScaling = 1.5
var playerStatusEffects = []

# NPC Stuffs
var npcLevel = 1
var npcXP = 0
var npcWeapon
var npcStatusEffects = []
# General stuffs
var inventory = [] # Will be an array of dictionary keys/objects
