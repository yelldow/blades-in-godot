class_name ResourceHandler extends Node

static var scene = {
	"blade":preload("res://core/elements/blade/blade.tscn"),
	"menu":preload("res://core/elements/menu/menu.tscn"),
	"menu_column":preload("res://core/elements/menu/menu_column.tscn"),
	"button":preload("res://widgets/button/button.tscn"),
	"multibutton":preload("res://widgets/multibutton/multibutton.tscn"),
	"selection_box":preload("res://widgets/selection_box/selection_box.tscn"),
	"user_display":preload("res://widgets/user/user_display.tscn"),
	"image":preload("res://widgets/image/image.tscn"),
	"description":preload("res://widgets/description/description.tscn")
}
static func get_scene(file_name) -> PackedScene:
	return scene.get(file_name,null)

static var texture2d = {
	"godot_icon":preload("res://textures/icon.svg")
}
static func get_texture2d(file_name) -> CompressedTexture2D:
	if file_name.begins_with("$"):
		return load(file_name.erase(0,1))
	else:
		return texture2d.get(file_name,null)
