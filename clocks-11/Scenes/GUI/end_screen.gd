class_name EndScreen extends Control

signal button_press

@onready var button: Button = $Button

func _ready() -> void:
	button.pressed.connect(func():
		button_press.emit()
		)

func appear() -> void:
	visible = true

func disappear() -> void:
	visible = false
