class_name World extends Node2D

# UI Paths
@onready var indicator: Label = $CanvasLayer/Control/Indication


@export var player: Player
@export var clock_minigame: ClockMinigame
@export var game_path: GamePath

var current_level: int = 0
var next_clock: Clock
var on_minigame: bool = false


func _enter_tree() -> void:
	Globals.game = self

func _ready() -> void:
	Globals.player = player
	
	clock_minigame.lose.connect(on_loss)
	clock_minigame.win.connect(on_win)
	proceed_game()


## Decides what to do next
func proceed_game() -> void:
	var level: GamePathLevel = game_path.path[current_level]
	
	match level.type:
		#Normal Clock Battle
		GamePathLevel.LevelType.CLOCK, GamePathLevel.LevelType.BOSS:
			next_clock = level.what
			
			indicator.visible = true
		
		GamePathLevel.LevelType.UPGRADE:
			#TODO
			pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		action()


func action() -> void:
	if not on_minigame:
		start_minigame(next_clock)
	else:
		clock_minigame.on_action()


func start_minigame(clock: Clock) -> void:
	on_minigame = true
	indicator.visible = false
	
	clock_minigame.start(player, clock)

func on_win() -> void:
	clock_minigame.end()
	on_minigame = false
	
	# Proceed to next level
	current_level += 1
	proceed_game()

func on_loss() -> void:
	clock_minigame.end()
	
	#TODO GAME END
