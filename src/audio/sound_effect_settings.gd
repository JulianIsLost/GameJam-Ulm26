class_name SoundEffectSettings
extends Resource

enum SOUND_EFFECT_TYPE {
	FLATTERN,
	QUIETSCHEN
}

@export_range(0, 10) var limit: int = 5
@export var type: SOUND_EFFECT_TYPE
@export var sound_effect: AudioStreamMP3
@export_range(-40, 20) var volume: int = 0

var audio_count = 0

func change_audio_count(amount: int):
	audio_count = max(0, audio_count + amount)
	
func has_open_limit() -> bool:
	return audio_count < limit
	
func on_audio_finished():
	change_audio_count(-1)
