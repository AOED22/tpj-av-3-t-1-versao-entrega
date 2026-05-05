extends CharacterBody3D

const SPEED = 5
const JUMP_VELOCITY = 5

const decal_spr = preload("res://bullethole_sprite.tscn")
const impact = preload("res://impacto.tscn")
@onready var arma: Node3D = $camera/joker_cubo

var cdp = 0.3
var cdp_spread = 1.2
var pode_atirar = true
var pode_atirar_spread = true
var zoom = false
@onready var anim: AnimationPlayer = $camera/joker_cubo/anim
var arma_equipada = false

func _ready() -> void:
	$"../CanvasLayer".visible = false

func _physics_process(delta: float) -> void:
	
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	
	var direcao = Input.get_vector("esquerda", "direita", "cima", "baixo") * SPEED
	velocity = Vector3(direcao.x, velocity.y, direcao.y).rotated(Vector3.UP, $camera.rotation.y)
	move_and_slide()
	
	if Input.is_action_just_pressed("zoom"):
		if zoom == false:
			$camera.fov = 30
			zoom = true
		else:
			$camera.fov = 75
			zoom = false
			
			

	if Input.is_action_just_pressed("equipar"):
		if arma_equipada == true:
			anim.play("guardar")
			arma_equipada = false
			$"../CanvasLayer".visible = false
		else:
			anim.play("equipar")
			arma_equipada = true
			$"../CanvasLayer".visible = true
			
func _unhandled_input(event):
	if event is InputEventMouseMotion:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) # Importante!
		$camera.rotation.y += -event.relative.x * 0.01
		$camera.rotation.x += -event.relative.y * 0.01
		$camera.rotation.x = clamp($camera.rotation.x, deg_to_rad(-30), deg_to_rad(60))


func atirar_raio_da_camera_fps(mouse_pos: Vector2):
	var camera = get_viewport().get_camera_3d()
	var origin = camera.project_ray_origin(mouse_pos)
	var end = origin + camera.project_ray_normal(mouse_pos) * 1000
	var space_state = get_world_3d().direct_space_state

	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.exclude = [self]  # Excluímos o personagem do RayCast

	var result = space_state.intersect_ray(query)

	if result.is_empty():
		return null
	else:
		return result  # Retornamos não só a posição, mas o resultado inteiro do RayCast

func _input(event: InputEvent) -> void:
	##if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		##atirar_projetil(event.position)
	#if Input.is_action_pressed("atirar"):
		#atirar_projetil(get_viewport().get_mouse_position())
	if arma_equipada == true:
		if Input.is_action_pressed("atirar"):
			atirar()
			
		if Input.is_action_pressed("spread"):
			atirar_spread()


func atirar():
	if not pode_atirar:
		return

	anim.play("shoot")
	atirar_projetil(get_viewport().get_mouse_position())
	pode_atirar = false
	await get_tree().create_timer(cdp).timeout
	pode_atirar = true


func atirar_projetil(from):
	var alvo = atirar_raio_da_camera_fps(from)
	print(alvo)
	if alvo != null:
		
		if alvo.collider.has_method("tomar_dano"):
			$Somkill.playing = true
			alvo.collider.tomar_dano()
			var impct = impact.instantiate()
			get_parent().add_child(impct)
			impct.global_position = alvo.position + (alvo.normal * 0.02)
			impct.play("efeito")
		else: 
			var dcl = decal_spr.instantiate()
			get_parent().add_child(dcl)
			dcl.global_position = alvo.position + (alvo.normal * 0.01)
			dcl.look_at(alvo.position + alvo.normal, Vector3.UP, true)
				
			var impct = impact.instantiate()
			get_parent().add_child(impct)
			impct.global_position = alvo.position + (alvo.normal * 0.02)
			impct.play("efeito")
				

func atirar_spread():
	if not pode_atirar_spread:
		return
		
	anim.play("spread_shoot")
	for i in 3:
		var spread = Vector2(
			randf_range(-30, 30),
			randf_range(-30, 30)
		)

		var mouse_pos = get_viewport().get_mouse_position() + spread
		atirar_projetil(mouse_pos)
	pode_atirar_spread = false
	await get_tree().create_timer(cdp_spread).timeout
	pode_atirar_spread = true
