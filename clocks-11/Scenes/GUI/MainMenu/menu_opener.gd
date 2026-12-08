@tool
class_name MenuOpener extends Button

@export var menu : PackedScene

@export var open_mode : OpenBehavior = OpenBehavior.HIDE_OWNER_MENU


enum OpenBehavior {
	HIDE_OWNER_MENU,
	CLOSE_OWNER_MENU,
}

func _pressed() -> void:
# func open() -> void:
	if not owner is Menu:
		return

	if not menu:
		push_error("MenuOpener tried to open with no menu set. If you want to close")
		return
	
	var new := menu.instantiate()

	owner.add_sibling(new)

	match open_mode :
		OpenBehavior.HIDE_OWNER_MENU :
			owner.hide_menu()

		OpenBehavior.CLOSE_OWNER_MENU:
			owner.close_menu()
	
	if not new is Menu:
		return
	
	new.menu_closed.connect(menu_closed)

func menu_closed() -> void:
	owner.open_menu()

func _ready() -> void:
	update_configuration_warnings()


func _get_configuration_warnings() -> PackedStringArray:
	var result := PackedStringArray()

	if not owner is Menu:
		result.push_back("Owner must inherit Menu")
	
	if not menu:
		result.push_back("Menu not set up. MenuOpener has no use")

	return result
