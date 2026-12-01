class_name Critter
extends Resource
## Instance of [CritterData].

## The static data of the critter.
@export var data: CritterData

## The ID of this critter.
var id: int

## The HP of the critter. When setting the value, automatically makes sure it
## never drops below 0 or goes above [member max_hp].
var hp: int:
	set(value):
		hp = clamp(value, 0, data.max_hp)

## Check if the critter is alive.
var is_alive: bool:
	get:
		return hp > 0


## Initialise the critter.
func initialise(resource: CritterData) -> void:
	data = resource
	hp = data.max_hp
	id = IdManager.generate_id()
