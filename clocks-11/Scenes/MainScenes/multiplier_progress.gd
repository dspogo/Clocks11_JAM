extends TextureProgressBar

const DURATION = .173
const LABEL_DURATION = .25

@onready var label: Label = $Label

var tween: Tween
var multiplier: float
var real_multiplier: int

func _ready() -> void:
	var mod = Globals.game.clock_minigame.mod
	mod.multiplier_changed.connect(update_multiplier)
	
	multiplier = mod.multiplier
	real_multiplier = floori(multiplier)
	value = (multiplier - floorf(multiplier)) * max_value
	label.text = str(real_multiplier) + "x"

func _process(_delta: float) -> void:
	var new: float = Globals.game.clock_minigame.mod.multiplier
	if new != multiplier:
		update_multiplier(new, false)

func update_multiplier(val: float, animate: bool = true) -> void:
	multiplier = val
	
	var mult: int = floori(val)
	var progress: float = (val - floorf(val)) * max_value
	var went_up: bool = mult > real_multiplier
	
	if mult != real_multiplier:
		real_multiplier = mult
		label.text = str(mult) + "x"
	
	if not animate:
		if not (tween and tween.is_running()):
			value = progress
		return
	
	if tween:
		tween.kill()
	
	tween = create_tween().set_parallel(true)
	tween.tween_property(self, "value", progress, DURATION) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	if went_up:
		label.scale = Vector2.ONE * 1.4
	
	tween.tween_property(label, "scale", Vector2.ONE, LABEL_DURATION).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
