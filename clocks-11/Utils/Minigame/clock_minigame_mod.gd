class_name ClockMinigameMod extends Node

signal new_bar_notice
signal hit
signal multiplier_changed

const MAX_HEALTH = 11.0
const DEFAULT_DEFENCE_SPAWN = 3.0
## Small stop after events for smoother gameplay 
const EVENT_STOP_TIME = 0.05
const MUTIPLIER_DOWN_RATE = 0.026
const MULTIPLIER_COOLDOWN = 1.5

# Bar variable and class
#Prob better way. To add new don't forget to add in clock class and drawing part.
enum BarType {PLAYER_BAR, DEFEND_BAR, DEFEND_REVERSE_BAR, DEFEND_HEALTHY_BAR, DEFEND_TELEPORT_BAR, DEFEND_RUNNING_BAR, HIT_BAR}

class Bar:
	## Bar's current position TODO (might not be necessary)
	var position: float
	## Bar's original width
	var width: float
	var type: BarType
	## Time "alive"
	var time: float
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

enum State {PROGRESS, LOSE, WIN, NULL}


var score: int
var perfect_game: bool = true
var multiplier: float = 1.0
var multiplier_cooldown = 0.0
## Defines each bar
var bars: Array[Bar]
var player_bar: Bar
var clock: Clock
var defence_spawn_time: float
var player: Player
var attack_spawn_time: float
var health: float
var speed: float
var stop_time: float = 0.0
var process_game_ready: bool = false

func reset() -> void:
	score = 0
	perfect_game = true
	bars.clear()
	player_bar = null
	clock = null
	defence_spawn_time = DEFAULT_DEFENCE_SPAWN
	player = null
	attack_spawn_time = Player.DEFAULT_ATTACK_SPAWN
	health = Player.DEFAULT_START_HEALTH
	speed = Player.DEFAULT_SPEED
	stop_time = 0.0
	process_game_ready = false


func spawn_bar(type: BarType) -> void:
	var bar: Bar
	
	# Pick random attack
	if type == BarType.DEFEND_BAR:
		type = clock.defences.pick_random()
	
	var position: float = randf() * 100
	
	match type:
		
		BarType.HIT_BAR:
			bar = new_bar(BarType.HIT_BAR, 1, true, 5, position)
		
		BarType.DEFEND_BAR:
			bar = new_bar(type, 1, true, 5, position)
			
			new_bar_notice.emit("Default", position)
		
		BarType.DEFEND_REVERSE_BAR:
			bar = new_bar(type, 1, true, 5, position)
			
			new_bar_notice.emit("Inverter", position)
		
		BarType.DEFEND_TELEPORT_BAR:
			bar = new_bar(type, 1, true, 5, position)
			
			new_bar_notice.emit("Teleport", position)
		
		# Healthy bar has more resistance
		BarType.DEFEND_HEALTHY_BAR:
			bar = new_bar(type, 2, true, 5, position)
			
			new_bar_notice.emit("Healthy", position)
		
		BarType.DEFEND_RUNNING_BAR:
			bar = new_bar(type, 1, false, 5, position)
			
			new_bar_notice.emit("Running", position)
	
	if bar:
		bars.append(bar)


func start(who: Player, what: Clock) -> void:
	reset()
	
	process_game_ready = true
	player = who
	clock = what
	speed = player.bar_speed
	health = player.start_health if clock.forced_starting_health < 1 else clock.forced_starting_health
	defence_spawn_time = clock.defences_spawn
	attack_spawn_time = player.attack_spawn
	
	# Create the player bar
	player_bar = new_bar(BarType.PLAYER_BAR, -1, false, player.bar_width)
	bars.append(player_bar)


