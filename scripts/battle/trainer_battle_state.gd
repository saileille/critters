class_name TrainerBattleState
## Trainer in a battle.

## Emitted when the trainer chooses a card.
signal card_chosen(card: Card, critter: CritterBattleState, trainers: Array[TrainerBattleState], ui: BattleUI)

## Emitted when the trainer chooses a target.
signal target_chosen(target: CritterBattleState, critter: CritterBattleState, card: Card, ui: BattleUI)

## Emitted when a critter ends its turn.
signal end_turn

## How many cards the trainer should have at the beginning of a battle.
const INITIAL_HAND_SIZE: int = 5

## How many cards the trainer can have in hand at most.
const MAX_HAND_SIZE: int = 5

## How many cards the trainer gets in a turn, provided that the amount of cards in hand does not go above
## [member MAX_HAND_SIZE].
const NEW_CARDS_PER_TURN: int = 1

## The trainer data.
var trainer: Trainer

## The trainer's team of critters.
var critters: Array[CritterBattleState]

## What team the trainer is part of in the battle.
var team: int

## What cards the trainer has in hand.
var card_hand: Array[Card]

## What cards the trainer has in the draw pile.
var draw_pile: Array[Card]

## Get critters that can act right now.
var available_critters: Array[CritterBattleState]:
	get:
		var available: Array[CritterBattleState] = critters.filter(func(c: CritterBattleState) -> bool:
			return not card_hand.is_empty() and c.critter.is_alive and c.is_ready
		)
		return available

## The critters in party that are alive at the moment.
var alive_critters: Array[CritterBattleState]:
	get:
		var alive: Array[CritterBattleState] = critters.filter(func(c: CritterBattleState) -> bool:
			return c.critter.is_alive
		)
		return alive


## Create a new object.
static func create(t: Trainer, trainer_index: int, tm: int) -> TrainerBattleState:
	var battle_state: TrainerBattleState = TrainerBattleState.new()
	battle_state.initialise(t, trainer_index, tm)
	return battle_state


## Initialise the object.
func initialise(t: Trainer, trainer_index: int, tm: int) -> void:
	trainer = t
	team = tm

	var _i: int = card_chosen.connect(_after_card_chosen)
	_i = target_chosen.connect(_on_turn_end)

	for critter: Critter in t.critters:
		critters.append(CritterBattleState.create(critter, trainer_index, team))

	draw_pile = trainer.cards.duplicate()
	for n: int in range(0, INITIAL_HAND_SIZE):
		_draw_card()


## Handle the turn of this particular trainer.
func do_turn(critter: CritterBattleState, ui: BattleUI, trainers: Array[TrainerBattleState]) -> void:
	print("{0}'s turn (trainer: {1})".format([critter.critter.data.name, trainer.data.name]))
	if trainer.is_human:
		_choose_card(critter, ui, trainers)
	else:
		_ai_choose_card(critter, ui, trainers)


## Do stuff for the next round.
func next_round() -> void:
	for critter: CritterBattleState in critters:
		critter.turn_cooldown -= 1

	var cards_drawn: int = 0
	while card_hand.size() < MAX_HAND_SIZE and cards_drawn < NEW_CARDS_PER_TURN:
		_draw_card()
		cards_drawn += 1


## Fully heal the entire team.
func heal_team() -> void:
	for critter: CritterBattleState in critters:
		critter.critter.hp = Constants.INT64_MAX


## Have the human choose a card during their turn.
func _choose_card(critter: CritterBattleState, ui: BattleUI, trainers: Array[TrainerBattleState]) -> void:
	ui.make_cards_selectable(self, critter, trainers)


## Have an AI choose a card during their turn.
func _ai_choose_card(critter: CritterBattleState, ui: BattleUI, trainers: Array[TrainerBattleState]) -> void:
	var card: Card = card_hand.pick_random()
	assert(card != null)
	card_chosen.emit(card, critter, trainers, ui)


## Handle what happens after a card is chosen.
func _after_card_chosen(card: Card, critter: CritterBattleState, trainers: Array[TrainerBattleState], ui: BattleUI) -> void:
	print("Card {0} chosen".format([card.name]))
	if not card.has_target:
		_on_turn_end(null, critter, card, ui)
		return

	var valid_targets: Array[CritterBattleState] = []
	if card.targets_hostile_critter:
		valid_targets.append_array(_get_hostile_targets(trainers))
	if card.targets_friendly_critter:
		valid_targets.append_array(_get_friendly_targets(trainers))

	if trainer.is_human:
		_choose_target(critter, card, valid_targets, ui)
	else:
		_ai_choose_target(critter, card, valid_targets, ui)


## Get all critters that are hostile to this team.
func _get_hostile_targets(trainers: Array[TrainerBattleState]) -> Array[CritterBattleState]:
	var targets: Array[CritterBattleState] = []
	for t: TrainerBattleState in trainers:
		if t.team != team:
			targets.append_array(t.alive_critters)

	return targets


## Get all critters that are friendly to this team.
func _get_friendly_targets(trainers: Array[TrainerBattleState]) -> Array[CritterBattleState]:
	var targets: Array[CritterBattleState] = []
	for t: TrainerBattleState in trainers:
		if t.team == team:
			targets.append_array(t.alive_critters)

	return targets


## Have the human choose a target.
func _choose_target(critter: CritterBattleState, card: Card, targets: Array[CritterBattleState], ui: BattleUI) -> void:
	# Unselecting in case the player changes their mind and chooses another
	# card.
	ui.make_critter_targets_unselectable()
	ui.make_critter_targets_selectable(self, critter, card, targets, ui)


## Have AI choose a target for the given critter and card.
func _ai_choose_target(critter: CritterBattleState, card: Card, targets: Array[CritterBattleState], ui: BattleUI) -> void:
	var target: CritterBattleState = targets.pick_random()
	target_chosen.emit(target, critter, card, ui)


## Handle what at a turn's end.
func _on_turn_end(target: CritterBattleState, critter: CritterBattleState, card: Card, ui: BattleUI) -> void:
	if target != null:
		print("{0} chosen as target".format([target.critter.data.name]))

	card.apply_effect(critter, target)
	_take_card_from_hand(card)
	ui.make_cards_unselectable()
	ui.make_critter_targets_unselectable()
	end_turn.emit()


## Take a card from draw pile and put it in the trainer's hand.
func _draw_card() -> void:
	card_hand.append(draw_pile.pop_at(randi_range(0, draw_pile.size() - 1)))


## Take the given card from trainer's hand.
func _take_card_from_hand(card: Card) -> void:
	for i: int in range(0, card_hand.size()):
		var c: Card = card_hand[i]
		if card == c:
			card_hand.pop_at(i)
			return
	
	# Make sure the code execution never gets here.
	assert(false)
