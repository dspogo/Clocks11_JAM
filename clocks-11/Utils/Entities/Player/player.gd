class_name Player extends Node

const DEFAULT_WIDTH = 1.0
const DEFAULT_SPEED = 35.0
const DEFAULT_MISS_COOLDOWN = .4
const DEFAULT_ATTACK_SPAWN = 2.89
const DEFAULT_START_HEALTH = 3.0
const STARTING_MONEY = 0.0
const MONEY_PER_GAME = 5.0

@export var available_upgrades: PlayerUpgrades

@export_group("Stats")
@export var bar_width: float = DEFAULT_WIDTH
@export var bar_speed: float = DEFAULT_SPEED
@export var miss_cooldown: float = DEFAULT_MISS_COOLDOWN
@export var attack_spawn: float = DEFAULT_ATTACK_SPAWN
## Attacks's width shrink rate (1.0 = 1.0 width / sec)
@export var attack_shrink_rate: float = 1.0
## Time where it starts between 0.0 - 11.0
@export var start_health: float = DEFAULT_START_HEALTH
@export var win_money: float = MONEY_PER_GAME

var money: float = 0.0:
	set(val):
		money = val
		Globals.game.cash_label.change_stats(roundi(val))

func reset_stats() -> void:
	bar_width = DEFAULT_WIDTH
	bar_speed = DEFAULT_SPEED
	miss_cooldown = DEFAULT_MISS_COOLDOWN
	attack_spawn = DEFAULT_ATTACK_SPAWN
	start_health = DEFAULT_START_HEALTH
	
	money = STARTING_MONEY

func apply_upgrade(upgrade: PlayerUpgrade) -> void:
	match upgrade.stat:
		
		PlayerUpgrade.Stat.BAR_WIDTH:
			bar_width += upgrade.amount
			bar_width *= upgrade.multiplier
			
			bar_width = minf(3.0, abs(bar_width))
		
		PlayerUpgrade.Stat.BAR_SPEED:
			bar_speed += upgrade.amount
			bar_speed *= upgrade.multiplier
			
			bar_speed = max(15.0, bar_speed)
		
		PlayerUpgrade.Stat.MISS_COOLDOWN:
			miss_cooldown += upgrade.amount
			miss_cooldown *= upgrade.multiplier
			
			miss_cooldown = maxf(0.1, miss_cooldown)
		
		PlayerUpgrade.Stat.ATTACK_SPAWN:
			attack_spawn += upgrade.amount
			attack_spawn *= upgrade.multiplier
			
			attack_spawn = maxf(0.85, attack_spawn)
		
		PlayerUpgrade.Stat.START_HEALTH:
			start_health += upgrade.amount
			
			start_health = minf(9.0, start_health)
		
		PlayerUpgrade.Stat.WIN_CASH:
			win_money *= upgrade.amount
			win_money += upgrade.multiplier
