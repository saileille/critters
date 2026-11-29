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


## Handle a critter's turn.
func do_turn() -> void:
	pass


func attack_opponent(opponent: CritterBattleState, card: Card) -> void:
	@warning_ignore("integer_division", "narrowing_conversion")
	var damage: float = critter.data._get_attack_power(card)

	damage = float(damage) * (100.0 / (100.0 + float(opponent.critter.data.defence)))

	opponent.critter.hp -= damage
	turn_cooldown += 1
	print("{0} attacks {1} with {2} damage. {1} has {3} HP left...".format([
		critter.data.name, opponent.critter.data.name, damage, opponent.critter.hp
	]))
