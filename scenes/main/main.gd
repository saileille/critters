class_name MainScene
extends Node2D

## The battle states of the trainers in the game.
var battle_states: Array[TrainerBattleState]

## The player's critters.
@onready var _player_critters: HBoxContainer = %PlayerCritters


func _ready() -> void:
	_create_battlestates()
	_populate_player_critters()


## Update the battle states before the main scene is reloaded.
func update(battle_trainers: Array[TrainerBattleState]) -> void:
	battle_states = battle_trainers
	_populate_player_critters()


## Start a battle. For testing/demonstration purposes only, this function ought
## to be moved elsewhere in the future.
func _start_battle() -> void:
	SceneManager.main = self	# Store the current state of the main scene.
	
	var scene: PackedScene = load("uid://crp3ncflvhpeb")
	var battle: BattleScene = scene.instantiate()
	battle.trainers = battle_states
	
	get_tree().root.add_child(battle)	# Add the new scene.
	get_tree().root.remove_child(self)	# Deletes this scene.
	battle.initialise()


## Create trainer battle states. This function is only for testing purposes.
func _create_battlestates() -> void:
	var trainer_data: Array[TrainerData] = TrainerData.get_all()
	battle_states = []
	var _i: int = trainer_data.resize(2)

	for i: int in range(0, trainer_data.size()):
		var trainer: Trainer = trainer_data[i].create_instance()
		trainer.is_human = i == 0
		
		var cards: Array[Card] = Card.get_all()
		for n: int in range(0, 40):
			trainer.cards.append(cards.pick_random())
		
		var battle_state: TrainerBattleState = TrainerBattleState.create(trainer, i, i)
		battle_states.append(battle_state)

	# Make the human trainer to always be first in the array.
	battle_states.sort_custom(func(a: TrainerBattleState, b: TrainerBattleState) -> bool:
		return a.trainer.is_human and not b.trainer.is_human
	)


## Display the player critters.
func _populate_player_critters() -> void:
	NodeOperations.delete_children(_player_critters)
	var player: TrainerBattleState = battle_states[0]
	for battle_state: CritterBattleState in player.critters:
		var scene: PackedScene = load("uid://dj68h3ubpjebi")
		var critter_card: BattleCritterCard = scene.instantiate()
		critter_card.initialise(battle_state)
		_player_critters.add_child(critter_card)
