@tool
class_name Shop extends Node2D

signal left

const REROLL_COST = 2.0

const BUY_SFX_PATH = "res://Assets/SFX/Buy.mp3"
const ERROR_SFX_PATH = "res://Assets/SFX/No.mp3"
const CLICK_SFX_PATH = "res://Assets/SFX/Click.mp3"

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var description: Label = $CanvasLayer/Upgrade/UpgradeDescription
@onready var upgrade_name: RichTextLabel = $CanvasLayer/Upgrade/UpgradeName
@onready var price: RichTextLabel = $CanvasLayer/Upgrade/Price
@onready var icon: TextureRect = $CanvasLayer/Upgrade/UpgradeIcon
@onready var buy_button: BetterButton = $CanvasLayer/Upgrade/VBoxContainer/Buy
@onready var reroll_button: BetterButton = $CanvasLayer/Upgrade/VBoxContainer/Reroll
@onready var leave_button: BetterButton = $CanvasLayer/Upgrade/VBoxContainer/Leave
@onready var fade_rect: ColorRect = $CanvasLayer/Extra/Fade

@export var upgrade: PlayerUpgrade = null:
	set(val):
		change_upgrade(val)
		upgrade = val

var available_upgrades: Array[PlayerUpgrade]

var fade_tween: Tween


func change_upgrade(upgrd: PlayerUpgrade) -> void:
	description.text = upgrd.description
	upgrade_name.text = "[wave]" + upgrd.upgrade_name
	icon.texture = upgrd.icon
	price.text = str(upgrd.cost) + " $"

func _ready() -> void:
	buy_button.click.connect(on_buy)
	reroll_button.click.connect(reroll)
	leave_button.click.connect(on_leave)

func appear() -> void:
	if fade_tween and fade_tween.is_running():
		return
	
	fade_rect.modulate.a = 1.0
	fade_rect.visible = true
	visible = true
	canvas_layer.visible = true
	
	fade_tween = create_tween()
	fade_tween.tween_property(fade_rect, "modulate:a", 0.0, Globals.FADE_TWEEN_TIME)
	await fade_tween.finished
	
	fade_rect.visible = false

func disappear() -> void:
	visible = false
	canvas_layer.visible = false


func on_buy() -> void:
	if Globals.player.money < upgrade.cost:
		AudioManager.play(ERROR_SFX_PATH)
		print("NOt enough cash")
		return
	
	AudioManager.play(BUY_SFX_PATH)
	Globals.player.money -= upgrade.cost
	Globals.player.apply_upgrade(upgrade)
	
	reroll(false)

func reroll(buy: bool = true) -> void:
	if buy:
		if Globals.player.money < REROLL_COST:
			AudioManager.play(ERROR_SFX_PATH)
			print("NOt enough cash")
			return
		
		AudioManager.play(BUY_SFX_PATH)
		Globals.player.money -= REROLL_COST
	
	if upgrade and available_upgrades.has(upgrade):
		available_upgrades.erase(upgrade)
	
	if available_upgrades.size() <= 0:
		available_upgrades = Globals.player.available_upgrades.upgrades.duplicate()
	
	upgrade = available_upgrades.pick_random()

func on_leave() -> void:
	if fade_tween and fade_tween.is_running():
		return
	
	AudioManager.play(CLICK_SFX_PATH)
	
	fade_rect.modulate.a = 0.0
	fade_rect.visible = true
	
	fade_tween = create_tween()
	fade_tween.tween_property(fade_rect, "modulate:a", 1.0, Globals.FADE_TWEEN_TIME)
	
	await fade_tween.finished
	
	left.emit()
