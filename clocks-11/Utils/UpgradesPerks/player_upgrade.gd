class_name PlayerUpgrade extends Resource

enum Stat {BAR_WIDTH, BAR_SPEED, MISS_COOLDOWN, ATTACK_SPAWN, START_HEALTH, WIN_CASH}

@export var upgrade_name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var cost: int = 10

@export var stat: Stat
## Amount to add/remove
@export var amount: float = 1.0 
## Multiplier for the stat
@export var multiplier: float = 1.0
