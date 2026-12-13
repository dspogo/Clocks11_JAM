@tool
class_name Clock extends Resource

@export_category("Visual")
@export var clock_name: String = "Clock Name"
@export var clock_sprite: Texture2D 

@export_category("Gameplay")
@export var forced_starting_health: float = -1.0
## How much time between the spawn of a defence.
@export var defences_spawn: float = 3.0
## How much it removes ( 1.0 = removes 1 health)
@export var defences_damage: float = 1.0
@export var defences_width: float = 5.0
## Defence's width shrink rate (1.0 = 1.0 width / sec)
@export var defences_shrink_rate: float = 1.25
## Randomly chosen every "Defences Spawn" secs
@export var defences: Array[ClockMinigameMod.BarType] = [
	ClockMinigameMod.BarType.DEFEND_BAR,
	ClockMinigameMod.BarType.DEFEND_REVERSE_BAR,
	ClockMinigameMod.BarType.DEFEND_HEALTHY_BAR,
	ClockMinigameMod.BarType.DEFEND_TELEPORT_BAR,
	ClockMinigameMod.BarType.DEFEND_RUNNING_BAR
	]
