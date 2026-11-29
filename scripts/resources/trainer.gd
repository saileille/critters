class_name Trainer
extends Resource

@export var name: String

## Whether this trainer is a human or not.
@export var is_human: bool

@export var critters: Array[Critter]

var cards: Array[Card]

var is_alive: bool:
	get:
		for critter: Critter in critters:
			if critter.is_alive:
				return true
		return false
