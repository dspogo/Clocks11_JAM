class_name ClockMinigameUI extends Node2D

var bars: Array[ClockMinigameMod.Bar]
var on_miss: bool
var player_bar: ClockMinigameMod.Bar

# Drawing variables
var draw_center: Vector2
var radius: float = 135.0
@export_group("Visual")
@export var color: Color = Color.BLANCHED_ALMOND
@export var thickness: float = 5
@export var plr_color: Color = Color.BLACK
@export var plr_size: float = 20
@export var shake_amplitude: float = .008
@export var hit_size: float = 10
@export var hit_color: Color = Color.CRIMSON
@export var defend_color:Color = Color.CRIMSON
@export var outline_color: Color = Color.BLACK
@export var outline_size: float = 3


func _ready() -> void:
	draw_center = get_viewport().get_visible_rect().size / 2


func _draw() -> void:
	draw_circle(draw_center, radius, color, false, thickness)
	
	if player_bar:
		var outline_angle: float = outline_size / radius / 2.5
		
		# Draw all bars
		for bar: ClockMinigameMod.Bar in bars:
			if bar == player_bar:
				continue
			
			var start_angle: float = ((bar.position - bar.width / 2) / 100) * TAU
			var end_angle: float = ((bar.position + bar.width / 2) / 100) * TAU
			
			
			
			match bar.type:
				
				ClockMinigameMod.BarType.HIT_BAR:
					draw_arc(draw_center, radius, start_angle - outline_angle, end_angle + outline_angle, 50, outline_color, hit_size + outline_size, true)
					draw_arc(draw_center, radius, start_angle, end_angle, 50, hit_color, hit_size)
				
				ClockMinigameMod.BarType.DEFEND_BAR, ClockMinigameMod.BarType.DEFEND_REVERSE_BAR, ClockMinigameMod.BarType.DEFEND_HEALTHY_BAR, ClockMinigameMod.BarType.DEFEND_TELEPORT_BAR, ClockMinigameMod.BarType.DEFEND_RUNNING_BAR:
					var true_size: float = bar.strength * hit_size
					
					draw_arc(draw_center, radius, start_angle - outline_angle, end_angle + outline_angle, 50, outline_color, true_size + outline_size, true)
					draw_arc(draw_center, radius, start_angle, end_angle, 50, defend_color, true_size)
		
		var coyote_width: float = player_bar.width * .9
		var plr_start_angle: float = (player_bar.position - coyote_width / 2) / 100.0 * TAU
		var plr_end_angle: float   = (player_bar.position + coyote_width / 2) / 100.0 * TAU
		var plr_bar_pos: Vector2 = draw_center
		
		if on_miss:
			plr_bar_pos *= Vector2(randf_range(1 - shake_amplitude, 1 + shake_amplitude), randf_range(1 - shake_amplitude, 1 + shake_amplitude))
		
		draw_arc(plr_bar_pos, radius, plr_start_angle - outline_angle, plr_end_angle + outline_angle, 50, outline_color, plr_size + outline_size, true)
		draw_arc(plr_bar_pos, radius, plr_start_angle, plr_end_angle, 50, plr_color, plr_size)


func sync_n_redraw(mod: ClockMinigameMod) -> void:
	on_miss = mod.stop_time > 0.0
	bars = mod.bars
	player_bar = mod.player_bar
	
	queue_redraw()
