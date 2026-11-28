class_name StoryCatalog
extends RefCounted
## Floor entries for the reader and a future journal.
## Ids are stable save keys. Text here is not a puzzle solution.

const ENTRIES: Dictionary = {
	"f04_ellis_terminal": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Workstation",
		"body": "USER: A. ELLIS\nDEPARTMENT: SOFTWARE ENGINEERING\nLOCATION: FLOOR 04\n\n$ git status\nOn branch main\nnothing to commit, working tree clean\n\n$ build --status\nBUILD IN PROGRESS...\n\nLOCAL TIME: 18:07\nEND OF SHIFT\n\nAll changes saved.",
	},
	"f04_build_fail": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Build",
		"body": "BUILD 2003.04 — FAILED\n\nThe compile stopped.\nNothing after this line was written.",
	},
	"f04_ellis_note": {
		"floor": "F04",
		"medium": "paper",
		"title": "Desk note",
		"body": "Back by 18:10.\nDon't wait on the review.\n\n— A. Ellis",
	},
	"f04_break_coffee": {
		"floor": "F04",
		"medium": "paper",
		"title": "Coffee list",
		"body": "Thursday\nEllis — in\nOkonkwo —\nPatel —",
	},
	"f04_security_badges": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Badge log",
		"body": "BADGE LOG — FLOOR 4\n\n18:02  ELLIS, A.      OUT\n18:02  OKONKWO, R.    OUT\n18:02  PATEL, S.      OUT\n18:02  (remaining)    OUT\n\nNo further reads.",
	},
	"f04_down_panel_tag": {
		"floor": "F04",
		"medium": "paper",
		"title": "Service tag",
		"body": "Cabinet tagged for service.\nLeave the conductors as found.\n\n— Facilities",
	},
	"f04_stair_wall": {
		"floor": "F04",
		"medium": "wall",
		"title": "Stairwell",
		"body": "The stairs only go back.",
	},
	"f04_up_panel_sticky": {
		"floor": "F04",
		"medium": "paper",
		"title": "Cabinet note",
		"body": "Do not block the cabinet.",
	},
	"f04_server_log": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Service log",
		"body": "SERVICE LOG\n\nFloor 4 sessions closed.\n18:02:01\nOpen consoles: 0",
	},
	"f04_meeting_agenda": {
		"floor": "F04",
		"medium": "wall",
		"title": "Agenda",
		"body": "status\nstaffing\n—",
	},
	"f04_north_watchers": {
		"floor": "F04",
		"medium": "wall",
		"title": "Corridor",
		"body": "They are watching us.",
	},
	"f04_back_soon": {
		"floor": "F04",
		"medium": "paper",
		"title": "Sticky note",
		"body": "Back in five minutes.",
	},
	"f04_unsent_email": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Draft",
		"body": "TO: A. Ellis\nSUBJECT: Quick question\n\nEllis, are you still on the fourth floor?\n\nSTATUS: DRAFT — NOT SENT",
	},
	"f04_meeting": {
		"floor": "F04",
		"medium": "paper",
		"title": "Meeting",
		"body": "Tomorrow, 09:00\nEngineering Review\nBring updated project estimates.",
	},
	"f04_phone_note": {
		"floor": "F04",
		"medium": "paper",
		"title": "Phone note",
		"body": "Call me before you leave.",
	},
	"f04_active_session": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Session",
		"body": "SESSION ACTIVE\nLast input: 18:07",
	},
	"f04_internal_chat": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Messages",
		"body": "CORPORATE MESSAGING\nConnection established.\nNo users available.",
	},
	"f04_security_exits": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Access report",
		"body": "DAILY ACCESS REPORT\nEmployee exits recorded: 0",
	},
	"f04_interrupted_log": {
		"floor": "F04",
		"medium": "terminal",
		"title": "Service status",
		"body": "SERVICE STATUS: OPERATIONAL\nQueue holding.\nAwaiting input...",
	},
}


static func has_entry(entry_id: String) -> bool:
	return ENTRIES.has(entry_id)


static func entry(entry_id: String) -> Dictionary:
	return ENTRIES.get(entry_id, {})


static func ids() -> Array[String]:
	var found: Array[String] = []
	for key in ENTRIES.keys():
		found.append(str(key))
	return found
