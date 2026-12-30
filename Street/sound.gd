extends Node
## Single-instance audio director. Seven stage positions keep short cues spatial
## without making them depend on the film camera or any character lifetime.
## Each additional mask opens another instrumental part of the same loop.

const FX_DB := {
    "move1": -16, "move2": -16, "move3": -18, "click": -13,
    "door": -4, "close": -7, "switch": -11, "throw": -9,
    "take": -5, "drop": -8, "bump": -8, "crash": -8,
    "cart": 0, "bell": -7, "till": -6, "alert": -11,
    "caught": -9, "win": -5, "rewind": -7, "print": -10,
    "cat": -6, "power": -8, "car": -8, "smash": -5, "camera": -4,
    "sprint": -9, "save": -7, "timeout": -8
}
const COOLDOWN_MS := {"move": 74, "camera": 220, "alert": 300, "till": 800, "cart": 230, "click": 35, "print": 250, "smash": 120, "save": 120, "rewind": 190}
const PITCH_VARIANCE := {"move1": 0.088, "move2": 0.09, "move3": 0.08, "crash": 0.11, "bump": 0.12, "smash": 0.1, "cart": 0.055, "take": 0.047, "drop": 0.09, "cat": 0.065}
const POOL_SIZE := 18

var _fx_bank := {}
var _tracks := {}
var _deck: AudioStreamPlayer
var _rain: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer] = []
var _rng := RandomNumberGenerator.new()
var _last_ms := {}
var _cursor := 0
var _state := ""
var _arrangement := ""
var _cue := ""
var _walk_index := 0
var _music_setting := .75
var _effects_setting := .85
var _duck := 0.0
var _duck_factor := 0.0
var _zh_voice := ""
var _reading := false
var _buses: Array[String] = []
var readout_enabled := true

func _ready() -> void:
    _rng.randomize()
    _init_buses()
    for i in range(POOL_SIZE):
        _pool.append(_player("GangPan3"))
    _deck = _player("GangMusic")
    _rain = _player("GangFoley")
    _rain.volume_db = -16.0
    for clip in FX_DB:
        _fx_bank[clip] = load("res://audio/%s.wav" % clip)
    for track in ["rain", "alarm", "crew1", "crew2", "crew3", "crew4", "crew5", "crew6"]:
        var stream := load("res://audio/%s.ogg" % track) as AudioStreamOggVorbis
        if stream != null:
            stream.loop = true
            _tracks[track] = stream
    _rain.stream = _tracks.get("rain")
    _find_voice()
    mix(_music_setting, _effects_setting)

func _new_bus(bus_name: String, route: String) -> int:
    var index := AudioServer.get_bus_index(bus_name)
    if index >= 0:
        return index
    index = AudioServer.bus_count
    AudioServer.add_bus()
    AudioServer.set_bus_name(index, bus_name)
    AudioServer.set_bus_send(index, route)
    _buses.append(bus_name)
    return index

func _init_buses() -> void:
    var master := _new_bus("GangOut", "Master")
    if AudioServer.get_bus_effect_count(master) == 0:
        var limiter := AudioEffectHardLimiter.new()
        limiter.ceiling_db = -1.2
        AudioServer.add_bus_effect(master, limiter)
    _new_bus("GangMusic", "GangOut")
    _new_bus("GangFoley", "GangOut")
    for i in range(7):
        var route := _new_bus("GangPan%d" % i, "GangFoley")
        if i == 3 or AudioServer.get_bus_effect_count(route) > 0:
            continue
        var pan := AudioEffectPanner.new()
        pan.pan = float(i - 3) * .20
        AudioServer.add_bus_effect(route, pan)

func _player(route: String) -> AudioStreamPlayer:
    var p := AudioStreamPlayer.new()
    p.bus = route
    add_child(p)
    return p

func _find_voice() -> void:
    if DisplayServer.get_name() == "headless" or not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
        return
    var voices := DisplayServer.tts_get_voices_for_language("zh")
    if not voices.is_empty():
        _zh_voice = voices[0]

func _stop_reading() -> void:
    if _reading:
        DisplayServer.tts_stop()
        _reading = false

func _exit_tree() -> void:
    _stop_reading()
    _buses.reverse()
    for route in _buses:
        var index := AudioServer.get_bus_index(route)
        if index > 0:
            AudioServer.remove_bus(index)

