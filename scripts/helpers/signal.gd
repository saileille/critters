class_name SignalExt
## Helper functions for signals.

## Disconnect a signal from a function if connection exists.
static func disconnect_if_exists(s: Signal, f: Callable) -> void:
	if s.is_connected(f):
		s.disconnect(f)
