extends Node2D
## Adaptador de presentación: consulta estados; nunca escribe movimiento o combate.
const MANIFEST: String = "res://resources/team_art_manifest.json"
var role: String = "nero"
var actor
var texture: Texture2D
var definition: Dictionary
var animation: String = "idle"
var elapsed: float = 0.0
var hurt_left: float = 0.0
var pulse_left: float = 0.0
var last_health: float = INF
var visual_height: float = 24.0
var motion = preload("res://resources/motion_settings.tres")
var fx = preload("res://scripts/presentation/motion_fx.gd").new()
var clock: float = 0.0
var landing_left: float = 0.0
var impact_left: float = 0.0
var impact_heavy: bool = false
var grounded_before: bool = false
var observed: bool = false
var last_position: Vector2
var foot_clock: float = 0.0
var trail_clock: float = 0.0
var trails: Array[Dictionary] = []
var shield_was_intact: bool = true

func _ready() -> void:
	name = "Presentation"
	actor = get_parent()
	var id := "nero" if role == "nero" else ("ladron" if role in ["acechador","devorador"] else "vigia")
	texture = load("res://assets/game/%s.png" % id)
	definition = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST)).actors[id]
	var catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/presentation_catalog.json"))
	visual_height = float(catalog.nero.height) if role == "nero" else float(catalog.enemies["centinela" if role == "centinel" else role].height)
	z_index = 1
	last_position = actor.global_position

func _unhandled_key_input(event: InputEvent) -> void:
	if role == "nero" and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F8:
		if actor.get_parent().has_method("toggle_reduced_motion"): actor.get_parent().toggle_reduced_motion()
		else: motion.reduced_motion = not motion.reduced_motion
		get_viewport().set_input_as_handled()

func feedback(event: String, at: Vector2 = Vector2.INF) -> void:
	var point: Vector2 = actor.global_position + Vector2(actor.facing * 12, -12) if at == Vector2.INF else at
	match event:
		"hit", "heavy_hit":
			var heavy := event == "heavy_hit"
			fx.burst(point, motion.heavy_color if heavy else motion.hero_color, heavy)
			impact_left = 0.14
			impact_heavy = heavy
		"release", "heavy_release":
			impact_left = 0.16
			impact_heavy = event == "heavy_release"
		"block":
			fx.burst(point, motion.heavy_color)
		"break":
			fx.burst(point, motion.heavy_color, true)
		"healed":
			fx.burst(actor.global_position + Vector2(0, -12), Color("#82e8a3"), true)
	queue_redraw()

func pulse() -> void:
	pulse_left = 0.3

func _process(delta: float) -> void:
	update_visual(delta)

func update_visual(delta: float) -> void:
	clock += delta
	fx.tick(delta)
	landing_left = maxf(0, landing_left - delta)
	impact_left = maxf(0, impact_left - delta)
	for i in range(trails.size() - 1, -1, -1):
		trails[i].age += delta
		if trails[i].age >= 0.16 or motion.reduced_motion:
			trails.remove_at(i)
	# Cambio de sala/reaparición: nunca deja estelas atravesando el escenario.
	if actor.global_position.distance_to(last_position) > 96:
		trails.clear()
		fx.clear()
		observed = false
	last_position = actor.global_position
	var combat = actor.get_node_or_null("Combat")
	var health: float = combat.health if combat != null else (actor.health if role != "nero" else 100.0)
	if last_health != INF and health < last_health:
		hurt_left = 0.13
		fx.burst(actor.global_position + Vector2(0, -visual_height * 0.6), motion.enemy_color)
	last_health = health
	hurt_left = maxf(0.0,hurt_left-delta)
	pulse_left = maxf(0.0,pulse_left-delta)
	var next: String = "idle"
	if role == "nero":
		if combat != null and combat.dead:
			next = "die"
		elif hurt_left > 0:
			next = "hurt"
		elif actor.dodge_left > 0:
			next = "dash"
		elif combat != null and combat.charging:
			next = "charge"
		elif combat != null and (combat.attack_left > 0 or combat.recovery > 0):
			next = "attack2" if combat.combo_step == 2 else "attack"
		elif combat != null and combat.heal_left > 0:
			next = "heal"
		elif pulse_left > 0:
			next = "pulse"
		elif not actor.is_on_floor():
			next = "jump" if actor.velocity.y < 0 else "fall"
		elif absf(actor.velocity.x) > 1:
			next = "run"
	else:
		if hurt_left > 0:
			next = "hurt"
		elif role == "acechador":
			match actor.state:
				1: next = "telegraph"
				2: next = "attack"
				3: next = "recover"
		else:
			match actor.state:
				1: next = "telegraph"
				2: next = "attack"
				3: next = "recover"
				_: next = "walk" if absf(actor.velocity.x)>1 else "idle"
	if actor.has_method("get_art_state") and hurt_left<=0:
		next = actor.get_art_state()
	if next != animation:
		if next == "dash":
			fx.burst(actor.global_position, motion.hero_color, false, true)
		animation = next
		elapsed = 0.0
	else:
		elapsed += delta
	observe_motion(delta)
	queue_redraw()

