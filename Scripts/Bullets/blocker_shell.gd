extends Shell


func shell_ally_take_damage(ally: Ally, shell_damage: int):
	var damage_rate: float = HeroBlockerPassiveDamageRateGetter.instance.get_damage_rate(hit_box.get_overlapping_bodies().size())
	shell_damage *= damage_rate
	super(ally,shell_damage)
	pass
