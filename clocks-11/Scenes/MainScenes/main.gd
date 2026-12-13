class_name World extends Node2D

const TABLE_TWEEN_TIME: float = 0.6
const BAR_TWEEN_TIME: float = 2.0

const CLICK_SFX_PATH = "res://Assets/SFX/Click.mp3"
const CLOCK_MUSIC_PATH = "res://Assets/Music/13. Magic Temple.mp3"
const BOOS_MUSIC_PATH = "res://Assets/Music/15. Volcanic Crater.mp3"
const SHOP_MUSIC_PATH = "res://Assets/Music/10. Dwarven Mine.mp3"
const MUSIC_VOLUME = -10.0

# UI Paths
@onready var main_canvas: CanvasLayer = $CanvasLayer
@onready var warning: Warning = $CanvasLayer/MainUI/Warning
@onready var indicator: RichTextLabel = $CanvasLayer/MainUI/Indication
@onready var bar_indicator: RichTextLabel = $CanvasLayer/MainUI/BarIndication/BarIndicationTempTemplate
@onready var bar_nodes: Control = $CanvasLayer/MainUI/BarIndication
@onready var win_screen: EndScreen = $CanvasLayer/MainUI/WinScreen
@onready var lose_screen: EndScreen = $CanvasLayer/MainUI/LoseScreen
@onready var fade_rect: ColorRect = $CanvasLayer/Extra/Fade
@onready var score_label: ScoreText = $CanvasLayer/MainUI/Stats/Score
@onready var cash_label: ScoreText = $CanvasLayer/MainUI/Stats/Cash
@onready var dialogue_tex: TextureRect = $CanvasLayer/MainUI/TextureRect

@onready var bg: Node2D = $Background
@onready var table: Sprite2D = $Background/Table
@onready var table_pos1: Marker2D = $Background/TablePos1
@onready var table_pos2: Marker2D = $Background/TablePos2

@export var player: Player
@export var clock_minigame: ClockMinigame
@export var game_path: GamePath
@export var shop: Shop
@export var clock_textures: Array[Texture2D]

enum GameState {WAITING, PLAYING, ENDED, SHOPPING}

var state: GameState = GameState.WAITING
var music_player: AudioStreamPlayer
var music_path: String
var current_level: int = 0
var next_clock: Clock
var score: int = 0
var perfects: int = 0

# After beating all default levels
var infinite_level: int = 0
var special_gap: int = 2
var boss_next: bool = false

var table_tween: Tween


func _enter_tree() -> void:
	Globals.game = self

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	visible = false
	main_canvas.visible = false
	
	Globals.player = player
	
	table.position = table_pos1.position
	fade_rect.visible = true
	win_screen.visible = false
	lose_screen.visible = false
	shop.disappear()
	on_screen_change()
	score_label.change_stats(score)
	cash_label.change_stats(round(player.money))
	
	get_viewport().size_changed.connect(on_screen_change)
	
	clock_minigame.lose.connect(on_loss)
	clock_minigame.win.connect(on_win)
	
	clock_minigame.new_score.connect(func(val):
		score_label.change_stats(score + val)
		)
	
	clock_minigame.mod.new_bar_notice.connect(func(val, pos):
		show_bar_notice(val, pos)
		)
	
	shop.left.connect(leave_shop)
	
	win_screen.button_press.connect(new_game.bind(true))
	lose_screen.button_press.connect(new_game.bind(false))
	
	Globals.game_loaded.connect(start, CONNECT_ONE_SHOT)

func start() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	main_canvas.visible = true
	
	await rect_fade(true)
	
	proceed_game()


func on_screen_change() -> void:
	var center: Vector2 = get_viewport().get_visible_rect().size / 2
	clock_minigame.center_clock(center)
	
	bg.position.x = center.x


func rect_fade(fade_out: bool) -> void:
	var target
	
	if fade_out:
		target = 0.0
		fade_rect.modulate.a = 1.0
	else:
		target = 1.0
		fade_rect.modulate.a = 0.0
	
	fade_rect.visible = true
	
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(fade_rect, "modulate:a", target, Globals.FADE_TWEEN_TIME)
	
	await fade_tween.finished
	
	fade_rect.visible = false
	
	return


func move_table(target: Marker2D) -> void:
	if table_tween and table_tween.is_running():
		table_tween.kill()
	
	table_tween = create_tween()
	table_tween.tween_property(table, "position", target.position, TABLE_TWEEN_TIME).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)


# GAME
## Decides what to do next
func proceed_game() -> void:
	print(current_level)
	
	var level: GamePathLevel
	if current_level < game_path.path.size():
		level = game_path.path[current_level]
	else:
		level = make_level()
	
	match level.type:
		#Normal Clock Battle
		GamePathLevel.LevelType.CLOCK:
			# Sets the next clock, waiting for an action to start it
			next_clock = level.what
			
			play_music(CLOCK_MUSIC_PATH)
			
			await change_clock()
			
			indicator.visible = true
			
			state = GameState.WAITING
		
		GamePathLevel.LevelType.BOSS:
			next_clock = level.what
			
			play_music(BOOS_MUSIC_PATH)
			
			warning.show_warn("BOSS", Color("#752438"), Warning.Type.SHAKY)
			
			await change_clock()
			
			indicator.visible = true
			
			state = GameState.WAITING
		
		GamePathLevel.LevelType.UPGRADE:
			state = GameState.SHOPPING
			
			enter_shop()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		action()
		
		AudioManager.play(CLICK_SFX_PATH)

# Clock Minigame functions

