class_name CritterBattleState
## Critter in battle.

## The critter itself.
var critter: Critter

## What the trainer's index in [member BattleScene.trainers] is.
var trainer_index: int

## The amount of time this critter must wait for the next turn. Cannot go
## below 0.
var turn_cooldown: int:
	set(value):
		turn_cooldown = max(0, value)

## What team the critter is part of. Used to prevent friendly fire.
var team: int

## Whether the critter is ready to act.
var is_ready: bool:
	get:
		return turn_cooldown == 0


## Create a new object.
static func create(c: Critter, t_index: int, t: int) -> CritterBattleState:
	var battle_state: CritterBattleState = CritterBattleState.new()
	battle_state.initialise(c, t_index, t)
	return battle_state


## Initialise the object.
func initialise(c: Critter, i: int, t: int) -> void:
	critter = c
	trainer_index = i
	team = t
