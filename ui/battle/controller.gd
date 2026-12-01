class_name BattleUI
extends CanvasLayer
## The UI of the battle.

## The UI element for the name of the player trainer.
@onready var _player_name: RichTextLabel = %PlayerName

## The UI element for the name of the opponent trainer.
@onready var _opponent_name: RichTextLabel = %OpponentName

## The UI element for player critters.
@onready var _player_critters: HBoxContainer = %PlayerCritters

## The UI element for opponent critters.
@onready var _opponent_critters: HBoxContainer = %OpponentCritters

## The UI element for cards in player's hand.
@onready var _cards: HBoxContainer = %Cards


## Populate the UI with critter cards.
static func _populate_critters(hbox: HBoxContainer, team: TrainerBattleState) -> void:
	for battle_state: CritterBattleState in team.critters:
		if not battle_state.critter.is_alive:
			continue
		
		var scene: PackedScene = load("uid://dj68h3ubpjebi")
		var critter_card: BattleCritterCard = scene.instantiate()
		critter_card.initialise(battle_state)
		hbox.add_child(critter_card)


## Initialise the object.
func initialise(trainers: Array[TrainerBattleState]) -> void:
	_player_name.text = trainers[0].trainer.data.name
	_opponent_name.text = trainers[1].trainer.data.name


## Update the UI.
func update(player: TrainerBattleState, opponent: TrainerBattleState) -> void:
	NodeOperations.delete_children(_player_critters)
	NodeOperations.delete_children(_opponent_critters)
	NodeOperations.delete_children(_cards)
	
	_populate_critters(_player_critters, player)
	_populate_critters(_opponent_critters, opponent)
	_populate_cards(player)


## Make all human player's cards selectable.
func make_cards_selectable(trainer: TrainerBattleState, critter: CritterBattleState, trainers: Array[TrainerBattleState]) -> void:
	for card_panel: BattleCard in _cards.get_children():
		var _i: int = card_panel.gui_input.connect(card_panel.choose.bind(trainer, critter, trainers, self))


## Make all given critter targets selectable by the player.
func make_critter_targets_selectable(trainer: TrainerBattleState, critter: CritterBattleState, card: Card, targets: Array[CritterBattleState], ui: BattleUI) -> void:
	for critter_card: BattleCritterCard in _player_critters.get_children():
		for target: CritterBattleState in targets:
			if target.critter.id == critter_card.battle_state.critter.id:
				var _i: int = critter_card.gui_input.connect(critter_card.choose.bind(trainer, critter, card, ui))
				continue
	
	for critter_card: BattleCritterCard in _opponent_critters.get_children():
		for target: CritterBattleState in targets:
			if target.critter.id == critter_card.battle_state.critter.id:
				var _i: int = critter_card.gui_input.connect(critter_card.choose.bind(trainer, critter, card, ui))
				continue


## Make the human player's cards not selectable.
func make_cards_unselectable() -> void:
	for card_panel: BattleCard in _cards.get_children():
		SignalExt.disconnect_if_exists(card_panel.gui_input, card_panel.choose)


## Make all critters non-selectable.
func make_critter_targets_unselectable() -> void:
	for critter_card: BattleCritterCard in _player_critters.get_children():
		SignalExt.disconnect_if_exists(critter_card.gui_input, critter_card.choose)

	for critter_card: BattleCritterCard in _opponent_critters.get_children():
		SignalExt.disconnect_if_exists(critter_card.gui_input, critter_card.choose)


## Put the cards in the player's hand in the UI.
func _populate_cards(team: TrainerBattleState) -> void:
	for card: Card in team.card_hand:
		var scene: PackedScene = load("uid://h71k0capt38r")
		var card_panel: BattleCard = scene.instantiate()
		card_panel.initialise(card)
		_cards.add_child(card_panel)
