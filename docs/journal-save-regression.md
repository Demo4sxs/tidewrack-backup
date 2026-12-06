# Journal save regression verification

## Status

The save and journal code was inspected and regression checks were added on
2026-12-06. **The Godot integration tests have not been run:** Godot is not
installed in the verification environment. The behaviors below are expected
from the code and covered by the test script, not yet confirmed in the engine.

| Scenario | Expected result |
| --- | --- |
| Save and load | Scene, story flags, and ordered journal IDs survive; loading replaces the current journal. |
| Version 1 save without a journal | The saved scene and flags load, and the journal becomes empty, even if it previously contained entries. |
| New Game | Journal and story flags are cleared and the starting scene is restored. |
| Duplicate discovery or saved IDs | Each nonempty ID appears once, in first-seen order; loading does not emit discovery events. |
| Invalid journal container or only invalid IDs | The journal becomes empty; valid scene and flags still load. |
| Mixed valid and invalid IDs | Invalid entries are discarded and valid IDs are retained in order. |
| Corrupt JSON | Load fails and leaves the in-memory scene, flags, and journal unchanged. |

## Checks performed

- `python3 tests/validate_dialogue.py` passed for both dialogue graphs.
- `git diff --check` passed.
- Attempting the Godot integration test returned `godot: command not found`.

## Run the integration checks

Godot 4.3 or newer is required. The test writes and deletes the single save
slot, so use an isolated user-data directory, for example on Linux:

```sh
test_data_dir=$(mktemp -d)
XDG_DATA_HOME="$test_data_dir" godot --headless --path . --script res://tests/test_save_journal.gd
test_status=$?
rm -rf "$test_data_dir"
exit "$test_status"
```

The script exits nonzero if an assertion fails. Also perform a manual Save →
Main Menu → Continue check in the engine. Journal discovery hooks and the reader
UI are not yet implemented, so a full player-facing journal flow cannot yet be
verified. Save writes are not atomic, and interrupted-write recovery is not
covered by these checks.
