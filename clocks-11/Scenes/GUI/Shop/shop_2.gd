class_name Shop2 extends Node2D

signal left

const BUY_SFX_PATH = "res://Assets/SFX/Buy.mp3"
const ERROR_SFX_PATH = "res://Assets/SFX/No.mp3"
const CLICK_SFX_PATH = "res://Assets/SFX/Click.mp3"

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var upgrade_card_box: HBoxContainer = $CanvasLayer/Upgrade/HBoxContainer
@onready var fade_rect: ColorRect = $CanvasLayer/Extra/Fade

var upgrade_cards: Array[UpgradeCard] = []
## Upgrade shown on each card (same index as upgrade_cards, null = sold or empty)
var card_upgrades: Array[PlayerUpgrade] = []

var fade_tween: Tween


func _ready() -> void:
	# get_children() can't be cast to a typed array, so fill it manually
	for child in upgrade_card_box.get_children():
		if child is UpgradeCard:
			upgrade_cards.append(child)
	
	card_upgrades.resize(upgrade_cards.size())
	
	for i in upgrade_cards.size():
		upgrade_cards[i].buy_button.click.connect(on_buy.bind(i))
	


## Gives each card a different random upgrade. Call before appear().
func stock_cards() -> void:
	var pool: Array[PlayerUpgrade] = Globals.player.available_upgrades.upgrades.duplicate()
	pool.shuffle() # shuffled and taken in order = no repeats
	
	for i in upgrade_cards.size():
		if i < pool.size():
			card_upgrades[i] = pool[i]
			upgrade_cards[i].visible = true
			upgrade_cards[i].change_upgrade(pool[i])
		else:
			card_upgrades[i] = null # fewer upgrades than cards
			upgrade_cards[i].visible = false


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


func on_buy(index: int) -> void:
	var upgrade: PlayerUpgrade = card_upgrades[index]
	if upgrade == null:
		return
	
	if Globals.player.money < upgrade.cost:
		AudioManager.play(ERROR_SFX_PATH)
		return
	
	AudioManager.play(BUY_SFX_PATH)
	Globals.player.money -= upgrade.cost
	Globals.player.apply_upgrade(upgrade)
	
	# Sold: can't be bought twice
	card_upgrades[index] = null
	
	on_leave()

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
