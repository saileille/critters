class_name BattleScene
extends Node2D

@onready var ui: BattleUI = %UI

@export var _trainers_base: Array[Trainer]

## The different trainers in the battle.
var trainers: Array[TrainerBattleState]

## Check if the conditions are true for the battle to end.
var _battle_over: bool:
	get:
		var teams_alive: PackedInt32Array = []
		var cards_left: PackedInt32Array = []
		for team: TrainerBattleState in trainers:
			if team.trainer.is_alive:
				if !teams_alive.has(team._team):
					var _b: bool = teams_alive.append(team._team)
				if !cards_left.has(team._team) and (!team._card_hand.is_empty() or !team._draw_pile.is_empty()):
					var _b: bool = cards_left.append(team._team)

		return teams_alive.size() == 1 or cards_left.size() == 0


func _ready() -> void:
	for i: int in range(0, _trainers_base.size()):
		var trainer: Trainer = _trainers_base[i]
		var cards: Array[Card] = Card.get_all()
		for n: int in range(0, 40):
			trainer.cards.append(cards.pick_random())
		
		var battle_state: TrainerBattleState = TrainerBattleState.create(trainer, i, i)
		var _i: int = battle_state.end_turn.connect(_next_critter_action)
		battle_state.heal_team()
		trainers.append(battle_state)

	# Make the human trainer to always be first in the array.
	trainers.sort_custom(func(a: TrainerBattleState, b: TrainerBattleState) -> bool:
		return a.trainer.is_human and !b.trainer.is_human
	)

	ui.initialise(trainers)
	_next_critter_action()


## Do the action of the next critter.
func _next_critter_action() -> void:
	ui.update(trainers[0], trainers[1])
	
	if _battle_over:
		# TODO: Do something to end the battle.
		return
	
	var critter: CritterBattleState = _draw_next_acting_critter()
	var trainer: TrainerBattleState = trainers[critter._trainer_index]
	trainer.do_turn(critter, ui, trainers)


#func _simulate() -> void:
	#while !_battle_over:
		#await _simulate_round()


#func _simulate_round() -> void:
	#while _active_critters():
		#_active_critter = _draw_next_acting_critter()
		#if _active_critter.team != PLAYER_INDEX:
			#_simulate_turn()
		#else:
			#await _let_player_choose_card()


## Do stuff at the end of a round.
func _end_of_round() -> void:
	for team: TrainerBattleState in trainers:
		team.next_round()
	ui.update(trainers[0], trainers[1])


## Player's turn.
#func _let_player_choose_card() -> void:
	#ui._make_cards_selectable(trainers[PLAYER_INDEX])
	#await hidden


## Simulate a single critter's action.
#func _simulate_turn() -> void:
	#var trainer: TrainerBattleState = trainers[_active_critter.team]
	#var card: Card = trainer.choose_card(_active_critter)
	#var target: CritterBattleState = trainer.choose_hostile_target(_active_critter, card, _alive_critters())
#
	#_active_critter.attack_opponent(target, card)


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
