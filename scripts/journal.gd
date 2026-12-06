extends Node
## Journal — ordered, unique discovered-log IDs. Discovery content and a
## reader UI are still to be wired up.

signal entry_added(id: String)
signal journal_changed

var _entries: Array[String] = []


func discover(id: String) -> void:
	if id.is_empty() or id in _entries:
		return
	_entries.append(id)
	entry_added.emit(id)
	journal_changed.emit()


func entries() -> Array[String]:
	return _entries.duplicate()


func has(id: String) -> bool:
	return id in _entries


## Replace state when loading or starting a game; do not replay discoveries.
## Invalid IDs and duplicates in a save are ignored, preserving first-seen order.
func restore(saved: Variant) -> void:
	var restored: Array[String] = []
	if typeof(saved) == TYPE_ARRAY:
		for id in saved:
			if typeof(id) == TYPE_STRING and not id.is_empty() and id not in restored:
				restored.append(id)
	_entries = restored
	journal_changed.emit()