func observe_motion(delta: float) -> void:
	var grounded: bool = actor.is_on_floor()
	if observed and grounded and not grounded_before:
		landing_left = 0.16
		fx.burst(actor.global_position, Color("#b4aca0"), false, true)
	elif observed and not grounded and grounded_before and actor.velocity.y < -20:
		fx.burst(actor.global_position, Color("#b4aca0"), false, true)
	grounded_before = grounded
	observed = true
	foot_clock += delta
	if grounded and animation in ["run", "walk"] and foot_clock >= (0.16 if role == "nero" else 0.36):
		foot_clock = 0
		fx.burst(actor.global_position, Color("#a8a296"), false, true)
	trail_clock += delta
	var fast := animation == "dash" or (role == "acechador" and animation == "attack")
	if fast and not motion.reduced_motion and motion.intensity > 0 and trail_clock >= 0.045:
		trail_clock = 0
		if trails.size() < motion.afterimage_limit:
			trails.append({"at": actor.global_position, "frame": frame_info(), "flip": actor.facing, "age": 0.0})
	if role == "guardian":
		if shield_was_intact and not actor.armored:
			feedback("break")
		shield_was_intact = actor.armored

func pose() -> Dictionary:
	var offset := Vector2.ZERO
	var stretch := Vector2.ONE
	var tilt := 0.0
	var strength: float = 0.0 if motion.reduced_motion else motion.intensity
	match animation:
		"idle", "heal", "pulse":
			stretch = Vector2(1, 1 + sin(clock * 2.8) * 0.012 * strength)
		"run", "walk":
			stretch = Vector2(1 + sin(elapsed * 24) * 0.015 * strength, 1 - sin(elapsed * 24) * 0.025 * strength)
			tilt = 0.035 * strength
		"jump":
			stretch = Vector2(1 - 0.035 * strength, 1 + 0.05 * strength)
		"fall":
			tilt = -0.025 * strength
		"dash":
			tilt = 0.09 * strength
			stretch = Vector2(1 + 0.06 * strength, 1 - 0.08 * strength)
		"charge", "telegraph":
			var anticipation := minf(elapsed * 3, 1)
			tilt = -0.07 * anticipation * strength
			stretch = Vector2(1 + 0.025 * anticipation * strength, 1 - 0.045 * anticipation * strength)
		"attack", "attack2":
			var impulse := maxf(0, 1 - elapsed / 0.18)
			tilt = 0.085 * impulse * strength
			offset.x = actor.facing * impulse * (2.0 if impact_heavy and impact_left > 0 else 1.5) * strength
		"hurt":
			tilt = -0.07 * maxf(0, 1 - elapsed / 0.13) * strength
		"recover":
			tilt = 0.035 * maxf(0, 1 - elapsed * 4) * strength
	if role in ["acechador","guardian","devorador"] and animation in ["telegraph","attack","recover"]:
		var phase: float=enemy_phase()
		if role=="acechador":
			stretch*=Vector2(1.08,0.87) if animation=="telegraph" else Vector2(1.10,0.94)
			stretch=Vector2.ONE.lerp(stretch,strength)
			tilt=(-.12*phase if animation=="telegraph" else .15*(1-phase))*strength
		elif role=="guardian":
			offset.x=actor.facing*(-2*phase if animation=="telegraph" else 3*sin(phase*PI))*strength
			tilt=(-.08 if animation=="telegraph" else .10*sin(phase*PI))*strength
		else:
			offset.y=-sin(phase*PI)*1.5*strength
			stretch=Vector2(1,1+sin(clock*10)*.025*strength) if animation=="attack" else stretch
	if landing_left > 0 and animation not in ["dash", "attack", "attack2", "hurt", "die"]:
		stretch *= Vector2(1 + landing_left * 0.32 * strength, 1 - landing_left * 0.42 * strength)
	return {"offset": offset, "stretch": stretch, "tilt": tilt}

