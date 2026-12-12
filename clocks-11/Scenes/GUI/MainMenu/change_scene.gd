class_name ChangeSceneButton extends Button

const MIN_LOAD_TIME = 1.61

@onready var button: BetterButton = $BetterButton

@export_file("*.tscn") var game_scene: String
@export var progress_label: Label

var progress: Array = []
var loading_time: float = 0.0


func _ready() -> void:
	progress_label.hide()
	
	button.click.connect(on_pressed)


func on_pressed() -> void:
	await owner.show_story()
	
	disabled = true
	loading_time = 0.0
	progress_label.text = "0%"
	progress_label.show()
	
	var tween := create_tween()
	tween.tween_method(func(v: float): progress_label.text = "%d%%" % v, 0.0, 99.0, MIN_LOAD_TIME)
	await tween.finished
	
	await owner.close_menu()
	
	Globals.game_loaded.emit()
	
	owner.queue_free()
	#
	#await owner.show_story()
	#
	#var error: Error = ResourceLoader.load_threaded_request(game_scene)
	#if error != OK:
		#printerr("Failure")
		#return
	#
	#disabled = true
	#loading_time = 0.0
	#progress_label.text = "0%"
	#progress_label.show()
	#set_process(true)

#
#func _process(delta: float) -> void:
	#loading_time += delta
	#var status := ResourceLoader.load_threaded_get_status(game_scene, progress)
	#
	#if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		#progress_label.text = "%d%%" % minf(progress[0] * 100, 98)
	#elif status == ResourceLoader.THREAD_LOAD_LOADED:
		#progress_label.text = "98%" if loading_time < MIN_LOAD_TIME - 0.2 else "99%"
		#if loading_time >= MIN_LOAD_TIME:
			#set_process(false)
			#Globals.game_loaded.emit()
			#
			#change_scene()
		#
	#else:
		#set_process(false)
		#disabled = false
		#printerr("Failure loading scene")
#
#func change_scene() -> void:
	#await owner.close_menu()
	#
	#get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(game_scene))
