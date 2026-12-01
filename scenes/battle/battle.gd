class_name BattleScene
extends Node2D


## The different trainers in the battle.
var trainers: Array[TrainerBattleState]

## Check if the conditions are true for the battle to end.
var _battle_over: bool:
	get:
		var teams_alive: PackedInt32Array = []
		var cards_left: PackedInt32Array = []
		for team: TrainerBattleState in trainers:
			if team.trainer.is_alive:
				if not teams_alive.has(team.team):
					var _b: bool = teams_alive.append(team.team)
				if not cards_left.has(team.team) and (not team.card_hand.is_empty() or not team.draw_pile.is_empty()):
					var _b: bool = cards_left.append(team.team)

		return teams_alive.size() == 1 or cards_left.size() == 0

## The UI of the battle.
@onready var ui: BattleUI = %UI


## Get the battle ready.
func _ready() -> void:
	var trainer_data: Array[TrainerData] = TrainerData.get_all()
	var _i: int = trainer_data.resize(2)

	for i: int in range(0, trainer_data.size()):
		var trainer: Trainer = trainer_data[i].create_instance()
		trainer.is_human = i == 0
		
		var cards: Array[Card] = Card.get_all()
		for n: int in range(0, 40):
			trainer.cards.append(cards.pick_random())
		
		var battle_state: TrainerBattleState = TrainerBattleState.create(trainer, i, i)
		_i = battle_state.end_turn.connect(_next_critter_action)
		trainers.append(battle_state)

	# Make the human trainer to always be first in the array.
	trainers.sort_custom(func(a: TrainerBattleState, b: TrainerBattleState) -> bool:
		return a.trainer.is_human and not b.trainer.is_human
	)

	ui.initialise(trainers)
	_next_critter_action()


## Do the action of the next critter.
func _next_critter_action() -> void:
	ui.update(trainers[0], trainers[1])
	
	if _battle_over:
		# TODO: Do something at the end of the battle.
		return
	
	var critter: CritterBattleState = _draw_next_acting_critter()
	var trainer: TrainerBattleState = trainers[critter.trainer_index]
	trainer.do_turn(critter, ui, trainers)


## Do stuff at the end of a round (i.e. when all critters have had their turn).
func _end_of_round() -> void:
	for team: TrainerBattleState in trainers:
		team.next_round()
	ui.update(trainers[0], trainers[1])


## Get all critters that can act.
func _active_critters() -> Array[CritterBattleState]:
	var critters: Array[CritterBattleState] = []
	for team: TrainerBattleState in trainers:
		critters.append_array(team.available_critters)
	return critters


## Get all critters that are still alive.
func _alive_critters() -> Array[CritterBattleState]:
	var critters: Array[CritterBattleState] = []
	for team: TrainerBattleState in trainers:
		critters.append_array(team.alive_critters)
	return critters


## Draw the next critter that acts.
func _draw_next_acting_critter() -> CritterBattleState:
	var critters: Array[CritterBattleState] = _active_critters()
	
	# End the current round if there are no critters that can act.
	while critters.is_empty():
		_end_of_round()
		critters = _active_critters()
	
	var speeds: PackedFloat32Array = critters.map(func(c: CritterBattleState) -> float:
		return c.critter.data.speed
	)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	return critters[rng.rand_weighted(speeds)]
