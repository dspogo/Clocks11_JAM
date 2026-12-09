class_name ScoreText extends RichTextLabel

@export var symbol: String = ""

const SCORE_COUNT_TIME: float = 0.25

var current_score: int = 0
var tween: Tween

func _ready() -> void:
	text = str(current_score) + symbol

func change_stats(score: int) -> void:
	text = str(score) + symbol
	
	if tween and tween.is_valid():
		tween.kill()
	
	tween = create_tween()
	tween.tween_method(set_score_text, float(current_score), float(score), SCORE_COUNT_TIME)
	tween.tween_callback(set_final_score.bind(score))

func set_score_text(value: float) -> void:
	current_score = roundi(value)
	text = "[shake]%d" % current_score + symbol

func set_final_score(target: int) -> void:
	current_score = target
	text = str(target) + symbol
