extends Control

@onready
var texture_rect = $CenterContainer/TextureRect

func settings(data: Dictionary) -> void:
	call_deferred("settings_deferred",data)

func settings_deferred(data) -> void: # Assumed to run after _ready() is called
	texture_rect.texture = ResourceHandler.get_texture2d(data.get("texture",null))
	custom_minimum_size.x = data.get("size_x",32) + data.get("margin_x",0)
	custom_minimum_size.y = data.get("size_y",32) + data.get("margin_y",0)
	texture_rect.custom_minimum_size.x = data.get("size_x",32)
	texture_rect.custom_minimum_size.y = data.get("size_y",32)
