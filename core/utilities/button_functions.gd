class_name ButtonFunctions extends Node

# This is required, as you cannot use Callables in JSON

static var functions = {
	"open_menu":func(arguments: Array):print("Unimplemented function: \"open_menu\". Parameters: ",arguments)
}

static func get_function(function_name):
	return functions.get(function_name,func(arguments: Array):print("Unknown function: ",function_name,"; Arguments: ",arguments))
