extends Node
## The ID manager.

## The next ID to be used.
var next_id: int = Constants.INT64_MIN

## Generate a new ID.
func generate_id() -> int:
	var new_id: int = next_id
	next_id += 1
	return new_id
