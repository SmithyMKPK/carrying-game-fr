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
