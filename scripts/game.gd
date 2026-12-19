extends Node3D

const SPEED := 3.2
var player: CharacterBody3D
var camera: Camera3D
var message: Label
var start_button: Button
var move := Vector2.ZERO
var look_finger := -1
var yaw := 0.0
var pitch := 0.0
var started := false
var mimic: Node3D
var scare_shown := false

func _ready() -> void:
    _make_house()
    _make_player()
    _make_ui()
    _say("Maxi está solo en casa. Misael salió a comprar.")

func _material(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.95
    return m

func _block(pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    add_child(body)
    var mesh := MeshInstance3D.new()
    var shape_mesh := BoxMesh.new()
    shape_mesh.size = size
    mesh.mesh = shape_mesh
    mesh.material_override = _material(color)
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    collision.shape = box
    body.add_child(collision)

func _make_house() -> void:
    _block(Vector3(0, -0.15, 0), Vector3(12, 0.3, 24), Color(0.12, 0.11, 0.10))
    _block(Vector3(0, 3.2, 0), Vector3(12, 0.2, 24), Color(0.04, 0.04, 0.05))
    _block(Vector3(-6, 1.5, 0), Vector3(0.2, 3, 24), Color(0.18, 0.17, 0.16))
    _block(Vector3(6, 1.5, 0), Vector3(0.2, 3, 24), Color(0.18, 0.17, 0.16))
    _block(Vector3(0, 1.5, -12), Vector3(12, 3, 0.2), Color(0.18, 0.17, 0.16))
    _block(Vector3(0, 1.5, 12), Vector3(12, 3, 0.2), Color(0.18, 0.17, 0.16))
    _block(Vector3(-2.4, 1.5, -4), Vector3(0.18, 3, 8), Color(0.16, 0.15, 0.15))
    _block(Vector3(2.4, 1.5, 4), Vector3(0.18, 3, 8), Color(0.16, 0.15, 0.15))
    var light := OmniLight3D.new()
    light.position = Vector3(0, 2.7, 6)
    light.light_color = Color(1.0, 0.78, 0.56)
    light.light_energy = 1.4
    light.omni_range = 9.0
    add_child(light)
    var cold_light := OmniLight3D.new()
    cold_light.position = Vector3(0, 2.7, -6)
    cold_light.light_color = Color(0.55, 0.62, 1.0)
    cold_light.light_energy = 0.45
    cold_light.omni_range = 7.0
    add_child(cold_light)
    mimic = Node3D.new()
    mimic.position = Vector3(0, 0, -9)
    mimic.visible = false
    add_child(mimic)
    var silhouette := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.9
    silhouette.mesh = capsule
    silhouette.position.y = 0.95
    silhouette.material_override = _material(Color(0.008, 0.008, 0.012))
    mimic.add_child(silhouette)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0, 0.9, 8)
    add_child(player)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.height = 1.8
    capsule.radius = 0.3
    collision.shape = capsule
    player.add_child(collision)
    camera = Camera3D.new()
    camera.position.y = 0.65
    camera.current = true
    player.add_child(camera)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(root)
    message = Label.new()
    message.anchor_left = 0.12
    message.anchor_right = 0.88
    message.anchor_top = 0.04
    message.anchor_bottom = 0.18
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message.add_theme_font_size_override("font_size", 22)
    root.add_child(message)
    _move_button(root, "▲", Vector2(90, -190), Vector2(0, -1))
    _move_button(root, "▼", Vector2(90, -75), Vector2(0, 1))
    _move_button(root, "◀", Vector2(25, -132), Vector2(-1, 0))
    _move_button(root, "▶", Vector2(155, -132), Vector2(1, 0))
    start_button = Button.new()
    start_button.text = "COMENZAR"
    start_button.anchor_left = 0.5
    start_button.anchor_right = 0.5
    start_button.anchor_top = 0.5
    start_button.anchor_bottom = 0.5
    start_button.offset_left = -100
    start_button.offset_right = 100
    start_button.offset_top = -30
    start_button.offset_bottom = 30
    root.add_child(start_button)
    start_button.pressed.connect(_start)

func _move_button(root: Control, caption: String, offset: Vector2, direction: Vector2) -> void:
    var b := Button.new()
    b.text = caption
    b.anchor_left = 0
    b.anchor_right = 0
    b.anchor_top = 1
    b.anchor_bottom = 1
    b.offset_left = offset.x
    b.offset_right = offset.x + 58
    b.offset_top = offset.y
    b.offset_bottom = offset.y + 58
    root.add_child(b)
    b.button_down.connect(func(): move = direction)
    b.button_up.connect(func(): move = Vector2.ZERO)

func _start() -> void:
    started = true
    start_button.hide()
    _say("Bajá las escaleras y buscá a Misael. Si escuchás algo raro, tené cuidado.")

func _input(event: InputEvent) -> void:
    if not started:
        return
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * 0.4:
            look_finger = event.index
        elif not event.pressed and event.index == look_finger:
            look_finger = -1
    elif event is InputEventScreenDrag and event.index == look_finger:
        _look(event.relative)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _look(event.relative)

func _look(delta: Vector2) -> void:
    yaw -= delta.x * 0.004
    pitch = clamp(pitch - delta.y * 0.004, -1.0, 1.0)
    player.rotation.y = yaw
    camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
    if not started:
        return
    var direction := (player.transform.basis * Vector3(move.x, 0, move.y)).normalized()
    player.velocity.x = direction.x * SPEED
    player.velocity.z = direction.z * SPEED
    if not player.is_on_floor():
        player.velocity.y -= 18.0 * delta
    player.move_and_slide()
    if player.position.z < -5.0 and not scare_shown:
        scare_shown = true
        mimic.visible = true
        _say("Esa voz... no es Misael. ¡Volvé a tu habitación!")
        
func _say(text: String) -> void:
    if message:
        message.text = text
