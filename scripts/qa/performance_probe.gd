extends Node
## Solo se activa por --e14-perf. Escenas preparadas; no mide una partida humana.
var campaign
var report_path: String
var fx_clock: float=0
var running: bool=false

static func run(game) -> void:
	var probe=load("res://scripts/qa/performance_probe.gd").new()
	probe.campaign=game
	game.add_child(probe)
	probe.begin.call_deferred()

func write_json(path: String, value: Variant) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null: push_error("No se pudo escribir la medición: "+path); get_tree().quit(1); return
	file.store_string(JSON.stringify(value,"\t")); file.close()

func _physics_process(delta: float) -> void:
	if not running: return
	campaign.player.step(delta,0,false,false,false)
	fx_clock+=delta
	if fx_clock>=.35:
		fx_clock=0
		campaign.combat.visual_feedback("heavy_release")
		campaign.player.get_node("Presentation").fx.burst(campaign.player.global_position+Vector2(0,-12),Color("#8ae0ce"),true)

func percentile(values: Array[float], fraction: float) -> float:
	return values[mini(values.size()-1,int(ceil(values.size()*fraction))-1)]

func sample(seconds: float) -> Dictionary:
	var frames: Array[float]=[]
	var process_ms: float=0
	var physics_ms: float=0
	var draw_calls: float=0
	var began: int=Time.get_ticks_usec()
	var previous: int=began
	while float(Time.get_ticks_usec()-began)/1000000.0<seconds:
		await get_tree().process_frame
		var now: int=Time.get_ticks_usec()
		frames.append(float(now-previous)/1000.0)
		previous=now
		process_ms+=Performance.get_monitor(Performance.TIME_PROCESS)*1000
		physics_ms+=Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000
		draw_calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var elapsed: float=float(previous-began)/1000000.0
	frames.sort()
	var over_16: int=0
	var over_33: int=0
	for value in frames:
		if value>16.667: over_16+=1
		if value>33.333: over_33+=1
	return {"frames":frames.size(),"seconds":elapsed,"average_fps":float(frames.size())/elapsed,"frame_ms_p50":percentile(frames,.5),"frame_ms_p95":percentile(frames,.95),"frame_ms_p99":percentile(frames,.99),"frame_ms_max":frames[-1],"frames_above_16_667_ms":over_16,"frames_above_33_333_ms":over_33,"process_monitor_mean_ms":process_ms/frames.size(),"physics_monitor_mean_ms":physics_ms/frames.size(),"draw_calls_monitor_mean":draw_calls/frames.size(),"node_count":Performance.get_monitor(Performance.OBJECT_NODE_COUNT)}

func begin() -> void:
	if DisplayServer.get_name()=="headless": push_error("E14 requiere render real, no headless."); get_tree().quit(1); return
	report_path="user://tests/e14_perf_%s/performance.json" % Time.get_ticks_usec()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--e14-perf-output="): report_path=arg.trim_prefix("--e14-perf-output=")
	write_json(report_path.get_basename()+".running.json",{"pid":OS.get_process_id(),"output":report_path,"version":ProjectSettings.get_setting("application/config/version")})
	var profile: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/performance_profile.json"))
	var results: Array=[]
	var metadata: Dictionary={"godot":Engine.get_version_info().string,"version":ProjectSettings.get_setting("application/config/version"),"os":OS.get_name(),"os_version":OS.get_version(),"cpu":OS.get_processor_name(),"logical_processors":OS.get_processor_count(),"gpu":RenderingServer.get_video_adapter_name(),"gpu_api":RenderingServer.get_video_adapter_api_version(),"renderer":ProjectSettings.get_setting("rendering/renderer/rendering_method"),"display_server":DisplayServer.get_name(),"time_scale":Engine.time_scale,"physics_ticks_per_second":Engine.physics_ticks_per_second,"vsync":"disabled for measurement","prepared_scenes":true,"audio_active":true,"damage_suspended":true,"memory_monitor_release_note":"Static memory monitor is unavailable in release; use external process counters."}
	campaign.player.controlled=false; campaign.combat.controls_enabled=false
	campaign.progress.collect("H1_RUPTURE"); campaign.progress.collect("H3_ANCHOR")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for configuration in profile.configurations:
		Engine.max_fps=int(configuration.max_fps)
		DisplayServer.window_set_size(Vector2i(configuration.width,configuration.height))
		var motion=preload("res://resources/motion_settings.tres")
		motion.reduced_motion=configuration.reduced_motion
		for id in profile.scenarios:
			running=false
			campaign.change_room(id,Vector2(370,144))
			campaign.combat.restore(); campaign.combat.invulnerability=9999
			campaign.room.echoes.controls_enabled=false
			for platform in campaign.room.echoes.platforms: platform.activate(30)
			if is_instance_valid(campaign.boss):
				campaign.boss.phase=2
				campaign.boss.health=campaign.boss.settings.health/2
				campaign.boss.begin_pattern()
			running=true
			await get_tree().create_timer(float(profile.warmup_seconds),false).timeout
			var measurement: Dictionary=await sample(float(profile.sample_seconds))
			measurement["configuration"]=configuration.name
			measurement["requested_resolution"]=[configuration.width,configuration.height]
			var actual: Vector2i=DisplayServer.window_get_size()
			measurement["actual_resolution"]=[actual.x,actual.y]
			measurement["room"]=id
			measurement["reduced_motion"]=configuration.reduced_motion
			measurement["fps_limit"]=configuration.max_fps
			results.append(measurement)
			print("E14_PERF_CASE: ",configuration.name," ",id," · FPS ",snappedf(measurement.average_fps,.1)," · p95 ms ",snappedf(measurement.frame_ms_p95,.01))
			if id=="S17":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(report_path.get_basename()+"_"+str(configuration.name)+".png")
	running=false
	write_json(report_path,{"metadata":metadata,"cases":results,"complete":true})
	campaign.game_menu.stop_audio(); campaign.campaign_audio._exit_tree()
	await get_tree().create_timer(.2,true).timeout
	print("E14_PERFORMANCE: PASS · ",results.size()," casos gráficos medidos")
	get_tree().quit()
