extends Control

const SECONDS_PER_HOUR: float = 3.0
const HOUR_TWEEN_TIME: float = 0.25
const CLOCK_SFX_PATH = "res://Assets/SFX/ClockTick.mp3"

@onready var hour_tex: TextureRect = $Hour
@onready var minutes_tex: TextureRect = $Minutes

var time: float = 0.0
var hour: int = 0
var hour_tween: Tween

func _ready() -> void:
	hour_tex.rotation = -PI / 2

func _process(delta: float) -> void:
	time += delta
	
	var new_hour: int = floori(time / SECONDS_PER_HOUR)
	if new_hour != hour:
		hour = new_hour
		animate_hour()
	
	minutes_tex.rotation = TAU * fposmod(time / SECONDS_PER_HOUR, 1.0)


func animate_hour() -> void:
	AudioManager.play(CLOCK_SFX_PATH)
	var target: float = PI / 6.0 * hour - PI / 2
	
	if hour_tween:
		hour_tween.kill()
	
	hour_tween = create_tween()
	hour_tween.tween_property(hour_tex, "rotation", target, HOUR_TWEEN_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
