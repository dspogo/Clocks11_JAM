class_name SpinMinigameMod extends Node

signal win
signal lose


const MAX_HEALTH = 11.0
# TODO ALL MUST BE REPLACED
# player variables
const PLAYER_SPEED = 30
const MISS_COOLDOWN = .3
const START_HEALTH = 3.0
# clock variables
const CLOCK_HEALTH = 100
const SHRINK_RATE = 1.0 #-width per second
const NEW_BAR_TIME = 3.0


# Bar variable and class

enum BarType {PLAYER_BAR, DEFEND_BAR, DEFEND_REVERSE_BAR, DEFEND_HEALTHY_BAR, HIT_BAR}
const ATTACK_BAR_TYPES: Array[BarType] = [
	BarType.DEFEND_BAR,
	BarType.DEFEND_REVERSE_BAR,
	BarType.DEFEND_HEALTHY_BAR
	]

class Bar:
	## Bar's current position TODO (might not be necessary)
	var position: float
	## Bar's original width
	var width: float
	var type: BarType
	## Time "alive"
	var strength: int
	var is_static: bool
	
	func _init(bar_position: float, bar_strength: int, bar_is_static: bool, bar_width: float, bar_type: BarType) -> void:
		position = bar_position
		is_static = bar_is_static
		width = bar_width
		type = bar_type
		strength = bar_strength

static func new_bar(bar_type: BarType, bar_strength: int = 1, is_static: bool = true, bar_width: float = 5, position: float = randf() * 100) -> Bar:
	return Bar.new(position, bar_strength, is_static, bar_width, bar_type)


## Defines each bar
var bars: Array[Bar]
## Each type of bar and its time until new one
var bars_time: Dictionary = {
	BarType.DEFEND_BAR: NEW_BAR_TIME,
	BarType.HIT_BAR: NEW_BAR_TIME
}
var player_bar: Bar
var clock: Clock
var player: Player
var speed: float
var health: float = START_HEALTH
var miss_time: float = 0.0
var process_game_ready: bool = false

func reset() -> void:
	bars.clear()
	bars_time = {
		BarType.DEFEND_BAR: NEW_BAR_TIME,
		BarType.HIT_BAR: NEW_BAR_TIME
	}
	player_bar = null
	clock = null
	player = null
	speed = PLAYER_SPEED
	health = START_HEALTH
	miss_time = 0.0
	process_game_ready = false


func spawn_bar(type: BarType) -> void:
	var bar: Bar
	
	# Pick random attack
	if type == BarType.DEFEND_BAR:
		type = ATTACK_BAR_TYPES.pick_random()
		print(type)
	
	match type:
		BarType.HIT_BAR:
			bar = new_bar(BarType.HIT_BAR)
		
		BarType.DEFEND_BAR, BarType.DEFEND_REVERSE_BAR:
			bar = new_bar(type)
		
		# Healthy bar has more resistance
		BarType.DEFEND_HEALTHY_BAR:
			bar = new_bar(BarType.DEFEND_HEALTHY_BAR, 2)
	
	if bar:
		bars.append(bar)


func start() -> void:
	reset()
	
	process_game_ready = true
	#player = who
	#clock = what
	
	# Create the player bar
	player_bar = new_bar(BarType.PLAYER_BAR, -1, false)
	bars.append(player_bar)


func update(delta: float) -> void:
	if not process_game_ready:
		return
	
	var bars_to_erase: Array[Bar]
	
	# Main Logic
	for bar: Bar in bars:
		# Logic for each bar type
		match bar.type:
			
			# Player bar: Just move foward every frame or handle miss
			BarType.PLAYER_BAR:
				if miss_time > 0.0:
					miss_time -= delta
				else:
					bar.position += speed * delta
			
			BarType.HIT_BAR:
				bar.width -= SHRINK_RATE * delta
				
				if bar.width <= 0.0:
					bars_to_erase.append(bar)
			
			#Removes health if reaches end
			BarType.DEFEND_BAR, BarType.DEFEND_REVERSE_BAR, BarType.DEFEND_HEALTHY_BAR:
				bar.width -= SHRINK_RATE * delta
				
				if bar.width <= 0.0:
					health -= 1.0
					bars_to_erase.append(bar)
		
		# Make sure bar is inside the interval.
		if not bar.is_static:
			if bar.position > (100.0 + bar.width / 2):
				bar.position = bar.width / 2
			
			elif bar.position < (0.0 - bar.width / 2):
				bar.position = 100 - bar.width / 2
	
	if bars_to_erase.size():
		for bar: Bar in bars_to_erase:
			bars.erase(bar)
	
	# Create new bars
	for type: BarType in bars_time:
		bars_time[type] -= delta
		
		if bars_time[type] <= 0.0:
			spawn_bar(type)
			bars_time[type] = NEW_BAR_TIME
	
	if health >= MAX_HEALTH:
		win.emit()


func action() -> void:
	if miss_time > 0.0:
		return
	if not process_game_ready:
		return
	
	var plr_pos_left: float = player_bar.position - player_bar.width / 2
	var plr_pos_right: float = player_bar.position + player_bar.width / 2
	
	var on_bar: bool = false
	var bars_to_erase: Array[Bar]
	
	for bar in bars:
		if bar == player_bar:
			continue
		
		if ((bar.position - bar.width / 2) < plr_pos_right) and ((bar.position + bar.width / 2) > plr_pos_left):
			on_bar = true
			match bar.type:
				
				BarType.HIT_BAR:
					health += 1.0
					bars_to_erase.append(bar)
				
				BarType.DEFEND_BAR, BarType.DEFEND_HEALTHY_BAR:
					bar.strength -= 1
					if bar.strength <= 0:
						bars_to_erase.append(bar)
				
				# Inverts the direction of the player
				BarType.DEFEND_REVERSE_BAR:
					bars_to_erase.append(bar)
					
					speed = - speed
	
	if on_bar:
		if bars_to_erase.size():
			for bar: Bar in bars_to_erase:
				bars.erase(bar)
		
	else: # Players isn't on bar so a miss
		miss_time = MISS_COOLDOWN
