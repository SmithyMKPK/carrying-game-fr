extends Label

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
