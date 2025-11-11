extends Control

# Scope:
# -automatic wrapping

var descriptions = []
@onready
var text = $RichTextLabel

func settings(data) -> void:
	print("description settings()")
	call_deferred("settings_deferred", data)

func settings_deferred(data) -> void:
	custom_minimum_size.x = data.get("size_x",32)
	for description in data.get("descriptions",[]):
		descriptions.append(description)

func set_description(index) -> bool:
	if index>=0 and index<descriptions.size():
		text.text = descriptions[index]
		return true
	else:
		return false
