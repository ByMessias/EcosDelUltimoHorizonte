extends Node
## Observa estados del juego; no cambia combate, progreso ni temporizadores.
var campaign
var config: Dictionary
var music: Array[AudioStreamPlayer]=[]
var effects: Array[AudioStreamPlayer]=[]
var current_track: String=""
var active: int=0
var fade: Tween
var step_clock: float=0
var last_dodge: bool=false
var last_ground: bool=false
var last_velocity: float=0
var last_boss_state: int=-1
var last_boss_id: int=0
var last_boss_phase: int=0
var last_boss_defeated: bool=false
var room_id: String=""
var recent: Dictionary={}
var effect_counts: Dictionary={}

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	config=JSON.parse_string(FileAccess.get_file_as_string("res://resources/campaign_audio.json"))
	for i in range(2):
		var player:=AudioStreamPlayer.new(); player.bus="Music"; player.volume_db=-60; player.process_mode=Node.PROCESS_MODE_PAUSABLE
		add_child(player); music.append(player)
	for i in range(6):
		var player:=AudioStreamPlayer.new(); player.bus="SFX"; player.volume_db=config.effects_db; player.process_mode=Node.PROCESS_MODE_PAUSABLE
		add_child(player); effects.append(player)
	campaign.combat.presentation_event.connect(on_combat_event)
	campaign.combat.hurt.connect(play_effect.bind("herida"))
	campaign.combat.died.connect(play_effect.bind("herida"))
	sync_track()

func desired_track() -> String:
	if campaign.progress.data.closure.status=="epilogue": return "epilogo"
	if campaign.current_room in ["S04","S14","S17"] and not campaign.room.enemies.is_empty(): return "combate"
	var number:=int(campaign.current_room.trim_prefix("S"))
	return "refugio" if number<=6 else ("barrio" if number<=12 else "asteria")

func sync_track() -> void:
	var next:=desired_track()
	if next==current_track: return
	current_track=next
	for player in music: player.process_mode=Node.PROCESS_MODE_ALWAYS if next=="epilogo" else Node.PROCESS_MODE_PAUSABLE
	if fade!=null: fade.kill()
	var old:=active
	active=1-active
	music[active].stop()
	var track: AudioStreamWAV=load("res://assets/audio/"+str(config.tracks[next])).duplicate()
	track.loop_mode=AudioStreamWAV.LOOP_FORWARD
	track.loop_end=int(track.get_length()*track.mix_rate)
	music[active].stream=track
	music[active].volume_db=-60
	if DisplayServer.get_name()!="headless": music[active].play()
	fade=create_tween().set_parallel(true)
	fade.tween_property(music[active],"volume_db",float(config.music_db),float(config.crossfade_seconds))
	fade.tween_property(music[old],"volume_db",-60.0,float(config.crossfade_seconds))
	fade.chain().tween_callback(music[old].stop)

func play_effect(id: String) -> void:
	var now:=Time.get_ticks_msec()
	if now-int(recent.get(id,-1000))<65: return
	recent[id]=now
	effect_counts[id]=int(effect_counts.get(id,0))+1
	if DisplayServer.get_name()=="headless": return
	for player in effects:
		if not player.playing:
			player.stream=load("res://assets/audio/"+id+".wav")
			player.play()
			return

func on_combat_event(event: String) -> void:
	var sounds: Dictionary={"release":"ataque","heavy_release":"ataque","hit":"impacto","heavy_hit":"impacto","block":"impacto","break":"impacto","healed":"curacion"}
	if sounds.has(event): play_effect(sounds[event])

func _process(delta: float) -> void:
	sync_track()
	if get_tree().paused: return
	if room_id!=campaign.current_room:
		room_id=campaign.current_room
		campaign.room.echoes.activated.connect(play_effect.bind("eco"))
		last_ground=false; last_velocity=0; step_clock=0
	var actor=campaign.player
	var grounded: bool=actor.is_on_floor()
	var dodging: bool=actor.dodge_left>0
	if dodging and not last_dodge: play_effect("esquiva")
	if not grounded and actor.velocity.y< -100 and last_velocity>=0: play_effect("salto")
	if grounded and not last_ground and last_velocity>80: play_effect("paso")
	if grounded and absf(actor.velocity.x)>30 and not dodging:
		step_clock+=delta
		if step_clock>=float(config.footstep_interval): step_clock=0; play_effect("paso")
	else: step_clock=0
	last_dodge=dodging; last_ground=grounded; last_velocity=actor.velocity.y
	var boss=campaign.boss
	if is_instance_valid(boss):
		var identity: int=boss.get_instance_id()
		if identity!=last_boss_id: last_boss_state=-1; last_boss_defeated=boss.defeated; last_boss_phase=boss.phase
		if boss.state==boss.State.WARNING and (identity!=last_boss_id or last_boss_state!=boss.state): play_effect("aviso")
		if boss.phase!=last_boss_phase: play_effect("aviso")
		if boss.defeated and not last_boss_defeated: play_effect("victoria")
		last_boss_state=boss.state; last_boss_id=identity; last_boss_phase=boss.phase; last_boss_defeated=boss.defeated

func _exit_tree() -> void:
	for player in music+effects:
		player.stop(); player.stream=null
