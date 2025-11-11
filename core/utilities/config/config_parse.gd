class_name ConfigParse extends Node

# scope: parse config files (for now, json files)
static func json(data: String):
	var dict = JSON.parse_string(data)
	if dict is not Dictionary:
		print("Warning: Tried to parse bad string ",data," as JSON! Returning an empty dictionary!")
		return {}
	else:
		return dict