func frame_info() -> Vector2i:
	var row_name := animation
	var frame := int(elapsed*8.0)%8
	match animation:
		"run", "walk": frame = int(elapsed*12.0)%8
		"charge":
			row_name = "attack"
			var combat = actor.get_node_or_null("Combat")
			frame = mini(2, int(combat.charge_elapsed / combat.settings.charge_time * 3)) if combat != null else 1
		"attack", "attack2":
			row_name = "attack"
			var combat = actor.get_node_or_null("Combat")
			frame = mini(5,(3 if animation == "attack" else 4)+int(elapsed*25)) if combat != null and combat.attack_left>0 else mini(7,5+int(elapsed*12))
			if role != "nero":
				frame = mini(5,2+int(elapsed*18))
		"telegraph":
			row_name = "attack"
			frame = mini(2, int(elapsed * 4))
		"recover":
			row_name = "attack"
			frame = mini(7,6+int(elapsed*4))
		"fall":
			row_name = "jump"
			frame = 5
		"jump": frame = mini(4,int(elapsed*12))
		"dash": frame = mini(7,int((1.0-actor.dodge_left/actor.settings.dodge_duration)*8)) if role=="nero" else 0
		"hurt": frame = mini(7,int(elapsed*61.5))
		"die": frame = mini(7,int(elapsed*16))
		"heal", "pulse":
			row_name = "idle"
			frame = 0
	if role in ["acechador","guardian","devorador"]:
		var phase: float=enemy_phase()
		if animation=="telegraph": frame=mini(2,int(phase*3))
		elif animation=="attack": frame=clampi(2+int(phase*4),2,5)
		elif animation=="recover": frame=clampi(6+int(phase*2),6,7)
	return Vector2i(frame,int(definition.rows.get(row_name,0)))

func enemy_phase() -> float:
	if role=="acechador":
		if animation=="telegraph": return clampf(1-actor.time_left/actor.settings.telegraph,0,1)
		if animation=="recover": return clampf(1-actor.time_left/actor.settings.recovery,0,1)
		return clampf(elapsed/.4,0,1)
	if animation=="telegraph": return clampf(1-actor.remaining/actor.settings.windup,0,1)
	if animation=="attack": return clampf(1-actor.remaining/actor.attack_duration(),0,1)
	return clampf(elapsed/.45,0,1)

func _draw() -> void:
	if texture == null:
		return
	var cell: int = definition.cell
	var scale_factor := visual_height / (96.0 if role=="nero" else 72.0)
	var frame := frame_info()
	var flip: float = actor.facing
	var shape := pose()
	if not trails.is_empty():
		var color: Color = motion.hero_color if role == "nero" else motion.enemy_color
		var start: Vector2 = to_local(trails[0].at) + Vector2(0, -visual_height * 0.5)
		var finish := Vector2(0, -visual_height * 0.5)
		draw_line(start, finish, Color(color, 0.18), 4)
		draw_line(start, finish, Color(color, 0.65), 1)
	for trail in trails:
		var trail_color: Color = motion.hero_color if role == "nero" else motion.enemy_color
		trail_color.a = 0.38 * (1 - trail.age / 0.16)
		draw_set_transform(to_local(trail.at), 0, Vector2(trail.flip * scale_factor, scale_factor))
		draw_texture_rect_region(texture, Rect2(-cell/2.0, -float(definition.baseline), cell, cell),
			Rect2(trail.frame.x * cell, trail.frame.y * cell, cell, cell), trail_color)
	draw_set_transform(Vector2.ZERO)
	# Sombra estrecha y estable; separa los pies del fondo sin tapar plataformas.
	if actor.is_on_floor() and animation != "die":
		draw_set_transform(Vector2(0, -0.5), 0, Vector2(1, 0.22))
		draw_circle(Vector2.ZERO, visual_height * 0.25, Color(0.02, 0.03, 0.04, 0.32))
	draw_set_transform(shape.offset, shape.tilt * flip, Vector2(flip*scale_factor, scale_factor) * shape.stretch)
	var tint := Color.WHITE
	if animation == "hurt": tint = Color(1, 0.70, 0.65)
	draw_texture_rect_region(texture,Rect2(-cell/2.0,-float(definition.baseline),cell,cell),Rect2(frame.x*cell,frame.y*cell,cell,cell),tint)
	draw_set_transform(Vector2.ZERO)
	if role!="guardian" or actor.armored:
		preload("res://scripts/presentation/enemy_accents.gd").draw(self,role,shape.offset,flip,shape.tilt,shape.stretch)
	if role in ["guardian","devorador"]:
		draw_rect(Rect2(-13,-visual_height-6,26,3),Color("#101b23"))
		var color := Color("#c4a36b") if role=="guardian" and actor.armored else Color("#88d2ca")
		draw_line(Vector2(-12,-visual_height-4),Vector2(-12+24*actor.health/actor.settings.health,-visual_height-4),color,1)
	if animation == "telegraph" or (role != "nero" and actor.state == 1):
		draw_line(Vector2(-10,-visual_height-6),Vector2(10,-visual_height-6),Color("#efbf71"),2)
		draw_line(Vector2(0,-visual_height-14),Vector2(0,-visual_height-9),Color("#efbf71"),2)
		# El aviso es continuo; nunca parpadea ni simula un golpe antes de tiempo.
		var extent := minf(8, elapsed * 12)
		draw_line(Vector2(-extent, 0), Vector2(extent, 0), Color("#efbf71"), 1)
	draw_action_fx()
	if pulse_left>0:
		var spread := 8 + (0.3 - pulse_left) * (20 if motion.reduced_motion else 60)
		draw_arc(Vector2(0,-12),spread,0,TAU,32,Color(0.5,1,0.95,pulse_left/0.3),1)
		if not motion.reduced_motion:
			draw_arc(Vector2(0,-12),spread*0.7,0,TAU,32,Color(0.5,1,0.95,pulse_left*1.5),1)
	fx.draw(self)

