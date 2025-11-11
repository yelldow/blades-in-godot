class_name Utils extends Node

static func nested_set(dict: Dictionary, keys: Array, value):
	var curr = dict
	
	for key in keys.slice(0, keys.size()-1):
		if (not curr.has(key)) or curr[key] is not Dictionary:
			curr[key] = {}
		curr = curr[key]
	curr[keys[-1]] = value

static func nested_get(dict: Dictionary, keys: Array, default = null):
	var curr = dict
	
	for key in keys.slice(0, keys.size()-1):
		if (not curr.has(key)) or curr[key] is not Dictionary:
			curr = {}
		else:
			curr = curr[key]
	return curr.get(keys[-1],default)
