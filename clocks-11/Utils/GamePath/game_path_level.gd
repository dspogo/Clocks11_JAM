@tool
class_name GamePathLevel extends Resource

enum LevelType {CLOCK, UPGRADE, BOSS}

@export var type: LevelType
@export var what: Clock
