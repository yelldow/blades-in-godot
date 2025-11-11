extends Control

"""
Multi-Button Widget

This is seen in most menus, where multiple buttons are placed vertically in a column.
Sometimes, these combined buttons show an expanding shadow, implying height.

This object unifies this functionality.
"""

# TODO: rewrite. enable a UNIFIED method of grabbing how many buttons this widget contains.
# likely through a 'get_num_buttons()' method executed in our 'menu' object and called on widgets.

var buttons = []
var selected_height = 32
var unselected_height = 32
var selected_index = -1
var separators = []
var button_texts = []
var expand_top_offset = 12
var expand_bottom_offset = 16
var button_instance: PackedScene = ResourceHandler.get_scene("button")
@onready
var expand = $Expand
@onready
var top_tail = $Expand/top_tail
var use_expand = false
var expand_scale = 1.0
var curve_radius = 6 # NEVER changes - used for calculating position
var screen = "default"

var queue = AnimQueue.new()

var animation_time = 0

func settings(data: Dictionary) -> void: # When passed data, will update the element according to the passed data. This is formatted as data from a Json file
	"""
	Intended JSON Format:
	{
		"use_expand":true,
		"buttons":[
			... (reference button.gd for individual button format)
		]
	}
	"""
	for button in data.get("buttons",[]):
		add_button_by_data(button)

func select_direction(direction: Vector2) -> bool:
	if selected_index + direction.y < 0 or selected_index + direction.y >=buttons.size():
		return false # Does not stay within our bounds
	if direction.x!=0:
		return false
	set_selection(selected_index+direction.y)
	return true # Stays within our bounds

func get_selection() -> Vector2:
	return Vector2(0,selected_index)

func activate():
	print("unimplemented")
	# run the function found in the currently selected button

func set_active(active):
	if active:
		set_selection(0) # This way, we can enable
	else:
		set_selection(-1)

func set_selection(index):
	if index>=0 and index<buttons.size() and selected_index!=index:
		if selected_index>=0 and selected_index<buttons.size(): buttons[selected_index].set_selected(false)
		buttons[index].set_selected(true)
		selected_index = index
	else: # Since we're outside of our range, we'll still set the selected index, but nothing will show as selected
		if selected_index>=0 and selected_index<buttons.size(): buttons[selected_index].set_selected(false)
		selected_index = index
	render()
	queue.skip()
	animate()

func position_buttons():
	var cur_height = 0

	for i in buttons:
		i.position.y = cur_height
		cur_height+= i.size.y

func set_expand():
	$Expand/horiz_high.set_y_pos(selected_index * unselected_height + 1)
	$Expand/curve_high.set_y_pos(selected_index * unselected_height)
	if selected_index == 0 and expand_top_offset < 12:
		$Expand/curve_high.visible = false
	else:
		$Expand/curve_high.visible = true
	$Expand/vertical_high.set_y_pos(selected_index * unselected_height,expand_top_offset)
	$Expand/horiz_low.set_y_pos((selected_index * unselected_height) + selected_height - 1)
	$Expand/curve_low.set_y_pos((selected_index * unselected_height) + selected_height - 1)
	$Expand/vertical_low.set_y_pos(expand_bottom_offset + (buttons.size() * unselected_height) + (selected_height - unselected_height),selected_index * unselected_height + selected_height - 1)

func set_expand_time(time):
	$Expand/horiz_high.set_time(time)
	$Expand/curve_high.set_time(time)
	$Expand/vertical_high.set_time(time)
	$Expand/horiz_low.set_time(time)
	$Expand/curve_low.set_time(time)
	$Expand/vertical_low.set_time(time)
	$Expand/top_tail/shine.modulate.a = time
	$Expand/top_tail/shadow.modulate.a = time

func animate():
	var _function = func(time):
			set_expand_time(time)
	
	queue.add_anim(Anim.new(_function),ConfigAPI.load_screen_variable(screen,"animation","button_expand_time"))
	

func render():
	if selected_index == 0 and expand_top_offset == 0:
		top_tail.visible = true
	else:
		top_tail.visible = false
	if selected_index>=0 and selected_index < buttons.size():
		expand.visible = true
	else:
		expand.visible = false
	for button in buttons:
		custom_minimum_size.y += button.custom_minimum_size.y
	position_buttons()
	set_expand()
	set_expand_time(animation_time)


"""
Mostly a legacy function, but it stays just in case a button needs to be added manually or through code.
"""
func add_button(text: String, height = {"selected":32,"unselected":32}, function: Callable = func(arguments: Array):print("Tried to press button with an invalid or undefined function attached!; Arguments: ",arguments), icon = null) -> Object:
	var new_button = add_button_by_data({
		"text":text,
		"icon":icon,
		"height":height
	})
	new_button.set_function(function)
	return buttons[-1] # Enables external sources to access the button we just created. Probably rare, but just in case

"""
The preferred way to add a button, by passing data in the format described in the button.gd class.
"""
func add_button_by_data(data):
	var new_button = button_instance.instantiate()
	$ButtonContainer.add_child(new_button)
	new_button.settings(data)
	new_button.size.x = size.x
	new_button.custom_minimum_size.y = 32
	buttons.append(new_button)
	return buttons[-1] # Enables external sources to access the button we just created. Probably rare, but just in case

func remove_button(index):
	if index>=0 and index<buttons.size():
		var to_delete = buttons[index]
		if to_delete:
			to_delete.queue_free()
		buttons.remove_at(index)

func _ready() -> void:
	#expand_top = 0
	#expand_bottom = (unselected_height * buttons.size()) + 16 + (selected_height - unselected_height)
	render()

func _process(delta: float) -> void:
	inputs(delta)
	queue.update(delta)


# TEMPORARY - USED FOR DEBUGGING
var time_since_input = 0
var up_hold_time = 0
var down_hold_time = 0



func inputs(delta: float) -> void:
	if selected_index<0:
		selected_index=0
	if Input.is_action_pressed("Up") and up_hold_time <= 0:
		time_since_input = 0
		up_hold_time = 0
		render()
	if Input.is_action_pressed("Up"):
		up_hold_time += delta
	else:
		up_hold_time = 0
		
	if Input.is_action_pressed("Down") and down_hold_time <= 0:
		time_since_input = 0
		render()
	if Input.is_action_pressed("Down"):
		down_hold_time += delta
	else:
		down_hold_time = 0
	
	time_since_input += delta
