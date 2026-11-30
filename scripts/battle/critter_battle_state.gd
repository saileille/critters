class_name CritterBattleState

var critter: Critter

## What the trainer's index in [member BattleScene.trainers] is.
var _trainer_index: int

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


static func create(c: Critter, trainer_index: int, t: int) -> CritterBattleState:
	var battle_state: CritterBattleState = CritterBattleState.new()
	battle_state._initialise(c, trainer_index, t)
	return battle_state


func _initialise(c: Critter, i: int, t: int) -> void:
	critter = c
	_trainer_index = i
	team = t
