extends Node

const itemData = preload("res://Scripts/items.gd")
# 0 turnpower means that an item will immediately take place

var items = {
	"Sandwitch": itemData.new("Sandwitch", "A sandwitch the noob brought with them at the start of their journey.", "MP", 20, 0),
	"Health Potion": itemData.new("Health Potion", "Your average health potion", "HP", 10, 2)
}
