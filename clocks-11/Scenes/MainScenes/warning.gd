class_name Warning extends Control

const WHOLE_TIME: float = 0.4
const TYPE_SPEED: float = 0.03

@onready var panel: Panel = $Panel
@onready var warn_label: RichTextLabel = $RichTextLabel

enum Type {SHAKY, WAVY}

var tween: Tween 

func _ready() -> void:
	panel.size.x = 0.0
	warn_label.visible_ratio = 0.0

func show_warn(warning: String, color: Color, effect: Type, warn_time: float = 3.5) -> void:
	if tween:
		tween.kill()
	
	warn_label.modulate = color
	warn_label.visible_ratio = 0.0
	panel.size.x = 0.0
	warn_label.text = warning
	
	match effect:
		Type.SHAKY:
			warn_label.text = "[shake]" + warning
		Type.WAVY:
			warn_label.text = "[wave]" + warning
	
	var type_time: float = warn_label.get_total_character_count() * TYPE_SPEED
	
	tween = create_tween()
	tween.tween_property(panel, "size:x", size.x, WHOLE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(warn_label, "visible_ratio", 1.0, type_time)
	
	await get_tree().create_timer(warn_time + WHOLE_TIME).timeout
	
	hide_warn()
	return

func hide_warn() -> void:
	if tween:
		tween.kill()
	
	tween = create_tween().set_parallel(true)
	tween.tween_property(panel, "size:x", 0.0, WHOLE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(warn_label, "modulate:a", 0.0, WHOLE_TIME / 2)
	
	await tween.finished
	
	return
