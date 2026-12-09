@tool
class_name BetterButton extends RichTextLabel

signal click

@onready var button: Button = $Button

@export var color_to: Color
@export var color: Color = Color.WHITE:
	set(val):
		modulate = val
		color = val

var original_text: String

func _ready() -> void:
	original_text = text
	bbcode_enabled = true
	button.mouse_entered.connect(on_hover)
	button.mouse_exited.connect(on_unhover)
	button.pressed.connect(click.emit)


func on_hover() -> void:
	text = "[shake]" + original_text
	modulate = color_to

func on_unhover() -> void:
	text = original_text
	modulate = color
