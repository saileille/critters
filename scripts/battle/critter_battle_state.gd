class_name CritterBattleState

var critter: Critter

## What the trainer's index in [member BattleScene.trainers] is.
var trainer_index: int

## The amount of time this [CritterData] must wait for the next turn. Cannot go
## below 0.
var turn_cooldown: int:
	set(value):
		turn_cooldown = max(0, value)

## Used to prevent friendly fire.
var team: int

var is_ready: bool:
	get:
		return turn_cooldown == 0


static func create(c: Critter, t_index: int, t: int) -> CritterBattleState:
	var battle_state: CritterBattleState = CritterBattleState.new()
	battle_state.initialise(c, t_index, t)
	return battle_state


func initialise(c: Critter, i: int, t: int) -> void:
	critter = c
	trainer_index = i
	team = t