func draw_action_fx() -> void:
	if role != "nero":
		return
	var combat = actor.get_node_or_null("Combat")
	if combat == null:
		return
	var angle: float = 0.0 if actor.facing > 0 else PI
	if combat.attack_left > 0:
		var progress: float = clampf(1 - combat.attack_left / 0.12, 0, 1)
		var reverse := -1.0 if combat.combo_step == 2 else 1.0
		var sweep := angle + lerpf(-0.95, 0.95, progress) * reverse
		var color: Color = motion.heavy_color if combat.charged else motion.hero_color
		var center := Vector2(actor.facing * 7, -12)
		draw_arc(center, 24, sweep - 0.6, sweep + 0.15, 18, Color(color, 0.25), 4)
		draw_arc(center, 24, sweep - 0.45, sweep + 0.15, 16, color, 1)
		draw_line(center + Vector2.from_angle(sweep) * 20, center + Vector2.from_angle(sweep) * 25, Color("#fff0d4"), 1)
	if combat.charging:
		var readiness: float = minf(1, combat.charge_elapsed / combat.settings.charge_time)
		var center := Vector2(actor.facing * 10, -17)
		draw_arc(center, 4 + readiness * 4, -PI/2, -PI/2 + TAU * readiness, 24, motion.heavy_color, 1)
		if not motion.reduced_motion:
			for i in range(4):
				var theta := clock * 3 + i * TAU/4
				var at := center + Vector2.from_angle(theta) * (13 - readiness * 6)
				draw_rect(Rect2(at, Vector2.ONE), Color(motion.heavy_color, 0.4 + readiness * 0.5))
	if combat.heal_left > 0:
		var progress: float = 1 - combat.heal_left / combat.settings.heal_time
		draw_arc(Vector2(0, -12), 16, -PI/2, -PI/2 + TAU * progress, 28, Color("#82e8a3"), 1)
		for i in range(2 if motion.reduced_motion else 5):
			var rise := fmod(progress * 1.7 + i * 0.2, 1)
			var at := Vector2(sin(i * 2.4 + clock) * 7, -3 - rise * 21)
			draw_line(at, at + Vector2(0, -2), Color(0.51, 0.91, 0.64, sin(rise * PI)), 1)

func spawn_death() -> void:
	var ghost = preload("res://scripts/presentation/death_art.gd").new()
	ghost.texture = texture
	ghost.definition = definition
	ghost.position = actor.position
	ghost.visual_height = visual_height
	ghost.facing = actor.facing
	ghost.role = role
	ghost.armored = actor.armored if role=="guardian" else false
	ghost.z_index = actor.z_index
	actor.get_parent().add_child(ghost)
