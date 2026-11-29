class_name TrainerBattleState

static var INITIAL_HAND_SIZE: int = 5
static var MAX_HAND_SIZE: int = 5
static var NEW_CARDS_PER_TURN: int = 1

## Emitted when the trainer chooses a card.
signal card_chosen(card: Card, critter: CritterBattleState, trainers: Array[TrainerBattleState], ui: BattleUI)

## Emitted when the trainer chooses a target.
signal target_chosen(target: CritterBattleState, critter: CritterBattleState, card: Card, ui: BattleUI)

## Emitted when a critter ends its turn.
signal end_turn

var trainer: Trainer
var _critters: Array[CritterBattleState]

var _team: int

var _card_hand: Array[Card]
var _draw_pile: Array[Card]

## Get critters that can act right now.
var available_critters: Array[CritterBattleState]:
	get:
		var available: Array[CritterBattleState] = _critters.filter(func(c: CritterBattleState) -> bool:
			return !_card_hand.is_empty() and c.critter.is_alive and c.is_ready
		)
		return available

## The critters in party that are alive at the moment.
var alive_critters: Array[CritterBattleState]:
	get:
		var alive: Array[CritterBattleState] = _critters.filter(func(c: CritterBattleState) -> bool:
			return c.critter.is_alive
		)
		return alive


static func create(t: Trainer, trainer_index: int, team: int) -> TrainerBattleState:
	var battle_state: TrainerBattleState = TrainerBattleState.new()
	battle_state._initialise(t, trainer_index, team)
	return battle_state


func _initialise(t: Trainer, trainer_index: int, team: int) -> void:
	trainer = t
	_team = team

	var _i: int = card_chosen.connect(_after_card_chosen)
	_i = target_chosen.connect(_on_turn_end)

	for critter: Critter in t.critters:
		_critters.append(CritterBattleState.create(critter, trainer_index, team))

	_draw_pile = trainer.cards.duplicate()
	for n: int in range(0, INITIAL_HAND_SIZE):
		_draw_card()


## Handle the turn of this particular trainer.
func do_turn(critter: CritterBattleState, ui: BattleUI, trainers: Array[TrainerBattleState]) -> void:
	if trainer.is_human:
		_choose_card(critter, ui, trainers)
	else:
		_ai_choose_card(critter, ui, trainers)


## Have the human choose a card during their turn.
func _choose_card(critter: CritterBattleState, ui: BattleUI, trainers: Array[TrainerBattleState]) -> void:
	ui.make_cards_selectable(self, critter, trainers)


## Have an AI choose a card during their turn.
func _ai_choose_card(critter: CritterBattleState, ui: BattleUI, trainers: Array[TrainerBattleState]) -> void:
	var card: Card = _card_hand.pop_at(randi_range(0, _card_hand.size() - 1))
	assert(card != null)
	card_chosen.emit(card, critter, trainers, ui)


## Handle what happens after a card is chosen.
func _after_card_chosen(card: Card, critter: CritterBattleState, trainers: Array[TrainerBattleState], ui: BattleUI) -> void:
	if !card.has_target:
		_on_turn_end(null, critter, card, ui)
		return

	var valid_targets: Array[CritterBattleState] = []
	if card.targets_hostile_critter:
		valid_targets.append_array(_get_hostile_targets(trainers))

	if trainer.is_human:
		_choose_target(critter, card, valid_targets, ui)
	else:
		_ai_choose_target(critter, card, valid_targets, ui)


## Get all critters that are hostile to this team.
func _get_hostile_targets(trainers: Array[TrainerBattleState]) -> Array[CritterBattleState]:
	var targets: Array[CritterBattleState] = []
	for t: TrainerBattleState in trainers:
		if t._team != _team:
			targets.append_array(t.alive_critters)

	return targets


## Have the human choose a target.
func _choose_target(critter: CritterBattleState, card: Card, targets: Array[CritterBattleState], ui: BattleUI) -> void:
	ui.make_critter_targets_selectable(self, critter, card, targets, ui)


## Have AI choose a target for the given critter and card.
func _ai_choose_target(critter: CritterBattleState, card: Card, targets: Array[CritterBattleState], ui: BattleUI) -> void:
	var target: CritterBattleState = targets.pick_random()
	target_chosen.emit(target, critter, card, ui)


## Handle what at a turn's end.
func _on_turn_end(target: CritterBattleState, critter: CritterBattleState, card: Card, ui: BattleUI) -> void:
	card.apply_effect(critter, target)
	ui.make_cards_unselectable()
	ui.make_critter_targets_unselectable()
	end_turn.emit()


## Do stuff for the next round.
func next_round() -> void:
	for critter: CritterBattleState in _critters:
		critter.turn_cooldown -= 1

	var cards_drawn: int = 0
	while _card_hand.size() < MAX_HAND_SIZE and cards_drawn < NEW_CARDS_PER_TURN:
		_draw_card()
		cards_drawn += 1


func _draw_card() -> void:
	_card_hand.append(_draw_pile.pop_at(randi_range(0, _draw_pile.size() - 1)))


## Fully heal the entire team.
func heal_team() -> void:
	for critter: CritterBattleState in _critters:
		critter.critter.hp = Constants.INT64_MAX
