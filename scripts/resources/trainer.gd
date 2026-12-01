class_name Trainer
extends Resource

## The name of the trainer.
@export var name: String

## Whether this trainer is a human or not.
@export var is_human: bool

## The critters in this trainer's team.
@export var critters: Array[Critter]

## The cards this trainer has.
var cards: Array[Card]

## Whether this trainer is 'alive' (i.e. can continue battle) or not.
var is_alive: bool:
	get:
		for critter: Critter in critters:
			if critter.is_alive:
				return true
		return false
