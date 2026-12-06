class_name SpinMinigame extends Node2D

@export var ui: SpinMinigameUI
@export var mod: SpinMinigameMod

func _ready() -> void:
	start()

func start() -> void:
	if not mod or not ui:
		push_warning("mod or ui not assigned")
		return
	
	mod.start()
	ui.sync_n_redraw(mod)

func _process(delta: float) -> void:
	if not mod or not ui:
		return
	
	if not mod.process_game_ready:
		return
	
	mod.update(delta)
	ui.sync_n_redraw(mod)

func _unhandled_input(event: InputEvent) -> void:
	if not mod or not ui:
		return
	
	if not mod.process_game_ready:
		return
	
	if event.is_action_pressed("action"):
		mod.action()
		ui.sync_n_redraw(mod)
