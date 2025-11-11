class_name ConfigAPI extends Node

# Load res://cfg/data.json and read the contents pertaining to screens and menus

# REFACTOR: screens dont have integer IDs anymore. they're purely identified through strings
# Load function: check if a configuration file is in cache. if not, load it and store it in cache.
static var data_path = "res://cfg/data.json"
static var data_timestamp = 0
static var data = {}
static var screen_format = {}

static var formatters = {
	"Vector2": func(variable): 
		if variable is Array and variable.size()>=2 and variable[0] is float and variable[1] is float:
			return Vector2(variable[0],variable[1])
		else:
			return Vector2(0,0)
}

# TODO: Cache parsed JSON Dictionaries, instead of raw strings!

static func check_data():
	var new_data_timestamp = FileAccess.get_modified_time(data_path)
	if new_data_timestamp == 0:
		print("Warning in ConfigApi.check_data(): Data timestamp is 0! Does the file \'",data_path,"\' exist?")
	if new_data_timestamp>data_timestamp:
		data = ConfigParse.json(FileAccess.get_file_as_string(data_path))
		screen_format = data.get("screen",{}).get("format",{})
		data_timestamp = new_data_timestamp


static func load(type: String = "data",file: String = "null"):
	"""
	Check if data's been updated. If so, load it.
	Load a file. If type is 'data', then return data.json.
	If 'file_path' is null, then return {}.
	This involves loading all menus or screens, for example, then returning the corresponding dictionary.
	Otherwise, check if the file is in cache. If not, load it and store it in cache. Then, load it from cache.
	"""
	
	check_data()
	
	if type == "data":
		return data
	
	var file_path = data.get(type,{}).get("list",{}).get(file)
	
	if file_path == null:
		file_path = data.get(type,{}).get("list",{}).get("default")
	
	if file_path == null:
		print("Error in ConfigApi.load(): There's no default listed! Returning an empty dictionary...")
		return {}
	
	var file_contents: Dictionary = {}
	var file_timestamp = FileAccess.get_modified_time(file_path)
	if file_timestamp == 0:
		print("Warning in ConfigApi.load(): File timestamp is 0! Does the file \'",file_path,"\' exist?")
	
	if file_timestamp <= FileCache.get_timestamp(file_path):
		file_contents = FileCache.load(file_path)
		if file_contents is not Dictionary:
			print("Warning in ConfigApi.load(): File \'",file,"\' under type \'",type,"\' is not a dictionary!")
	else:
		file_contents = ConfigParse.json(FileAccess.get_file_as_string(file_path))
		FileCache.store_json(file_path, file_contents, file_timestamp)
	
	return file_contents


static func get_num_screens():
	pass

static func load_screen_variable(screen: String, object: String, variable: String):
	check_data()
	"""
	This *should* work
	"""
	
	if (not data.has("screen")):
		print("Error in ConfigApi.load_screen_variable(): Tried to load a screen variable, but there's no screen data!")
		return null
	
	if not data["screen"].has("default"):
		print("Warning in ConfigApi.load_screen_variable(): Screen data has no default. Missing keys may cause crashes!")
	
	var screen_path = data.get("screen",{}).get("list",{}).get(screen)
	var default_path = data.get("screen",{}).get("list",{}).get("default")
	
	if screen_path == null:
		print("Error in ConfigAPI.load_screen_variable(): Screen path \'",screen_path,"\' is null!")
		return null
	
	if default_path == null:
		print("Error in ConfigAPI.load_screen_variable(): Default path \'",default_path,"\' is null!")
		return null
	
	var screen_contents: Dictionary = {}
	var screen_timestamp = FileAccess.get_modified_time(screen_path)
	
	if screen_timestamp == 0:
		print("Warning in ConfigApi.load_screen_variable(): Screen file timestamp is 0! Does the file \'",screen_path,"\' exist?")
	
	var default_contents: Dictionary = {}
	var default_timestamp = FileAccess.get_modified_time(default_path)
	
	if default_timestamp == 0:
		print("Warning in ConfigApi.load_screen_variable(): Default screen file timestamp is 0! Does the file \'",default_path,"\' exist?")
	
	if screen_timestamp <= FileCache.get_timestamp(screen_path):
		screen_contents = FileCache.load(screen_path)
	else:
		screen_contents = ConfigParse.json(FileAccess.get_file_as_string(screen_path))
		FileCache.store_json(screen_path, screen_contents, screen_timestamp)
	
	if default_timestamp <= FileCache.get_timestamp(default_path):
		default_contents = FileCache.load(default_path)
	else:
		default_contents = ConfigParse.json(FileAccess.get_file_as_string(default_path))
		FileCache.store_json(default_path, default_contents, default_timestamp)
	
	
	
	
	var object_data = screen_contents.get(object,{})
	var variable_data = object_data.get(variable,default_contents.get(object,{}).get(variable,null))
	
	var format_name = screen_format.get(object,{}).get(variable, "")
	var format = formatters.get(format_name,
		func(_data): return _data)
	
	var variable_formatted = format.call(variable_data)
	return variable_formatted
