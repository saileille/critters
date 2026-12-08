class_name MainScene
extends Node2D

## The UI of the main scene.
@onready var ui: CanvasLayer = %UI


## Start a battle. For testing/demonstration purposes only, this function ought
## to be moved elsewhere in the future.
func _start_battle() -> void:
	var scene: PackedScene = load("uid://crp3ncflvhpeb")
	var battle: BattleScene = scene.instantiate()
	battle.trainers = _create_battlestates()
	
	get_tree().root.add_child(battle)	# Add the new scene.
	battle.initialise()
	get_tree().root.remove_child(self)	# Deletes this scene?


## Create trainer battle states. This function is only for testing purposes.
func _create_battlestates() -> Array[TrainerBattleState]:
	var trainer_data: Array[TrainerData] = TrainerData.get_all()
	var battle_states: Array[TrainerBattleState] = []
	var _i: int = trainer_data.resize(2)

	for i: int in range(0, trainer_data.size()):
		var trainer: Trainer = trainer_data[i].create_instance()
		trainer.is_human = i == 0
		
		var cards: Array[Card] = Card.get_all()
		for n: int in range(0, 40):
			trainer.cards.append(cards.pick_random())
		
		var battle_state: TrainerBattleState = TrainerBattleState.create(trainer, i, i)
		battle_states.append(battle_state)
	
	return battle_states
