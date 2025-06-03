extends Label
signal move_dialogue_finished()


func setText(typeofMessage, damage, target, reason):
	match typeofMessage:
		"Damage":
			self.text = "%s took %d damage" % [target, damage]
		"Failed":
			if reason != null:
				self.text = "Failed to cast attack: %s" % reason
			else:
				self.text = "Failed to cast attack"
		"Announce Attack":
			self.text = "%s uses %s!" % [target, reason] # Reason in this case is the attack name.
		"Burn / Poison Announcement":
			self.text = "%s is %s and is dealt %f damage!" % [target, reason, damage] # Reason in this case is "Burn" or "Poisoned"
		"Paralysis Announcement":
			self.text = "%s is paralyzed and cannot move!" % [target]
		"Heal Announcement":
			self.text = "%s replenished %d of their %s" % [target, damage, reason] # Reason in this case is being used as "Mana" or "HP"
		"Dodge Announcement":
			self.text = "%s dodged the attack!" % [target]
	
	await get_tree().create_timer(1).timeout
	
	emit_signal("move_dialogue_finished")
