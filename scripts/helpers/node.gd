class_name NodeOperations
## Some useful operations with nodes.

## Delete all children in the node.
static func delete_children(node: Node) -> void:
	var children: Array[Node] = node.get_children()
	while not children.is_empty():
		var child: Node = children.pop_back()
		child.queue_free()
