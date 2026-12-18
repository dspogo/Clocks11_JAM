class_name Menu extends Control

signal rand_click

const CLICK_SFX_PATH = "res://Assets/SFX/Click.mp3"
const MUSIC_PATH = "res://Assets/Music/06. Hidden Cavern.mp3"

@onready var fade_rect: ColorRect = $Fade
@onready var story_tex: TextureRect = $Story
@onready var story_helper: RichTextLabel = $StoryIndication
@onready var clock: Control = $TextureRect/Clock

signal menu_hidden
signal menu_opened
signal menu_closed

var fade_tween: Tween

var story_tween: Tween
var current_story_pos: float = 0.0
var music: bool = true
var song: AudioStreamPlayer

func _ready() -> void:
	while music:
		song = AudioManager.play(MUSIC_PATH, 1.0, 1.0, -10.0)
		await song.finished

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		rand_click.emit()


func close_menu() -> void:
	if fade_tween:
		return
	
	menu_closed.emit()
	
	fade_tween = create_tween()
	fade_tween.tween_property(fade_rect, "modulate:a", 1.0, Globals.FADE_TWEEN_TIME)
	
	await fade_tween.finished
	
	#queue_free()
	return


func hide_menu() -> void:
	visible = false
	menu_hidden.emit()

func open_menu() -> void:
	visible = true
	menu_opened.emit()

func slide_story(target: float) -> void:
	if story_tween and story_tween.is_running():
		story_tween.kill()
		story_tex.position.x = current_story_pos
	
	current_story_pos = target
	story_tween = create_tween()
	story_tween.tween_property(story_tex, "position:x", target, 0.79).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

func show_story() -> void:
	clock.process_mode = Node.PROCESS_MODE_DISABLED
	AudioManager.play(CLICK_SFX_PATH)
	story_helper.visible = true
	story_tex.position.x = 0
	current_story_pos = 0.0
	story_tex.visible = true
	
	await rand_click
	AudioManager.play(CLICK_SFX_PATH)
	slide_story(-1152)
	
	await rand_click
	AudioManager.play(CLICK_SFX_PATH)
	slide_story(-2304)
	
	await rand_click
	AudioManager.play(CLICK_SFX_PATH)
	
	if story_tween.is_running():
		story_tween.kill()
		story_tex.position.x = current_story_pos
	
	story_helper.visible = false
	
	if song:
		AudioManager.fade_out(song)
	
	return
