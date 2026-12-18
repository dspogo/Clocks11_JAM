class_name UpgradeCard extends Control

@onready var description: Label = $UpgradeDescription
@onready var upgrade_name: RichTextLabel = $UpgradeName
@onready var icon: TextureRect = $UpgradeIcon
@onready var buy_button: BetterButton = $Buy


func change_upgrade(upgrd: PlayerUpgrade) -> void:
	description.text = upgrd.description
	upgrade_name.text = "[wave]" + upgrd.upgrade_name
	icon.texture = upgrd.icon
