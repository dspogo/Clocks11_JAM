class_name World extends Node2D

# UI Paths
@onready var indicator: RichTextLabel = $CanvasLayer/MainUI/Indication
@onready var win_screen: EndScreen = $CanvasLayer/MainUI/WinScreen
@onready var lose_screen: EndScreen = $CanvasLayer/MainUI/LoseScreen
@onready var fade_rect: ColorRect = $CanvasLayer/Extra/Fade
@onready var score_label: ScoreText = $CanvasLayer/MainUI/Stats/Score
@onready var cash_label: ScoreText = $CanvasLayer/MainUI/Stats/Cash

@export var player: Player
@export var clock_minigame: ClockMinigame
@export var game_path: GamePath
@export var shop: Shop

enum GameState {WAITING, PLAYING, ENDED, SHOPPING}

var state: GameState = GameState.WAITING
var current_level: int = 0
var next_clock: Clock
var score: int = 0

#func _enter_tree() -> void:
	#Globals.game = self

func _ready() -> void:
	Globals.player = player
	
	fade_rect.visible = true
	win_screen.visible = false
	lose_screen.visible = false
	shop.disappear()
	on_screen_change()
	
	get_viewport().size_changed.connect(on_screen_change)
	
	clock_minigame.lose.connect(on_loss)
	clock_minigame.win.connect(on_win)
	
	clock_minigame.new_score.connect(func(val):
		score_label.change_stats(score + val)
		)
	
	shop.left.connect(leave_shop)
	
	# New game Plus (All data the same)
	win_screen.button_press.connect(new_game.bind(true))
	lose_screen.button_press.connect(new_game.bind(false))
	
	await rect_fade(true) 
	
	proceed_game()


func on_screen_change() -> void:
	clock_minigame.center_clock()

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

# GAME
## Decides what to do next
func proceed_game() -> void:
	print(current_level)
	
	if current_level >= game_path.path.size():
		new_game(true)
		return
	
	state = GameState.WAITING
	
	var level: GamePathLevel = game_path.path[current_level]
	
	match level.type:
		#Normal Clock Battle
		GamePathLevel.LevelType.CLOCK, GamePathLevel.LevelType.BOSS:
			# Sets the next clock, waiting for an action to start it
			next_clock = level.what
			
			indicator.visible = true
		
		GamePathLevel.LevelType.UPGRADE:
			state = GameState.SHOPPING
			
			enter_shop()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		action()

# Clock Minigame functions

func action() -> void:
	match state:
		
		GameState.WAITING:
			start_minigame(next_clock)
		
		GameState.PLAYING:
			clock_minigame.on_action()

func start_minigame(clock: Clock) -> void:
	state = GameState.PLAYING
	indicator.visible = false
	
	clock_minigame.start(player, clock)

func on_win() -> void:
	score += clock_minigame.mod.score + 100
	score_label.change_stats(score)
	clock_minigame.end()
	
	#Add money
	var money_to_add: float = 11.0 - (minf(player.start_health, next_clock.forced_starting_health) if next_clock.forced_starting_health > 0 else player.start_health)
	
	player.money += money_to_add
	cash_label.change_stats(round(player.money))
	# Proceed to next level
	current_level += 1
	proceed_game()

func on_loss() -> void:
	clock_minigame.end()
	state = GameState.ENDED
	lose_screen.appear()

# Shop function
## Open the shop with a random upgrade
func enter_shop()-> void:
	await rect_fade(false)
	
	shop.upgrade = player.available_upgrades.upgrades.pick_random()
	shop.available_upgrades = player.available_upgrades.upgrades.duplicate()
	shop.appear()

func leave_shop() -> void:
	fade_rect.visible = true
	fade_rect.modulate.a = 1.0
	shop.disappear()
	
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
