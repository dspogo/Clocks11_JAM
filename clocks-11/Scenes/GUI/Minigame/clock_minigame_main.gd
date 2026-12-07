class_name ClockMinigame extends Node2D

signal win
signal lose

@export var ui: ClockMinigameUI
@export var mod: ClockMinigameMod


func start(player: Player, clock: Clock) -> void:
	if not mod or not ui:
		push_warning("mod or ui not assigned")
		return
	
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
		win.emit()
	elif game_state == mod.State.LOSE:
		lose.emit()

func on_action() -> void:
	mod.action()
	ui.sync_n_redraw(mod)
