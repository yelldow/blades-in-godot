class_name FileCache extends Node

"""
This class handles the caching of text files.
Files are stored as such:
{
	"directory":{
		"file_1.json":{
			"timestamp":0,
			"contents":""
		},
		"file_2.json":{
			"timestamp":0,
			"contents":""
		}
	}
}

The cache manages a folder structure containing files stored as strings.
It supports checking if a configuration file exists within, as well.
"""

# TODO: Cache parsed JSON Dictionaries, instead of raw strings!

static var cache = {}

static func store(path: String, contents: String, timestamp: int = 0):
	if path.begins_with("res://"):
		path = path.substr(6)
	#else:
		#pass
	# We can do other things here, in case we want to do file things with paths other than res://.
	
	var path_expanded = path.split("/")
	Utils.nested_set(cache, path.split("/"), {
		"timestamp":timestamp,
		"contents":contents
	})

static func store_json(path: String, contents: Dictionary, timestamp: int = 0):
	if path.begins_with("res://"):
		path = path.substr(6)
	#else:
		#pass
	# We can do other things here, in case we want to do file things with paths other than res://.
	
	var path_expanded = path.split("/")
	Utils.nested_set(cache, path.split("/"), {
		"timestamp":timestamp,
		"contents":contents
	})

static func load(path: String):
	if path.begins_with("res://"):
		path = path.substr(6)
	return Utils.nested_get(cache, path.split("/"), {}).get("contents","")

static func get_timestamp(path: String) -> int:
	if path.begins_with("res://"):
		path = path.substr(6)
	return Utils.nested_get(cache, path.split("/"), {}).get("timestamp",0)

static func check(path: String) -> bool:
	if path.begins_with("res://"):
		path = path.substr(6)
	return Utils.nested_get(cache, path.split("/"), {}).has("contents")

static func get_directory(path: String) -> Dictionary:
	if path.begins_with("res://"):
		path = path.substr(6)
	return Utils.nested_get(cache, path.split("/"), {})
