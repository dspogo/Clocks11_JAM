extends TextureRect

const DIALOGUE_DURATION: float = 3.0
const SLIDE_TIME: float = 0.4

@onready var original_pos: Vector2 = position
@onready var label = $Label

var dialogue_tween: Tween
var position_hidden: Vector2


func _ready() -> void:
	position_hidden = Vector2(get_viewport_rect().size.x + 12.0, original_pos.y)
	visible = false

func do_dialogue(dialogue: String) -> void:
	if dialogue_tween:
		dialogue_tween.kill()
	
	label.text = dialogue
	position = position_hidden
	visible = true
	
	dialogue_tween = create_tween()
	
	dialogue_tween.tween_property(self, "position", original_pos, SLIDE_TIME).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	
	dialogue_tween.tween_interval(DIALOGUE_DURATION)
	
	dialogue_tween.tween_property(self, "position", position_hidden, SLIDE_TIME).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	
	await dialogue_tween.finished
	
	visible = false
