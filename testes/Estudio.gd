extends Node3D
## Fotos dos personagens e das poses. Uso: godot res://testes/Estudio.tscn -- <rostos|poses|elenco> saida.png

func _ready() -> void:
	RenderingServer.render_loop_enabled = false # sem placa de vídeo aqui: só desenha os últimos quadros
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.4, 0.55)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.78, 0.85)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	var cam := Camera3D.new()
	cam.environment = env
	add_child(cam)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-38, 205, 0)
	sol.light_color = Color(1, 0.92, 0.82)
	sol.light_energy = 0.9
	sol.shadow_enabled = true
	add_child(sol)
	var f := Forma.new()
	f.caixa(Vector3(60, 0.1, 60), Vector3(0, -0.05, 0), Color(0.36, 0.36, 0.44), Vector3.ZERO, 0.0)
	f.no(self)
	match a[0]:
		"rostos":
			for i in a.size() - 2:
				var b := Boneco.new()
				add_child(b)
				b.monta(a[i + 2])
				b.position.x = 1.25 - i * 0.5
				b.position.y = 1.62 * (1.0 - b.scale.x)
				for k in 30:
					b.anima(0.03, 0.0, true, 0.0)
			cam.fov = 24
			cam.look_at_from_position(Vector3(0, 1.62, -4.2), Vector3(0, 1.56, 0))
		"pets": # Estudio.tscn -- pets saida.png giro heroi:velocidade[:fase]...
			for i in a.size() - 3:
				var q: PackedStringArray = a[i + 3].split(":")
				var p := Pet.new()
				add_child(p)
				p.veste(q[0])
				p.set_process(false)
				p.position = Vector3(((a.size() - 4) * 0.5 - i) * 1.5, 0.75, 0)
				p.rotation_degrees.y = float(a[2])
				p._t = 1.2
				p._vel = Vector3(0, 0, -float(q[1]))
				p._fase = float(q[2]) if q.size() > 2 else 0.6
				p._posa(0.0)
			cam.fov = 26
			cam.look_at_from_position(Vector3(0, 1.1, -(a.size() - 3) * 1.35 - 0.6), Vector3(0, 0.95, 0))
		"elenco": # Estudio.tscn -- elenco saida.png valete odila:conversa rainha... (id[/nível][:acao[:giro[:tempo]]])
			for i in a.size() - 2:
				var q: PackedStringArray = a[i + 2].split(":")
				var b := Boneco.new()
				add_child(b)
				b.monta(q[0].get_slice("/", 0))
				if "/" in q[0]: # nível do equipamento
					b.melhora(int(q[0].get_slice("/", 1)), int(q[0].get_slice("/", 1)))
				b.position.x = (a.size() - 3) * 0.65 - i * 1.3
				b.rotation_degrees.y = float(q[2]) if q.size() > 2 else 0.0
				for k in 30:
					b.anima(0.03, 0.0, true, 0.0, q[1] if q.size() > 1 else "", float(q[3]) * (k + 1) / 30.0 if q.size() > 3 else 0.0)
			cam.fov = 26
			cam.look_at_from_position(Vector3(0, 1.5, -(a.size() - 2) * 1.72 - 0.4), Vector3(0, 0.95, 0))
		"corrida": # Estudio.tscn -- corrida saida.png heroi giro velocidade: oito momentos do mesmo ciclo
			for i in 8:
				var b := Boneco.new()
				add_child(b)
				b.monta(a[2])
				b.position = Vector3(2.4 - (i % 4) * 1.6, 0, (i / 4) * 2.6)
				b.rotation_degrees.y = float(a[3])
				var dt: float = 1.0 / 60.0
				for k in 200 + i * int(roundf(3.121 / float(a[4]) * 60.0 / 8.0)):
					b.anima(dt, float(a[4]), true, 0.0)
			cam.fov = 30
			cam.look_at_from_position(Vector3(0, 3.4, -8.2), Vector3(0, 0.75, 1.2))
		"poses":
			var l: Array = []
			for q in 6:
				l.append(["corre", q / 6.0])
			if a[2] == "c":
				for q in 6:
					l.append(["anda", q / 6.0])
			for q: float in [0.1, 0.3, 0.45, 0.6, 0.75, 0.95]:
				l.append(["rolar", q])
			for q: float in [0.25, 0.4, 0.55]:
				l.append(["corte1", q])
			for q: float in [0.22, 0.38, 0.55]:
				l.append(["corte2", q])
			for q: float in [0.3, 0.45, 0.6]:
				l.append(["corte3", q])
			l.append_array([["sobe", 0.0], ["desce", 0.0], ["queda", 0.5]])
			l.append_array([["impacto", 0.4], ["magia", 0.32], ["magia", 0.58], ["escudo", 0.0], ["vitoria", 0.5], ["dano", 0.2]])
			l = l.slice(0, 12) if a[2] == "c" else l.slice(12, 27) if a[2] == "a" else l.slice(6, 12) + l.slice(18, 27) # duas folhas
			for i in l.size():
				var b := Boneco.new()
				add_child(b)
				b.monta(Classe.TODAS[i % 4])
				b.position = Vector3(3.9 - (i % 5) * 1.95, 0, (i / 5) * 2.6)
				b.rotation_degrees.y = -60 if l[i][0] in ["corre", "anda"] else -40
				var n: String = l[i][0]
				var t: float = l[i][1]
				for k in 40:
					match n:
						"corre", "anda":
							b._fase = t * TAU
							b.anima(0.0001 if k < 39 else 0.4, 5.2 if n == "corre" else 1.4, true, 0.0)
							b._fase = t * TAU - 0.0
						"sobe":
							b.anima(0.05, 4, false, 6.0)
						"desce":
							b.anima(0.05, 4, false, -7.0)
						"escudo":
							b.anima(0.05, 0, true, 0, "", 0, true)
						"queda":
							b.anima(0.05, 0, false, -9, n, t)
						_:
							b.anima(0.05, 0, true, 0, n, t * (k + 1) / 40.0)
			cam.fov = 30
			cam.look_at_from_position(Vector3(0, 5.5, -9), Vector3(0, 0.3, 2.0))
	for i in 3:
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[1])
	get_tree().quit()