func action() -> void:
	match state:
		
		GameState.WAITING:
			start_minigame(next_clock)
		
		GameState.PLAYING:
			clock_minigame.on_action()

func change_clock(clock: Clock = next_clock) -> void:
	await clock_minigame.change_clock(clock, true)
	
	

func show_bar_notice(bar_name: String, pos: float) -> void:
	var bar_label: RichTextLabel = bar_indicator.duplicate()
	bar_label.text = bar_name
	bar_label.visible = true
	
	var angle: float = pos / 100 * TAU
	var radius: float = clock_minigame.ui.radius + 50
	var true_pos: Vector2 = clock_minigame.ui.draw_center + Vector2.from_angle(angle) * radius
	
	bar_nodes.add_child(bar_label)
	bar_label.position = true_pos - bar_label.size / 2.0
	
	var bar_tween: Tween = create_tween()
	bar_tween.tween_property(bar_label, "modulate:a", 0.0, BAR_TWEEN_TIME)
	
	await bar_tween.finished
	
	bar_label.queue_free()

func start_minigame(clock: Clock) -> void:
	state = GameState.PLAYING
	indicator.visible = false
	
	clock_minigame.start(player, clock)

func on_win(perfect_game: bool) -> void:
	if perfect_game:
		perfects += 1
		warning.show_warn("Perfect x" + str(perfects) , Color("#c65197"), Warning.Type.WAVY)
	else:
		perfects = 0
	
	score += clock_minigame.mod.score + 150 * (perfects + 1)
	score_label.change_stats(score)
	clock_minigame.end()
	
	#Add money
	var money_to_add: float = 11.0 - (minf(player.start_health, next_clock.forced_starting_health) if next_clock.forced_starting_health > 0 else player.start_health)
	money_to_add += player.win_money
	
	player.money += money_to_add
	
	# Proceed to next level
	current_level += 1
	proceed_game()
	dialogue_tex.do_dialogue(Globals.DIALOGUE.pick_random())

func on_loss() -> void:
	stop_music()
	clock_minigame.end()
	state = GameState.ENDED
	lose_screen.appear()

## Next level of the endless run: 2-3 clocks, then a shop or boss (alternating)
func make_level() -> GamePathLevel:
	var level := GamePathLevel.new()
	
	if special_gap <= 0:
		special_gap = randi_range(2, 3)
		
		if boss_next:
			level.type = GamePathLevel.LevelType.BOSS
			level.what = make_clock(true)
			infinite_level += 1
		else:
			level.type = GamePathLevel.LevelType.UPGRADE
		
		boss_next = not boss_next
		return level
	
	special_gap -= 1
	level.type = GamePathLevel.LevelType.CLOCK
	level.what = make_clock(false)
	infinite_level += 1
	return level


func make_clock(boss: bool) -> Clock:
	var level: float = float(infinite_level)
	var boss_mult: float = 1.3 if boss else 1.0
	
	var clock: Clock = Clock.new()
	clock.clock_sprite = clock_textures.pick_random()
	
	clock.defences_width = randf_range(clock.defences_width - 1.0, clock.defences_width + 1.0)
	clock.defences_spawn = maxf(0.7, (3.0 - level * 0.1) * randf_range(0.85, 1.15) / boss_mult)
	clock.defences_shrink_rate = minf(clock.defences_width * player.bar_speed / 100.0, (1.25 + level * 0.07) * randf_range(0.9, 1.2) * boss_mult)
	
	if boss and (level >= 4.0 and randf() < 0.3):
		clock.forced_starting_health = float(clampi(roundi(8.0 - level * 0.25 - randf_range(0.0, 2.0)), 3, 8))
	
	var defences: Array[ClockMinigameMod.BarType] = clock.defences.duplicate()
	clock.defences.clear()
	
	if boss:
		defences.erase(ClockMinigameMod.BarType.DEFEND_HEALTHY_BAR)
	
	defences.shuffle()
	var count: int = defences.size() if boss else mini(defences.size(), 1 + int(level / 3.0))
	for i in count:
		var type: ClockMinigameMod.BarType = defences[i]
		
		clock.defences.append(type)
		
	return clock


# Shop function
## Open the shop with a random upgrade
func enter_shop()-> void:
	play_music(SHOP_MUSIC_PATH)
	await rect_fade(false)
	
	clock_minigame.visible = false
	shop.upgrade = player.available_upgrades.upgrades.pick_random()
	shop.available_upgrades = player.available_upgrades.upgrades.duplicate()
	shop.appear()
	move_table(table_pos2)

func leave_shop() -> void:
	fade_rect.visible = true
	fade_rect.modulate.a = 1.0
	shop.disappear()
	clock_minigame.visible = true
	move_table(table_pos1)
	
	await rect_fade(true)
	
	current_level += 1
	proceed_game()

# General Game functions

func new_game(plus: bool) -> void:
	current_level = 0
	
	if not plus:
		player.reset_stats()
		score = 0
		score_label.change_stats(0)
		lose_screen.disappear()
	else:
		win_screen.disappear()
	
	proceed_game()


func play_music(path: String) -> void:
	if music_path == path:
		return
	
	stop_music()
	music_path = path
	start_music(path)

func stop_music() -> void:
	if music_player:
		music_player.finished.disconnect(on_music_end)
		AudioManager.fade_out(music_player)
		music_player = null
	
	music_path = ""

func start_music(path: String) -> void:
	music_player = AudioManager.play(path, 1.0, 1.0, MUSIC_VOLUME)
	
	if music_player:
		music_player.finished.connect(on_music_end)

func on_music_end() -> void:
	if music_path.is_empty():
		return
	
	start_music(music_path)
