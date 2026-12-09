extends Area2D
var campaign
var source_id: String
var age: float=0
var collecting: bool=false
var retry: float=0

func _ready() -> void:
	collision_layer=0; collision_mask=2
	var collider:=CollisionShape2D.new()
	var shape:=CircleShape2D.new(); shape.radius=8
	collider.shape=shape; add_child(collider)
	body_entered.connect(collect)

func collect(body: Node) -> void:
	if body!=campaign.player or collecting or retry>0 or campaign.combat.dead: return
	collecting=true
	if preload("res://scripts/living/economy.gd").claim(campaign.progress,source_id):
		campaign.overlay.show_notice("Fragmentos recogidos · %s disponibles. Taller de Orun en S01." % preload("res://scripts/living/economy.gd").balance(campaign.progress.data))
		queue_free()
	elif campaign.progress.data.missions.get("FRAGMENT_"+source_id,false): queue_free()
	else:
		collecting=false; retry=1
		campaign.overlay.show_notice("No se guardó la recogida. El fragmento permanece disponible.")

func _process(delta: float) -> void:
	age+=delta; retry=maxf(0,retry-delta)
	var target: Vector2=campaign.player.global_position+Vector2(0,-10)
	if age>.35 and global_position.distance_to(target)<75:
		global_position=global_position.move_toward(target,100*delta)
	if global_position.distance_to(target)<10: collect(campaign.player)
	queue_redraw()

func _draw() -> void:
	var reduced: bool=preload("res://resources/motion_settings.tres").reduced_motion
	var bob: float=0 if reduced else sin(age*3)*2
	draw_circle(Vector2(0,bob),7,Color(.3,.9,1,.12))
	var points:=PackedVector2Array([Vector2(0,-4+bob),Vector2(3,bob),Vector2(0,4+bob),Vector2(-3,bob)])
	draw_colored_polygon(points,Color("#8ae0ce"))
