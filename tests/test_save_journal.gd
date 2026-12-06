extends SceneTree
## Run with an isolated user data directory; this test overwrites save.json.

var failures := 0
var added := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + message)


func _write_save(data: String) -> void:
	var file := FileAccess.open(GameState.SAVE_PATH, FileAccess.WRITE)
	file.store_string(data)
	file.close()


func _run() -> void:
	Journal.entry_added.connect(func(_id: String): added += 1)
	GameState.new_game()
	GameState.set_flag("trusted_edith", true)
	GameState.set_flag("counter", 3)
	GameState.current_scene = "res://scenes/lamp_room.tscn"
	Journal.discover("log_a")
	Journal.discover("log_b")
	Journal.discover("log_a")
	Journal.discover("")
	_check(Journal.entries() == ["log_a", "log_b"] and added == 2, "discovery is ordered and unique")
	var copy := Journal.entries()
	copy.clear()
	_check(Journal.has("log_a"), "entries returns a copy")
	_check(GameState.save_game(), "save succeeds")
	GameState.new_game()
	_check(Journal.entries().is_empty() and GameState.flags.is_empty(), "new game clears both states")
	_check(GameState.current_scene == "res://scenes/game.tscn", "new game resets scene")
	_check(GameState.load_game(), "load succeeds")
	_check(Journal.entries() == ["log_a", "log_b"], "journal round trip")
	_check(GameState.current_scene == "res://scenes/lamp_room.tscn", "scene round trip")
	_check(GameState.get_flag("trusted_edith") == true and GameState.get_flag("counter") == 3, "flags round trip")
	_check(added == 2, "restore does not replay discovery events")
	Journal.discover("stale")
	_check(GameState.load_game() and Journal.entries() == ["log_a", "log_b"], "load replaces in-memory journal")
	_write_save('{"version":1,"scene":"res://scenes/game.tscn","flags":{"old_flag":true}}')
	_check(GameState.load_game(), "legacy save loads")
	_check(GameState.current_scene == "res://scenes/game.tscn", "legacy scene loads")
	_check(Journal.entries().is_empty() and GameState.get_flag("old_flag"), "legacy save clears journal and preserves flags")
	Journal.discover("new_log")
	_check(GameState.save_game(), "legacy save can be saved again")
	GameState.new_game()
	_check(GameState.load_game(), "updated legacy save loads")
	_check(Journal.entries() == ["new_log"] and GameState.get_flag("old_flag"), "updated legacy save preserves flags and new journal")
	_write_save('{"flags":{"old_flag":true},"journal":["a",42,"",null,"a","b"]}')
	_check(GameState.load_game(), "partially invalid journal loads")
	_check(Journal.entries() == ["a", "b"] and GameState.get_flag("old_flag"), "invalid IDs are filtered without losing flags")
	_write_save('{"flags":{"old_flag":true},"journal":{}}')
	_check(GameState.load_game() and Journal.entries().is_empty(), "invalid journal container clears previous state")
	Journal.discover("stale")
	_write_save('{"flags":{"old_flag":true},"journal":[null,42,""]}')
	_check(GameState.load_game() and Journal.entries().is_empty(), "only invalid IDs produce an empty journal")
	Journal.discover("kept")
	_write_save('{broken')
	_check(not GameState.load_game(), "corrupt save is rejected")
	_check(Journal.has("kept") and GameState.get_flag("old_flag"), "failed load leaves state untouched")
	_check(GameState.current_scene == "res://scenes/game.tscn", "failed load leaves scene untouched")
	GameState.delete_save()
	if failures == 0:
		print("Save and journal tests passed")
	quit(1 if failures else 0)
