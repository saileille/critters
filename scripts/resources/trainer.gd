class_name TrainerData
extends Resource
## Data about this specific trainer.

## The name of the trainer.
@export var name: String

## The critters in this trainer's team.
@export var critters: Array[CritterData]


## Get all trainers in the game.
static func get_all() -> Array[TrainerData]:
	var trainers: Array[TrainerData] = []
	for t: TrainerData in ResourceCrawler.get_all("TrainerData"):
		trainers.append(t)
	return trainers


## Create an instance of [Trainer] from this data.
func create_instance() -> Trainer:
	var trainer: Trainer = Trainer.new()
	trainer.initialise(self)
	return trainer
