class_name ClockMinigame extends Node2D

signal new_score
signal win
signal lose

const CLOCK_TWEEN_TIME: float = .78
const HIT_COLOR: Color = Color("#a53030")

const TICK_SFX_PATH = "res://Assets/SFX/ClockTick.mp3"
const HIT_SFX_PATH = "res://Assets/SFX/Click2.mp3"

@onready var clock_outer: Sprite2D = $Clock/ClockBg/ClockOuter
@onready var clock_node: Node2D = $Clock
@onready var hour_pointer: Sprite2D = $Clock/HourPointer
@onready var  minute_pointer: Sprite2D = $Clock/MinutePointer

@export var ui: ClockMinigameUI
@export var mod: ClockMinigameMod

var old_score: int
var old_time: int

var hour_pointer_tween: Tween
var hit_tween: Tween
var clock_change_tween: Tween

func _ready() -> void:
	mod.hit.connect(clock_hit)

func change_clock(clock: Clock, animate: bool = false) -> void:
	
	if clock_change_tween and clock_change_tween.is_valid():
		clock_change_tween.kill()
		center_clock()
	
	if not animate or not clock_outer.texture:
		if clock and clock.clock_sprite:
			clock_outer.texture = clock.clock_sprite
		return
	 
	
	var target_y: float  = get_viewport().get_visible_rect().size.y + clock_outer.texture.get_size().y * clock_outer.scale.y / 2
	clock_change_tween = create_tween()
	clock_change_tween.tween_property(clock_node, "position:y", target_y, CLOCK_TWEEN_TIME).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	
	clock_change_tween.tween_callback(func():
		if clock.clock_sprite:
			clock_outer.texture = clock.clock_sprite
	)
	
	clock_change_tween.tween_property(clock_node, "position:y", (get_viewport().get_visible_rect().size / 2).y, CLOCK_TWEEN_TIME).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN_OUT)
	
	await clock_change_tween.finished
	
	return

func start(player: Player, clock: Clock) -> void:
	if not mod or not ui:
		push_warning("mod or ui not assigned")
		return
	
	if hour_pointer_tween:
		hour_pointer_tween.kill()
	
	change_clock(clock)
	
	old_score = -1
	old_time = floori(mod.health)
	hour_pointer.rotation = 0.0
	animate_clock(player.start_health)
	center_clock()
	mod.start(player, clock)
	ui.sync_n_redraw(mod)
	ui.visible = true

func end() -> void:
	mod.reset()
	ui.visible = false


func _process(delta: float) -> void:
	if not mod or not ui:
		return
	
	if not mod.process_game_ready:
		return
	
	var game_state = mod.update(delta)
	ui.sync_n_redraw(mod)
	
	if game_state == mod.State.WIN:
		win.emit(mod.perfect_game)
		animate_clock(mod.MAX_HEALTH)
		return
	elif game_state == mod.State.LOSE:
		lose.emit()
		return
	
	if old_score != mod.score:
		old_score = mod.score
		new_score.emit(old_score)
		
		if mod.health == old_time:
			AudioManager.play(HIT_SFX_PATH)
	
	var hour: int = floori(mod.health)
	if hour != old_time:
		if hour < old_time:
			animate_clock() # health went down
		old_time = hour
	
	old_time = hour
	
	if mod.player_bar:
		var min_target = PI / 60 * mod.player_bar.time
		minute_pointer.rotation = rotate_toward(minute_pointer.rotation, min_target, delta)


func on_action() -> void:
	mod.action()
	ui.sync_n_redraw(mod)

func clock_hit() -> void:
	AudioManager.play(TICK_SFX_PATH)
	animate_clock(floor(mod.health))
	
	if hit_tween:
		hit_tween.kill()
	
	clock_outer.modulate = HIT_COLOR
	
	hit_tween = create_tween()
	hit_tween.tween_property(clock_outer, "modulate", Color.WHITE, .125).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)

func animate_clock(time: float = floor(mod.health)) -> void:
	var target: float = PI / 6 * time - PI / 2
	var smallest_angle: float = hour_pointer.rotation + angle_difference(hour_pointer.rotation, target)
	
	if hour_pointer_tween:
		hour_pointer_tween.kill()
	
	hour_pointer_tween = create_tween()
	hour_pointer_tween.tween_property(hour_pointer, "rotation", smallest_angle, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func center_clock(center: Vector2 = get_viewport().get_visible_rect().size / 2) -> void:
	clock_node.position = center
	ui.draw_center = center
