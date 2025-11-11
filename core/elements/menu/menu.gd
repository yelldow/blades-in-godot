extends Control

var column_scene: PackedScene = ResourceHandler.get_scene("menu_column")

var title_elements = []
var header_elements = []
var columns = []
var footer_elements = []
var description_widgets = []

@onready
var container = $Main_Container
@onready
var title_container = $Title
@onready
var header_container = $Main_Container/Header
@onready
var column_container = $Main_Container/Columns
@onready
var footer_container = $Main_Container/Footer

var selected_index = 0
var column_width = 0

"""
new method: get_selectables() or get_selectables_num(), present in each widget
returns the number of selectables present in that object (and maybe information about them?)

endgame: pass a selection down to each column, something like 'select()' with a direction.
if we return false, we stay within that object.
if we return true, we assume we left the amount of selectable objects within that object, so we move onto the next.

could work well for columns...
"""

func add_widgets_to_container(container,container_array,elements):
	for element in elements:
		if element["type"]:
			var type = element.get("type","null")
			var object_instance = ResourceHandler.get_scene(type)
			if object_instance and object_instance is PackedScene:
				var new_object = object_instance.instantiate()
				if new_object.has_method("settings"):
					new_object.settings(element.get("settings",{}))
				container_array.append(new_object)
				container.add_child(new_object)
			else:
				push_warning("Could not load scene: %s" % type)


func load_menu(menu):
	# TODO: Clear out all objects! Wipe this menu clean before loading a new one!
	# not SUPER important, but required if we want to load a different menu ever
	var menu_info = ConfigAPI.load("menu",menu)
	print(menu_info)
	add_widgets_to_container(title_container,title_elements,menu_info.get("title",[]))
	add_widgets_to_container(header_container,header_elements,menu_info.get("header",[]))
	for column in menu_info["columns"]:
		add_column(column)
	add_widgets_to_container(footer_container,footer_elements,menu_info.get("footer",[]))

# TODO: add functionality to grab number of buttons from each element, and to be able to select between title, header, columns, and footer
# If we're on the center column; we store the relative selection for that column (the 0th item, 1st, 2nd, etc) and select the next best number of the adjacent column we've moved to
# If we don't have one, we just clamp the number. If there's no selectable objects in that column, we skip it

func select(index):
	selected_index = index
	for widget in description_widgets:
		widget.set_description(index)

func add_column(contents):
	var new_column = column_scene.instantiate()
	new_column.add_contents(contents)
	columns.append(new_column)
	column_container.add_child(new_column)

func do_column_width():
	if columns.size>0:
		column_width = size.x/columns.size()
		for column in columns:
			column.custom_minimum_size.x = column_width

func do_container_sizes():
	print("haha")
	#if 

func _ready() -> void:
	if columns.size()>0:
		column_width = size.x/columns.size()
	load_menu("games")

func _on_viewport_size_changed():
	do_column_width()
