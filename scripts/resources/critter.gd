class_name CritterData
extends Resource

## The default critter sprite.
static var DEFAULT_SPRITE: Texture2D = preload("uid://cuirshtlt8tfc")

@export var name: String
@export var sprite: Texture2D
@export_range(1, 10, 1, "or_greater") var _attack: int = 1
@export_range(1, 10, 1, "or_greater") var defence: int = 1
@export_range(1, 10, 1, "or_greater") var speed: int = 1

var max_hp: int = 100

## Create an instance from this data.
func create_instance() -> Critter:
	var critter: Critter = Critter.new()
	critter.initialise(self)
	return critter


func _get_attack_power(card: Card) -> float:
	return float(_attack) * card._attack_modifier
