extends Control

var widgets = []

func add_contents(contents):
	for widget in contents:
		add_widget(widget)
	custom_minimum_size.y = 0
	for widget in widgets:
		if "custom_minimum_size" in widget:
			print("success!")
			custom_minimum_size.y += widget.custom_minimum_size.y + $VBoxContainer.get_theme_constant("separation")
		else:
			print("wtf wtf wtf i dont have a custom minimum size omg")

func add_widget(widget):
	print("widget: ",widget)
	if widget["type"]:
		var type = widget.get("type","null")
		var widget_instance = ResourceHandler.get_scene(type)
		if widget_instance and widget_instance is PackedScene:
			var new_widget = widget_instance.instantiate()
			if new_widget.has_method("settings"):
				new_widget.settings(widget.get("settings",{})) # If this doesn't work, replace with new_object.settings.call()
			widgets.append(new_widget)
			$VBoxContainer.add_child(new_widget)
	else:
		print("Widget doesnt have a \"type\" field! Data: ",widget)
