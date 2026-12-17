extends Node

signal loadout_changed(passive_bug: BugData, active_bug: BugData)
signal inventory_updated

var collected_bugs: Array[BugData] = []
var passive_bug: BugData
var active_bug: BugData

func add_bug(bug: BugData) -> void:
	if not collected_bugs.has(bug):
		collected_bugs.append(bug)
		inventory_updated.emit()

func equip_bug(bug: BugData) -> void:
	if bug.slot_type == BugData.SlotType.PASSIVE:
		passive_bug = bug
	elif bug.slot.type == BugData.SlotType.ACTIVE:
		active_bug = bug

func catch_bug(bug: BugData) -> void:
	equip_bug(bug)
	loadout_changed.emit(passive_bug, active_bug)
