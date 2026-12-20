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
	"f03_toner": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Supplies",
		"body": "Toner low again.\nThird request this month.",
	},
	"f03_calls": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Desk note",
		"body": "Don't forward my calls.\nBack after lunch.",
	},
	"f03_review": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Review",
		"body": "Thursday review.\nBring the Q3 notes.",
	},
	"f03_folders": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Filing",
		"body": "Left cabinet is empty.\nOrder more folders.",
	},
	"f03_badge_hours": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Reception",
		"body": "Badge office closes at 17:00.\nTemporary cards at reception.",
	},
	"f03_standup": {
		"floor": "F03",
		"medium": "sheet",
		"title": "Standup",
		"body": "Standup moved to 10:15.\nSame room.",
	},
	"f03_copier": {
		"floor": "F03",
		"medium": "sheet",
		"title": "Copier",
		"body": "East copier jams.\nUse the other one.",
	},
	"f03_lunch": {
		"floor": "F03",
		"medium": "sheet",
		"title": "Fridge",
		"body": "Leftovers in the fridge are labeled.\nThey are not yours.",
	},
	"f03_memory": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Margin",
		"body": "I remember a meeting\nthat never happened.",
	},
	"f03_repeat": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Margin",
		"body": "I have already\nbeen in this room.",
	},
	"f03_workday": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Margin",
		"body": "Monday. Again.",
	},
	"f03_floor_numbers": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Margin",
		"body": "Don't trust\nthe floor numbers.",
	},
	"f03_directory": {
		"floor": "F03",
		"medium": "terminal",
		"title": "Directory",
		"body": "EMPLOYEE DIRECTORY\nService unavailable.",
	},
	"f03_missing_room": {
		"floor": "F03",
		"medium": "terminal",
		"title": "Directory",
		"body": "Room listed in directory.\nPhysical location unverified.",
	},
	"f03_warm_chairs": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Margin",
		"body": "The chairs were warm.\nNobody was here.",
	},
	"f03_lamps": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Margin",
		"body": "Every lamp is on.\nEvery desk is empty.",
	},
	"f03_identity": {
		"floor": "F03",
		"medium": "sticky",
		"title": "Margin",
		"body": "If you find this,\nhow do you know I wrote it?",
	},
	"f03_watchers": {
		"floor": "F03",
		"medium": "terminal",
		"title": "Note",
		"body": "There is nobody watching.\nThat's the problem.",
	},
	"f03_active_users": {
		"floor": "F03",
		"medium": "terminal",
		"title": "Session",
		"body": "ACTIVE USERS: 1",
	},
	"f03_memory_error": {
		"floor": "F03",
		"medium": "terminal",
		"title": "Record",
		"body": "RECORD INCONSISTENCY\nDETECTED",
	},
	"f03_observer": {
		"floor": "F03",
		"medium": "terminal",
		"title": "Status",
		"body": "OBSERVER 404\nSTATUS UNKNOWN",
	},
	"f03_research": {
		"floor": "F03",
		"medium": "terminal",
		"title": "Reference",
		"body": "Bostrom, N. (2003)\nAre You Living in a\nComputer Simulation?",
	},
	"f05_carbon": {
		"floor": "F05",
		"medium": "paper",
		"title": "Press hard",
		"body": "Please press hard.\nThe yellow copy goes to the night desk.\n\nLast week all they got was my signature.",
	},
	"f05_reprint": {
		"floor": "F05",
		"medium": "terminal",
		"title": "Print queue",
		"body": "PRINT QUEUE   5 EAST\nJOB 317   LIFT INSPECTION\n\n18:01  ORIGINAL     OK\n18:07  REPRINT      OK\n       REQUESTED BY A. ELLIS",
	},
	"f05_callback": {
		"floor": "F05",
		"medium": "terminal",
		"title": "Re 5-UP",
		"body": "DRAFT   Re 5-UP\n\nI had the doors wedged open\non Five. The desk rang to\nsay the car had reached Six.\n\nLeave the tag on. I'll check\nthe relay in the morning.",
	},
	"f05_yellow_copy": {
		"floor": "F05",
		"medium": "paper",
		"title": "Night desk copy",
		"body": "INSPECTION 317    CAR 5-UP\nNIGHT DESK COPY\n\n12 MAR   HELD\n14 MAR   RELEASED BY __________\n\nIn pencil\nI can feel the name through\nthe paper. Hold it sideways.",
	},
	"f05_collection": {
		"floor": "F05",
		"medium": "paper",
		"title": "The receipt",
		"body": "Ellis came up for the yellow copy.\nI asked which office to put on the receipt.\nHe said 404.\n\nHe sat down opposite me while I wrote it.\nI wish I'd looked up.",
	},
	"f05_car_tag": {
		"floor": "F05",
		"medium": "sheet",
		"title": "Car tag",
		"body": "CAR 5-UP OUT OF SERVICE.\nDo not reseat the board.\nStair S5.\nKey on the facilities hook, night desk.",
	},
	"f05_facilities_log": {
		"floor": "F05",
		"medium": "sheet",
		"title": "Facilities log",
		"body": "INSPECTION 5-UP\n12 MAR — car held\n14 MAR — car released\n\nThe dates do not agree.\nS5 card is on the hook by the door.",
	},
	"f05_stair_plate": {
		"floor": "F05",
		"medium": "sheet",
		"title": "Stair plate",
		"body": "S5.\nFacilities holds the card.",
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
