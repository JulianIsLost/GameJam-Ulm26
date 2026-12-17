class_name BugData
extends Resource

enum SlotType { PASSIVE, ACTIVE }

@export_group("Identity")
@export var id: int
@export var bug_name: String
@export_multiline() var description: String
@export var slot_type: SlotType

@export_group("Visuals")
@export var bug_color: Color
@export var icon: SpriteFrames

@export_group("Gameplay")
@export var ability: BugAbility