func mix(music: float, effects: float) -> void:
    _music_setting = clampf(music, 0.0, 1.0)
    _effects_setting = clampf(effects, 0.0, 1.0)
    if _effects_setting <= 0.0:
        _stop_reading()
    if _deck == null:
        return
    _volume("GangMusic", _music_setting)
    _volume("GangFoley", _effects_setting)

func _volume(route: String, setting: float) -> void:
    var index := AudioServer.get_bus_index(route)
    AudioServer.set_bus_mute(index, setting <= .0001)
    AudioServer.set_bus_volume_db(index, linear_to_db(maxf(setting, .0001)))

func score(mode: String, count: int) -> void:
    var cue := "crew%d" % clampi(count, 1, 6)
    if mode == "menu":
        cue = "crew4"
    elif mode == "movie":
        cue = "crew%d" % clampi(count, 4, 6)
    elif mode == "alarm":
        cue = "alarm"
    elif mode != "play":
        cue = ""
    if _state == mode and _arrangement == cue:
        return
    var previous := _state
    _state = mode
    _arrangement = cue
    if mode in ["off", "rewind", "menu", "report", "movie"] or (previous == "alarm" and mode == "play"):
        _stop_reading()
        _last_ms.clear()
        for p in _pool:
            if p.playing and p.get_meta("key", "") != "click":
                p.stop()
        _duck = 0.0
        _duck_factor = 0.0
    if cue == "":
        _deck.stop()
        _rain.stop()
        _cue = ""
        return
    if not _rain.playing and _rain.stream:
        _rain.play()
    _rain.volume_db = -13.0 if mode == "menu" else -17.0
    if cue != _cue or not _deck.playing or previous in ["menu", "movie"] or mode == "movie":
        var position := 0.0
        if previous == "play" and mode == "play" and _deck.playing:
            position = _deck.get_playback_position()
        _cue = cue
        _deck.stream = _tracks.get(cue)
        _level()
        if _deck.stream:
            _deck.play(position)

func _level() -> void:
    _deck.volume_db = (-6.0 if _state == "menu" else -7.5) - _duck_factor * 4.5

func _process(delta: float) -> void:
    if _duck > 0.0 or _duck_factor > 0.0:
        _duck = maxf(0.0, _duck - delta)
        _duck_factor = move_toward(_duck_factor, 1.0 if _duck > 0.0 else 0.0, delta * (26.0 if _duck > 0.0 else 3.0))
        _level()

func fx(key: String, pan: float = 0.0) -> void:
    if _effects_setting <= 0.0 and key != "win":
        return
    var now := Time.get_ticks_msec()
    if now - int(_last_ms.get(key, -10000)) < int(COOLDOWN_MS.get(key, 60)):
        return
    _last_ms[key] = now
    if key == "move":
        _walk_index = (_walk_index + 1 + _rng.randi_range(0, 1)) % 3
        key = "move%d" % (_walk_index + 1)
    elif key == "pass":
        key = "save"
    elif key == "exit":
        key = "camera"
    if not _fx_bank.get(key):
        return
    if key in ["alert", "caught", "smash", "cart", "power", "cat", "door"]:
        _duck = maxf(_duck, .4)
    if key == "till":
        _duck = maxf(_duck, 1.35)
        # Read the register's onscreen text once through local accessibility.
        # The mechanical bell and paper drawer are present on every machine.
        if readout_enabled and _zh_voice.is_empty():
            _find_voice()
        if readout_enabled and not _zh_voice.is_empty():
            DisplayServer.tts_speak("欢迎下次光临！", _zh_voice, maxi(1, roundi(_effects_setting * 74)), 1.18, 1.3, 420, true)
            _reading = true
    if key == "win":
        _deck.stop()
        _rain.stop()
        _stop_reading()
    var p := _pool[_cursor]
    _cursor = (_cursor + 1) % POOL_SIZE
    p.stop()
    p.stream = _fx_bank[key]
    p.set_meta("key", key)
    p.bus = "GangMusic" if key == "win" else "GangPan%d" % clampi(3 + roundi(pan * 3), 0, 6)
    p.volume_db = FX_DB[key]
    var jitter := float(PITCH_VARIANCE.get(key, 0.0))
    p.pitch_scale = 1.0 + _rng.randf_range(-jitter, jitter)
    p.play()
