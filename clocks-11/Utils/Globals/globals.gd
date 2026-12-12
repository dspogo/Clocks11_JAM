extends Node

@warning_ignore("unused_signal")
signal game_loaded

const FADE_TWEEN_TIME = 0.4

const HOVER_SFX_PATH = "res://Assets/SFX/Hover.mp3"

const DIALOGUE: Array[String] = [
	"This must be a warning.",
	"What's this?\nGotta be careful!",
	"11 O'Clock?",
	"This can't be a coincidence!",
	"WHO DID THIS!?",
	"Something must be wrong.",
	"you broke my clock.",
	"I must be careful!",
	"I'll look into this!",
	"Weirdo",
	"I don't like this one bit.",
	"This must be a sign!",
	"This clock is cursed.",
	"I KNEW IT!",
	"I bet this was weird neighbor!",
	"I thought it was 3 P:M.",
	"What will happen at 11?"
]

var game: World
var player: Player


func _ready() -> void:
	get_tree().node_added.connect(hover_sfx)
	
	hover_sfx(get_tree().root)


func hover_sfx(node: Node) -> void:
	if node is BaseButton:
		if not node.mouse_entered.is_connected(play_hover):
			node.mouse_entered.connect(play_hover)
	
	for child in node.get_children():
		hover_sfx(child)

func play_hover() -> void:
	AudioManager.play(HOVER_SFX_PATH, 1.5, 1.55, -1)
