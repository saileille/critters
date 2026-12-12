class_name CritterData
extends Resource
## The static data of a critter.

## The default critter image.
static var DEFAULT_SPRITE: Texture2D = preload("uid://cuirshtlt8tfc")

## The name of the critter.
@export var name: String

## The image of the critter.
@export var sprite: Texture2D

## The attack value of the critter.
@export_range(1, 10, 1, "or_greater") var _attack: int = 1

## The defence value of the critter.
@export_range(1, 10, 1, "or_greater") var defence: int = 1

## The speed value of the critter.
@export_range(1, 10, 1, "or_greater") var speed: int = 1

## How many hit points the critter can have at most.
@export_range(1, 500, 1, "or_greater") var max_hp: int = 100


## Create an instance of [Critter] from this data.
func create_instance() -> Critter:
	var critter: Critter = Critter.new()
	critter.initialise(self)
	return critter


## Get the attack power of this critter combined with the given [param card].
func get_attack_power(card: Card) -> float:
	return float(_attack) * card.attack_modifier
