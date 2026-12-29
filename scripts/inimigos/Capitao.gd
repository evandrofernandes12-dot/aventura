class_name Capitao
extends Sombra
## Capitão da Rainha: guarda o caminho até o chefão de cada época. Salta, bate no chão (pule a onda!) e fica cansado.

const NOMES: Array[String] = ["", "Capitão Geada", "Capitão Garra", "Capitão das Areias", "Capitão Cromo"]
var _salta: float = 4.0
var _de := Vector3.ZERO
var _para := Vector3.ZERO
var _onda: float = -1.0
var _onda_c := Vector3.ZERO
var _bateu: bool = false
var _onda_no: MeshInstance3D
var _chamou: bool = false


func _ready() -> void:
	var r: int = clampi(Mundo.regiao, 1, 4)
	extra = true
	nome_chefe = NOMES[r]
	tamanho = 1.85
	vida = 26 + r * 4
	corrida = 4.0
	PRETO = [Color.BLACK, Color(0.24, 0.36, 0.6), Color(0.36, 0.16, 0.12), Color(0.34, 0.24, 0.14), Color(0.22, 0.2, 0.36)][r]
	_racha = [Color.WHITE, Color(0.5, 0.92, 1.0), Color(1.0, 0.45, 0.1), Color(1.0, 0.8, 0.25), Color(1.0, 0.32, 0.68)][r]
	super()
	var metal: Color = [Color.WHITE, Color(0.75, 0.88, 1.0), Color(0.93, 0.88, 0.76), Deserto.OURO, Futuro.BRANCO][r]
	var f := Forma.new() # armadura
	var g: int = Forma.FOSCO if r == 2 else Forma.METAL
	for sx: float in [-1.0, 1.0]:
		f.bola(0.3, Vector3(sx * 0.52, 1.36, 0.02), metal, Vector3(1.1, 0.7, 1.1), Vector3(0, 0, sx * -20), g)
		f.cil(0.1, 0.0, 0.45, Vector3(sx * 0.68, 1.62, 0.02), _racha, Vector3(0, 0, sx * -28), Forma.BRILHO, 6)
	f.caixa(Vector3(0.62, 0.36, 0.12), Vector3(0, 1.0, -0.5), metal, Vector3(-8, 0, 0), 0.05, g)
	f.bola(0.11, Vector3(0, 1.02, -0.58), _racha, Vector3(1, 1, 0.5), Vector3.ZERO, Forma.BRILHO)
	f.anel(0.4, 0.5, Vector3(0, 0.62, 0), metal, Vector3.ZERO, g)
	_malhas.append(f.no(_corpo))
	f = Forma.new() # elmo
	f.anel(0.24, 0.36, Vector3(0, 0.24, 0), metal, Vector3(-8, 0, 0), g)
	for k in 5:
		var a: float = PI + PI * (k + 0.5) / 5.0
		f.cil(0.06, 0.0, 0.3 + 0.16 * float(k == 2), Vector3(cos(a) * 0.3, 0.42, sin(a) * 0.3), _racha if k == 2 else metal, Vector3.ZERO, Forma.BRILHO if k == 2 else g, 5)
	_malhas.append(f.no(_cab))
	_onda_no = MeshInstance3D.new()
	var t2 := TorusMesh.new()
	t2.inner_radius = 0.9
	t2.outer_radius = 1.0
	t2.rings = 40
	t2.ring_segments = 5
	_onda_no.mesh = t2
	_onda_no.material_override = Mundo.luz(_racha, 1.5, 0.85)
	_onda_no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_onda_no.top_level = true
	_onda_no.visible = false
	add_child(_onda_no)


func aberto() -> bool:
	return estado in ["tonta", "cansa"]


func _physics_process(dt: float) -> void:
	_move_onda(dt)
	var h: Heroi = jogo.heroi
	var para: Vector3 = h.global_position - global_position
	para.y = 0
	if estado == "persegue":
		_salta -= dt
		if _salta <= 0.0 and h.livre and h.is_on_floor():
			_muda("carrega")
			Som.toca(voz, 0.0, 0.6)
	if estado not in ["carrega", "salto", "cansa"]:
		super(dt)
		return
	t += dt
	match estado:
		"carrega":
			_vira(para, dt, 8.0)
			if t > 0.75:
				_muda("salto")
				_de = global_position
				_para = limita(h.global_position - para.normalized() * 1.2)
				Som.toca("impulso", -3.0, 0.6)
		"salto":
			var k: float = clampf(t / 0.8, 0.0, 1.0)
			var p: Vector3 = _de.lerp(_para, k)
			p.y = Mundo.altura(p.x, p.z) + 4.2 * 4.0 * k * (1.0 - k)
			global_position = p
			if k >= 1.0:
				_muda("cansa")
				_salta = 5.0 if vida * 2 > vida_max else 3.6
				_onda = 0.8
				_onda_c = global_position
				_bateu = false
				Som.toca("fenda", 1.0, 0.8)
				jogo.camera.treme(0.5)
				Efeito.poeira(jogo, global_position, 16, 3.0)
				if h.global_position.distance_to(global_position) < 1.9 and h.is_on_floor():
					_bateu = true
					h.recebe(2, global_position)
				if not _chamou and vida * 2 <= vida_max:
					_chamou = true
					jogo.jornada.reforco(self)
		"cansa":
			if t > 2.0:
				_muda("persegue")
	_vel = Vector3.ZERO
	_anima(dt)
	if estado == "carrega":
		_corpo.position.y = lerpf(_corpo.position.y, -0.25, 1.0 - exp(-10.0 * dt))
	elif estado == "cansa":
		_corpo.rotation.x = lerp_angle(_corpo.rotation.x, 0.3 + 0.08 * sin(t * 7.0), 1.0 - exp(-9.0 * dt))


func _move_onda(dt: float) -> void:
	_onda_no.visible = _onda > 0.0
	if _onda <= 0.0:
		return
	_onda += dt * 7.5
	_onda_no.global_position = _onda_c + Vector3(0, 0.25, 0)
	_onda_no.scale = Vector3(_onda, 2.4, _onda)
	var h: Heroi = jogo.heroi
	var d: float = Vector2(h.global_position.x - _onda_c.x, h.global_position.z - _onda_c.z).length()
	if not _bateu and absf(d - _onda) < 0.45 and h.global_position.y - Mundo.altura(h.global_position.x, h.global_position.z) < 0.5:
		_bateu = true
		h.recebe(2, _onda_c)
	if _onda > 9.0:
		_onda = -1.0


## Grande demais para se assustar: só cansado ou tonto os golpes valem em dobro.
func apanha(dano: int, empurra: Vector3) -> void:
	if not viva():
		return
	if estado == "ronda":
		_muda("persegue")
	vida -= dano * (2 if aberto() else 1)
	Som.toca("acerto", 0.0, 0.75)
	Efeito.faisca(jogo, global_position + Vector3(0, 1.8, 0), _racha, 12)
	_vel = empurra * 0.2
	_pisca()
	jogo.camera.treme(0.14)
	if vida <= 0:
		_onda = -1.0
		_muda("morre")
		Som.toca("sombra_morre", 2.0, 0.7)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.8, 0), _racha, 50)
