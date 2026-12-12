extends Node


var num_players := 32
var bus := "Master"

var available : Array[AudioStreamPlayer] = []  # The available players.
var queue : Array[String] = []  # The queue of sounds to play.


func _ready() -> void:
	if AudioServer.get_bus_index(bus) == -1:
		push_error("AudioManager: bus '%s' doesn't exist" % bus)
	
	for i in num_players:
		var p := AudioStreamPlayer.new()
		add_child(p)
		available.append(p)
		p.connect("finished", _on_stream_finished.bind(p))
		p.bus = bus


func _on_stream_finished(stream : AudioStreamPlayer) -> void:
	# When finished playing a stream, make the player available again.
	available.append(stream)


func play(sound_path : String, min_pitch := 1.0, max_pitch := 1.1, volume := 0.0) -> AudioStreamPlayer:
	queue.append(sound_path)

	var pitch: float = min_pitch + (max_pitch - min_pitch) * randf()

	if available.is_empty():
		push_error("Couldn't play audio. bruh")
		return
	
	var streamer : AudioStreamPlayer = available.pop_back()

	streamer.pitch_scale = pitch
	streamer.volume_db = volume

	streamer.stream = load(queue.pop_front())
	streamer.play()
	

	return streamer

func stop(streamer: AudioStreamPlayer) -> void:
	if not is_instance_valid(streamer):
		return
	
	streamer.stop()
	
	# stop() doesn't emit "finished", so the player has to be returned manually
	if not available.has(streamer):
		available.append(streamer)

func fade_out(streamer: AudioStreamPlayer, time: float = 1.0) -> void:
	if not is_instance_valid(streamer) or not streamer.playing:
		return
	
	var tween := create_tween()
	tween.tween_property(streamer, "volume_db", -60.0, time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	
	await tween.finished
	
	stop(streamer)