## like process. Returns if the player is on the game
func update(delta: float) -> State:
	if not process_game_ready:
		return State.NULL
	
	if multiplier_cooldown > 0.0:
		multiplier_cooldown -= delta
	else:
		var real_mult: float = floorf(multiplier)
		
		if multiplier > real_mult:
			multiplier = maxf(multiplier - MUTIPLIER_DOWN_RATE * delta, real_mult)
		elif real_mult > 1.0:
			multiplier = real_mult - 0.01
			multiplier_cooldown = MULTIPLIER_COOLDOWN
			multiplier_changed.emit(multiplier)
	
	var bars_to_erase: Array[Bar]
	
	# Main Logic
	for bar: Bar in bars:
		bar.time += delta
		
		# Logic for each bar type
		match bar.type:
			
			# Player bar: Just move foward every frame or handle miss
			BarType.PLAYER_BAR:
				if stop_time > 0.0:
					stop_time -= delta
				else:
					bar.position += speed * delta
			
			BarType.HIT_BAR:
				bar.width -= player.attack_shrink_rate * delta
				
				if bar.width <= 0.0:
					
					bars_to_erase.append(bar)
			
			#Removes health if reaches end
			BarType.DEFEND_BAR, BarType.DEFEND_REVERSE_BAR, BarType.DEFEND_TELEPORT_BAR:
				bar.width -= clock.defences_shrink_rate * delta
				
				if bar.width <= 0.0:
					score -= 10
					health -= 1.0
					bars_to_erase.append(bar)
					multiplier_on_miss()
			
			BarType.DEFEND_HEALTHY_BAR:
				bar.width -= (clock.defences_shrink_rate / 2.1) * delta
				
				if bar.width <= 0.0:
					score -= 10
					health -= 1.0
					bars_to_erase.append(bar)
					multiplier_on_miss()
			
			BarType.DEFEND_RUNNING_BAR:
				bar.width -= (clock.defences_shrink_rate / 10) * delta
				bar.position += speed / 2.2 * delta
				
				if bar.width <= 0.0:
					score -= 10
					health -= 1.0
					bars_to_erase.append(bar)
					multiplier_on_miss()
		
		# Make sure bar is inside the interval.
		if not bar.is_static:
			bar.position = fposmod(bar.position, 100.0)
	
	if bars_to_erase.size():
		for bar: Bar in bars_to_erase:
			bars.erase(bar)
		
		perfect_game = false 
	
	# Create new bars
	defence_spawn_time -= delta
	attack_spawn_time -= delta
	
	if defence_spawn_time <= 0.0:
		# spawns a random defence from the clock's defences
		spawn_bar(BarType.DEFEND_BAR)
		defence_spawn_time = clock.defences_spawn
	
	elif attack_spawn_time <= 0.0:
		spawn_bar(BarType.HIT_BAR)
		attack_spawn_time = player.attack_spawn
	
	if health >= MAX_HEALTH:
		return State.WIN
	
	elif health < 0.0:
		return State.LOSE
	
	return State.PROGRESS


func action() -> void:
	if stop_time > 0.0:
		return
	if not process_game_ready:
		return
	
	var on_bar: bool = false
	var bars_to_erase: Array[Bar]
	
	for bar in bars:
		if bar == player_bar:
			continue
		
		var distance: float = absf(fposmod(bar.position - player_bar.position + 50.0, 100.0) - 50.0)
		
		if distance < (bar.width + player_bar.width) / 2:
			on_bar = true
			match bar.type:
				
				BarType.HIT_BAR:
					add_score(int(100 / bar.time))
					health += 1.0
					bars_to_erase.append(bar)
					hit.emit()
				
				BarType.DEFEND_BAR, BarType.DEFEND_HEALTHY_BAR, BarType.DEFEND_RUNNING_BAR:
					add_score(int(30 / bar.time))
					
					bar.strength -= 1
					if bar.strength <= 0:
						bars_to_erase.append(bar)
				
				# Inverts the direction of the player
				BarType.DEFEND_REVERSE_BAR:
					add_score(int(30 / bar.time))
					bars_to_erase.append(bar)
					
					speed = - speed
				
				# Teleport to the other half
				BarType.DEFEND_TELEPORT_BAR:
					add_score(int(30 / bar.time))
					bars_to_erase.append(bar)
					
					player_bar.position = fposmod(bar.position + 50.0, 100.0)
					
					stop_time = EVENT_STOP_TIME
			
	
	if on_bar:
		multiplier_on_hit()
		
		if bars_to_erase.size():
			
			for bar: Bar in bars_to_erase:
				bars.erase(bar)
		
	else: # Players isn't on bar so a miss
		stop_time = player.miss_cooldown


func add_score(val: int) -> void:
	score += val * floori(multiplier)

func multiplier_on_hit() -> void:
	multiplier += 0.101
	multiplier_changed.emit(multiplier)
	
	multiplier_cooldown = MULTIPLIER_COOLDOWN

func multiplier_on_miss() -> void:
	if floori(multiplier) > 1:
		multiplier = maxf(1.0, floorf(multiplier) - 1.0)
		
		multiplier_changed.emit(multiplier)
	
	multiplier_cooldown = MULTIPLIER_COOLDOWN
