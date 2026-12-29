extends Node3D
## Recortes sem fundo para a logo. Uso: godot res://testes/Logo.tscn -- <quem> saida.png

func _ready() -> void:
	RenderingServer.render_loop_enabled = false # sem placa de vídeo aqui: só desenha os últimos quadros (precisa de --fixed-fps)
	var a: PackedStringArray = OS.get_cmdline_user_args()
	get_viewport().transparent_bg = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.82, 0.95)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	var cam := Camera3D.new()
	cam.environment = env
	cam.fov = 24
	add_child(cam)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-40, 205, 0)
	sol.light_color = Color(1, 0.93, 0.84)
	sol.light_energy = 0.8
	sol.shadow_enabled = true
	add_child(sol)
	var borda := DirectionalLight3D.new() # luz violeta por trás, como a da Fenda
	borda.rotation_degrees = Vector3(-25, 30, 0)
	borda.light_color = Color(0.8, 0.5, 1.0)
	borda.light_energy = 0.7
	add_child(borda)
	# quem: [pose, tempo, giro, altura da mira, distância]
	var l: Dictionary = {"rex": ["ruge", 1.2, 38.0, 3.6, 25.0], "gigante": ["soca", 0.5, 24.0, 3.1, 22.0], "naja": ["cospe", 1.0, -26.0, 2.7, 21.0],
		"guardiao": ["plasma", 0.5, -22.0, 2.6, 18.0], "rainha": ["chuva", 1.0, 0.0, 3.6, 17.0]}
	var heroi: Dictionary = {"valete": ["corte1", 0.22, 40.0], "mago": ["magia", 0.27, 18.0], "trovao": ["especial", 1.2, 14.0], "flamejante": ["poder", 0.3, -18.0]}
	if l.has(a[0]):
		var d: Array = l[a[0]]
		var s: Sombra = {"rex": Rex, "gigante": Gigante, "naja": Naja, "guardiao": Guardiao, "rainha": Rainha}[a[0]].new()
		s.jogo = Jogo.new()
		s.rotation_degrees.y = d[2]
		add_child(s)
		s.set_physics_process(false)
		s.estado = d[0]
		s.t = d[1]
		for i in 60:
			s._anima(0.05)
		if s is Gigante:
			s._corpo.rotation.x = 0.0
		if s is Naja:
			s._monte.visible = false
		cam.look_at_from_position(Vector3(0, d[3] - 1.2, -d[4]), Vector3(0, d[3], 0))
	elif heroi.has(a[0]):
		var d: Array = heroi[a[0]]
		var b := Boneco.new()
		add_child(b)
		b.monta(a[0])
		b.rotation_degrees.y = d[2]
		for k in 40:
			b.anima(0.05, 0.0, true, 0.0, d[0], float(d[1]) * (k + 1) / 40.0)
		b._pisca = 9.0
		b.anima(0.001, 0.0, true, 0.0, d[0], d[1])
		cam.look_at_from_position(Vector3(0, 1.35, -6.6), Vector3(0, 1.5, 0))
	else:
		var tc := Tico.new()
		add_child(tc)
		tc.set_process(false)
		tc.set_physics_process(false)
		tc.rotation_degrees.y = 35
		cam.look_at_from_position(Vector3(0, 0.3, -3.0), Vector3.ZERO)
	for i in 3:
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[1])
	get_tree().quit()
