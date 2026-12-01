class_name Trainer
extends Resource
## Instance of a trainer.

## The static data of this trainer.
var data: TrainerData

## The critters of this trainer.
var critters: Array[Critter]

## The cards this trainer has.
var cards: Array[Card]

## Whether this trainer is a human or not.
var is_human: bool

## Whether this trainer is 'alive' (i.e. can continue battle) or not.
var is_alive: bool:
	get:
		for critter: Critter in critters:
			if critter.is_alive:
				return true
		return false


## Initialise the trainer.
func initialise(resource: TrainerData) -> void:
	data = resource
	_initialise_critters()


## Initialise the critters.
func _initialise_critters() -> void:
	for c: CritterData in data.critters:
		critters.append(c.create_instance())
