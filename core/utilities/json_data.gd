class_name JsonDataDEPRICATED extends Node

static var num_screens=6

static var initialized = false

static var cfg_paths = { # I'd prefer to put this in resource_handler.gd to keep things together, but for some fuckass reason this class always loads before that one so it errors if i try to get it from there
	"screen_data":"res://cfg/screen_data.json", # going to be depricated
	"menus":{
		"default":"res://cfg/menus/default.json",
		"marketplace":"res://cfg/menus/marketplace.json",
		"live":"res://cfg/menus/live.json",
		"games":"res://cfg/menus/games.json",
		"media":"res://cfg/menus/media.json",
		"settings":"res://cfg/menus/media.json",
	},
	"screens":{
		"default":"res://cfg/screens/default.json",
		"intro":"res://cfg/screens/intro.json",
		"movie":"res://cfg/screens/movie.json",
		"blades":"res://cfg/screens/blades.json",
		"blades_maximized":"res://cfg/screens/blades_maximized.json",
		"fullscreen_menu":"res://cfg/screens/fullscreen_menu.json",
		"ingame":"res://cfg/screens/ingame.json"
	},
	"format":"res://cfg/format.json",
	"key":"res://cfg/key.json"
}
static func get_cfg(file_name) -> String:
	if file_name.find(":") != -1:
		var file_name_split = file_name.split(":",false,1)
		return cfg_paths.get(file_name_split[0],{}).get(file_name_split[1],"null") # Assume that whatever's receiving the file properly sanitizes null returns
	else:
		return cfg_paths.get(file_name,"null")

static var screens = {
	"nil":-1,
	"intro":0, # The Xbox 360 intro video
	"movie":1, # Video or Music. This takes up the entire screen and has controls
	"blades":2,
	"blades_maximized":3,
	"fullscreen_menu":4,
	"ingame":5 # Entire dashboard is hidden, but some elements, like the guide and notifications, are still visible.
	}
static func get_screen_id(screen):
	return screens.get(screen,-1)

static var data: Dictionary = {}

static func parse_json(path):
	var json = JSON.parse_string(FileAccess.get_file_as_string(path))
	return json

static func load_data():
	# TODO: instead of specifying files manually, discover all .json files present in folders
	data["menus"] = {
		"default":parse_json(get_cfg("menus:default")),
		"marketplace":parse_json(get_cfg("menus:marketplace")),
		"live":parse_json(get_cfg("menus:live")),
		"games":parse_json(get_cfg("menus:games")),
		"media":parse_json(get_cfg("menus:media")),
		"settings":parse_json(get_cfg("menus:settings")),
	}
	
	data["screens"] = {
		"default":parse_json(get_cfg("screens:default")),
		"intro":parse_json(get_cfg("screens:intro")),
		"movie":parse_json(get_cfg("screens:movie")),
		"blades":parse_json(get_cfg("screens:blades")),
		"blades_maximized":parse_json(get_cfg("screens:blades_maximized")),
		"fullscreen_menu":parse_json(get_cfg("screens:fullscreen_menu")),
		"ingame":parse_json(get_cfg("screens:ingame"))
	}
	
	data["screen_data"] = parse_json(get_cfg("screen_data"))
	
	data["format"] = parse_json(get_cfg("format"))
	data["key"] = parse_json(get_cfg("key"))

"""
Setup:
A load_data(): function that loads all json files inside /cfg/
this function manages a single dictionary that holds a similar structure to the folders.
it also manages last modified times, which are read by the next function.

a get_data(): function that gets data from load_data()'s dictionary.
it checks associated files (should be straightforward to find, given the dictionary has a similar structure to the folders?) for their modified times, and
if a file has a different modified time, update it

something like this:

{
	"menus":{
		"type":"folder",
		"contents":{
			"games":{
				"type":"json",
				"contents": [serialized json file]
			}
		}
	}
}

the files and folders can be explicitly referenced, no need to do *everything* procedurally, but at least finding a system to build a cfg structure automatically should be helpful

"""

static var formatters = {
	"Vector2": func(_data): 
		if _data is Array and _data.size()>=2 and _data[0] is float and _data[1] is float:
			return Vector2(_data[0],_data[1])
		else:
			return Vector2(1,1)
}

"""
automatic file reloading has been removed temporarily, but its planned to be reimplemented
"""

static func get_data(index: int, object: String, entry = "nil"):
	if not initialized:
		load_data()
		initialized = true
	var menu_name = data.get("key",{}).get(str(index),-1)
	var object_data = data["screens"].get(menu_name,data["screens"]["default"]).get(object)
	if not entry == "nil":
		var entry_data = object_data.get(entry,data["screens"]["nil"][object][entry]) # will error if the object entry is invalid. gotta fix eventually?
		return format_data(object,entry,entry_data)
	else:
		return object_data

static func get_menu(entry: String = "nil"):
	if not initialized:
		load_data()
		initialized = true
	var menu_index = { # TODO: support for infinite menus
		"nil":0,
		"marketplace":1,
		"live":2,
		"games":3,
		"media":4,
		"settings":5
	}
	var entry_name = menu_index[entry]
	return data["menus"].get(entry,data["menus"].get(0,
		{
			"name": "nil",
			"title":[],
			"header":[],
			"columns":[],
			"footer":[]
		},))
	
static func format_data(object_type,entry_name,unformatted_data):
	return formatters.get(data.get("format",{}).get(object_type,{}).get(entry_name, ""),func(_data): return _data).call(unformatted_data)
