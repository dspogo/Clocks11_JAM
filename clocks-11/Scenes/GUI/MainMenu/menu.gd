class_name Menu extends Control

@onready var fade_rect: ColorRect = $Fade

signal menu_hidden
signal menu_opened
signal menu_closed

var fade_tween: Tween

func close_menu() -> void:
	if fade_tween:
		return
	
	menu_closed.emit()
	
	fade_tween = create_tween()
	fade_tween.tween_property(fade_rect, "modulate:a", 1.0, Globals.FADE_TWEEN_TIME)
	
	await fade_tween.finished
	
	#queue_free()
	return


func hide_menu() -> void:
	visible = false
	menu_hidden.emit()

func open_menu() -> void:
	visible = true
	menu_opened.emit()
