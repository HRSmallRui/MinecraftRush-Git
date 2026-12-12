extends BuffClass


var ally: Ally


func buff_start():
	super()
	ally = unit
	ally.ally_buff_tags["SnowWarming"] = buff_level
	pass


func remove_buff():
	super()
	ally.ally_buff_tags.erase("SnowWarming")
	pass
