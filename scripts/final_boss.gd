extends CharacterBody2D
## Arena determinista: aviso bloqueado, daño activo y recuperación separados.
enum State { WAIT, WARNING, ACTIVE, RECOVER, SHIFT, PEACE }
var identity: String = "MARA"
var sector
var player
var settings: Resource
var health: float
var phase: int = 1
var state: State = State.WAIT
var remaining: float = 0
var pattern: String = ""
var cycle: int = 0
var facing: float = -1
var defeated: bool = false
var zones: Array[Rect2] = []
var struck: bool = false
var visual
var hurt_left: float = 0
var fx = preload("res://scripts/presentation/motion_fx.gd").new()

func _ready() -> void:
	settings=load("res://resources/mara_settings.tres" if identity=="MARA" else "res://resources/horizonte_settings.tres")
	health=settings.health
	collision_layer=0 if defeated else 4
	collision_mask=1
	var shape := RectangleShape2D.new()
	shape.size=Vector2(24,35) if identity=="MARA" else Vector2(40,44)
	var collider := CollisionShape2D.new()
	collider.shape=shape
	collider.position.y=-shape.size.y/2
	add_child(collider)
	visual=preload("res://scripts/presentation/boss_art.gd").new()
	visual.identity=identity.to_lower()
	add_child(visual)
	if defeated: state=State.PEACE

func _physics_process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	fx.tick(delta)
	hurt_left=maxf(0,hurt_left-delta)
	visual.hurt=hurt_left/0.15
	visual.phase=phase
	visual.warning=clampf(1-remaining/settings.windup,0,1) if state==State.WARNING else 0.0
	visual.moving=false
	velocity=Vector2(0,900*delta)
	if state==State.PEACE or sector.progress.blocked:
		move_and_slide()
		queue_redraw()
		return
	facing=-1 if player.position.x<position.x else 1
	if state==State.WAIT:
		if player.position.x>=120: begin_pattern()
	else:
		remaining=maxf(0,remaining-delta)
		match state:
			State.WARNING:
				if remaining<=0:
					state=State.ACTIVE
					struck=false
					remaining=settings.field_time if pattern=="campo" else (0.52 if phase==2 and identity=="MARA" else settings.active_time)
			State.ACTIVE:
				apply_threats()
				if remaining<=0: recover()
			State.RECOVER:
				if identity=="MARA" and absf(player.position.x-position.x)>40:
					velocity.x=facing*32
					visual.moving=true
				if remaining<=0: begin_pattern()
			State.SHIFT:
				if remaining<=0: recover()
	move_and_slide()
	queue_redraw()

func begin_pattern(forced: String = "") -> void:
	var patterns := ["sondas","campo"] if identity=="MARA" else ["barrido","sondas","recuerdo"]
	pattern=forced if not forced.is_empty() else patterns[cycle%patterns.size()]
	cycle+=1
	zones.clear()
	var x := clampf(float(player.position.x),80,560)
	if pattern=="campo":
		zones.append(Rect2(x-48,48,96,96))
	elif pattern=="barrido":
		zones.append(Rect2(100,134,460,10))
		if phase==2: zones.append(Rect2(x-settings.zone_width/2,44,settings.zone_width,100))
	elif pattern=="recuerdo":
		var index := cycle%maxi(1,sector.room.echoes.platforms.size())
		if not sector.room.echoes.platforms.is_empty():
			var platform = sector.room.echoes.platforms[index]
			if not platform.occupied(): platform.activate(sector.room.echoes.settings.duration)
			zones.append(Rect2(platform.position.x-16,44,32,100))
	else:
		zones.append(Rect2(x-settings.zone_width/2,44,settings.zone_width,100))
		zones.append(Rect2(clampf(x+100,80,592)-settings.zone_width/2,44,settings.zone_width,100))
		if phase==2 and identity=="MARA": zones.append(Rect2(clampf(x-100,48,560)-settings.zone_width/2,44,settings.zone_width,100))
	state=State.WARNING
	remaining=settings.windup
	struck=false
	queue_redraw()

func apply_threats() -> void:
	if pattern=="campo":
		sector.room.echoes.suppression_zones=zones.duplicate()
		for platform in sector.room.echoes.platforms:
			if zones[0].has_point(platform.position) and platform.state>=platform.State.ACTIVE and not platform.anchor_exiting:
				if sector.room.echoes.anchor.platform==platform:
					sector.room.echoes.anchor.stop("Campo de supresión · salida 0,5 s.",true)
				else:
					platform.anchor_exiting=true
					platform.state=platform.State.WARNING
					platform.remaining=0.5
	if struck or sector.combat.dead: return
	var body := Rect2(player.position-Vector2(6,24),Vector2(12,24))
	for zone in zones:
		if zone.intersects(body):
			if sector.combat.receive_damage(settings.damage): struck=true
			return

func recover() -> void:
	state=State.RECOVER
	remaining=settings.phase_recovery if phase==2 else settings.recovery
	sector.room.echoes.suppression_zones.clear()
	zones.clear()

func receive_hit(amount: float, _charged: bool) -> bool:
	if defeated or amount<=0 or state==State.SHIFT or state==State.WAIT: return false
	var next := maxf(0,health-amount)
	if phase==1 and next<=settings.health/2:
		health=settings.health/2
		phase=2
		state=State.SHIFT
		remaining=settings.phase_pause
		zones.clear()
		sector.room.echoes.suppression_zones.clear()
		fx.burst(global_position+Vector2(0,-25),Color("#f6cc72"),true)
	elif next<=0:
		if not sector.boss_victory(identity): return false
		health=0
		defeated=true
		state=State.PEACE
		collision_layer=0
		zones.clear()
		sector.room.echoes.suppression_zones.clear()
		sector.room.enemies.erase(self)
		fx.burst(global_position+Vector2(0,-25),Color("#8ae0ce"),true)
	else: health=next
	hurt_left=0.15
	queue_redraw()
	return true

func _draw() -> void:
	for zone in zones:
		var color := Color("#e9bf77") if state==State.WARNING else Color("#e29c79")
		draw_rect(Rect2(zone.position-position,zone.size),Color(color,0.14 if state==State.WARNING else 0.38))
		draw_rect(Rect2(zone.position-position,zone.size),color,false,1)
	if state==State.SHIFT:
		draw_arc(Vector2(0,-24),28,0,TAU,40,Color("#f6cc72"),1)
	if not defeated:
		draw_rect(Rect2(-35,-77,100,12),Color("#101b23"))
		draw_string(ThemeDB.fallback_font,Vector2(-32,-68),"%s · Fase %d" % [identity.capitalize(),phase],HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color("#e9bf77"))
		draw_rect(Rect2(-24,-62,48,3),Color("#17232f"))
		draw_line(Vector2(-24,-61),Vector2(-24+48*health/settings.health,-61),Color("#e9bf77"),2)
	fx.draw(self)
