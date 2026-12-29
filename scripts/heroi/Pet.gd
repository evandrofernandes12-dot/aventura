class_name Pet
extends Node3D
## O bicho companheiro, um para cada classe: leão (guerreiro), coruja (mago) e águia (arqueiro).
## Anda ou voa ao lado do herói, descansa quando ele para e ajuda na luta. O corpo é esculpido em ferramentas/pets/pets.py.

const DADOS: Dictionary = {
	"guerreiro": {"bicho": "leao", "nome": "Brasa", "desc": "o leão", "espera": 5.0, "alcance": 8.0, "tam": 0.92, "cor": Color(1.0, 0.72, 0.25), "faz": "salta nos inimigos"},
	"mago": {"bicho": "coruja", "nome": "Lua", "desc": "a coruja", "espera": 6.0, "alcance": 10.0, "tam": 1.3, "cor": Color(0.75, 0.5, 1.0), "faz": "deixa os inimigos tontos"},
	"arqueiro": {"bicho": "aguia", "nome": "Rajada", "desc": "a águia", "espera": 5.0, "alcance": 13.0, "tam": 1.12, "cor": Color(0.45, 1.0, 0.75), "faz": "mergulha nos inimigos"},
}
const CHAO: int = 1
static var _pelo: ShaderMaterial
static var quieto: bool = false # só nos testes: não ataca

var jogo: Jogo
var alvo: Heroi
var classe: String = "guerreiro"
var bicho: String = "leao"
var estado: String = "segue" # segue, ataca, volta
var presa: Sombra
var golpes: int = 0 # quantas vezes já acertou alguém
var espera: float = 2.5
var voa: float = 0.0 # 0 pousado, 1 voando
var _esq: Skeleton3D
var _o: Dictionary = {}
var _corpo := Node3D.new()
var _t: float = 0.0
var _fase: float = 0.0
var _vel := Vector3.ZERO
var _parado: float = 0.0
var _longe: float = 0.0
var _acao: float = 0.0
var _de := Vector3.ZERO
var _trilha: PackedVector3Array = []
var _lugar := Vector3.ZERO # onde o leão quer ficar
var _conta: int = 0
var _boca: float = 0.0
var _sentado: float = 0.0
var _sumido: bool = false


static func cria(j: Jogo, c: String) -> Pet:
	var p := Pet.new()
	p.jogo = j
	p.classe = Classe.valida(c)
	p.bicho = DADOS[p.classe]["bicho"]
	return p


func _ready() -> void:
	add_child(_corpo)
	var cena: Node3D = (load("res://assets/pets/%s.glb" % bicho) as PackedScene).instantiate()
	_corpo.add_child(cena)
	scale = Vector3.ONE * float(DADOS[classe]["tam"])
	_esq = cena.find_children("*", "Skeleton3D", true, false)[0]
	for i in _esq.get_bone_count():
		_o[_esq.get_bone_name(i)] = i
	if _pelo == null:
		_pelo = ShaderMaterial.new()
		_pelo.shader = load("res://assets/pets/pelo.gdshader")
		_pelo.set_shader_parameter("fios", load("res://assets/pets/pelagem.png"))
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		m.set_surface_override_material(0, _pelo)
		m.set_surface_override_material(1, Forma.material(Forma.METAL))
		m.custom_aabb = AABB(Vector3(-1.6, -1.2, -1.6), Vector3(3.2, 3.2, 3.2))
	_posa(0.0)


func nome() -> String:
	return "%s, %s" % [DADOS[classe]["nome"], DADOS[classe]["desc"]]


func ave() -> bool:
	return bicho != "leao"


func frente() -> Vector3:
	return Vector3(-sin(rotation.y), 0, -cos(rotation.y))


## Aparece ao lado do herói, com um brilho.
func chega() -> void:
	var p: Vector3 = _lado(1.3, 0.5)
	var c: float = _piso(p + Vector3(0, 1.2, 0), 3.0)
	if ave():
		p.y += 1.5
	elif c == -INF:
		p = alvo.global_position
	else:
		p.y = c
	global_position = p
	rotation.y = alvo.boneco.rotation.y
	_vel = Vector3.ZERO
	_trilha = [alvo.global_position]
	_lugar = p
	_longe = 0.0
	estado = "segue"
	presa = null
	_sumido = false
	visible = true
	Efeito.faisca(jogo, p + Vector3(0, 0.5, 0), DADOS[classe]["cor"], 16)


func _some() -> void:
	if not _sumido:
		_sumido = true
		visible = false
		Efeito.faisca(jogo, global_position + Vector3(0, 0.5, 0), DADOS[classe]["cor"], 16)


func _lado(x: float, z: float) -> Vector3:
	var f: Vector3 = alvo.frente()
	return alvo.global_position + Vector3(f.z, 0, -f.x) * x - f * z # lado esquerdo: o Tico voa do outro


## Altura do chão embaixo de p, ou -INF se não houver.
func _piso(p: Vector3, fundo: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(p, p - Vector3(0, fundo, 0), CHAO)
	var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	return -INF if r.is_empty() else float((r["position"] as Vector3).y)


func _livre(a: Vector3, b: Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, CHAO)).is_empty()


func _physics_process(dt: float) -> void:
	_t += dt
	if alvo == null: # no menu, só respira; as aves ficam no ar
		voa = 1.0 if ave() else 0.0
		_posa(dt)
		return
	if jogo.estado == "cena":
		visible = false
		return
	if not visible and not _sumido: # a cena de cinema acabou
		chega()
	espera = maxf(0.0, espera - dt)
	_boca = maxf(0.0, _boca - dt)
	_parado = _parado + dt if Vector2(alvo.velocity.x, alvo.velocity.z).length() < 0.4 and alvo.is_on_floor() and alvo.montaria == null else 0.0
	if alvo.is_on_floor() and (_trilha.is_empty() or _trilha[-1].distance_to(alvo.global_position) > 0.4):
		_trilha.append(alvo.global_position)
		if _trilha.size() > 60:
			_trilha.remove_at(0)
	if _sumido:
		if alvo.is_on_floor() and alvo.vida > 0:
			chega()
		return
	if estado == "segue":
		_procura()
	match estado:
		"ataca": _ataca(dt)
		_: _segue(dt)
	_posa(dt)


func _procura() -> void:
	if quieto or espera > 0.0 or jogo.estado != "jogo" or alvo.vida <= 0:
		return
	var s: Sombra = jogo.mais_perto(alvo.global_position, float(DADOS[classe]["alcance"]))
	espera = 0.3
	if s == null or not s.alerta() or (s.nome_chefe != "" and not s.aberto()): # chefão: só quando está tonto
		return
	var p: Vector3 = Tiro.peito(s)
	if not _livre(global_position + Vector3(0, 0.7, 0), p):
		return
	if not ave(): # o leão precisa de chão no caminho
		var a: Vector3 = global_position
		if absf(s.global_position.y - a.y) > 1.6:
			return
		for k in 3:
			var m: Vector3 = a.lerp(s.global_position, 0.25 + 0.25 * k)
			if _piso(m + Vector3(0, 1.2, 0), 2.8) == -INF:
				return
	presa = s
	estado = "ataca"
	_acao = 0.0
	_de = global_position
	_boca = 0.7
	Som.toca(bicho, -5.0, randf_range(0.95, 1.06))


func _ataca(dt: float) -> void:
	_acao += dt
	if not is_instance_valid(presa) or not presa.viva() or _acao > 2.6 or jogo.estado != "jogo":
		_larga()
		return
	var p: Vector3 = Tiro.peito(presa)
	var plano := Vector3(p.x - global_position.x, 0, p.z - global_position.z)
	_vira(plano, dt, 12.0)
	if bicho == "leao":
		var perto: float = 0.9 + 0.5 * presa.tamanho
		var antes: Vector3 = global_position
		if plano.length() > perto:
			global_position += plano.normalized() * minf(11.5 * dt, plano.length() - perto + 0.05)
		var c: float = _piso(global_position + Vector3(0, 1.2, 0), 2.8)
		if c == -INF:
			global_position = antes
			_larga()
			return
		_vel = (global_position - antes) / dt
		var salto: float = clampf(1.0 - (plano.length() - perto) / 3.2, 0.0, 1.0) # os últimos metros são um bote
		global_position.y = c + sin(salto * PI) * 1.0
		if plano.length() <= perto + 0.1:
			global_position.y = c
			_acerta(2, plano.normalized() * 7.0)
	elif bicho == "aguia":
		var sobe: Vector3 = _de + Vector3(0, 2.4, 0) + plano.normalized() * 0.6
		var ponto: Vector3 = sobe if _acao < 0.38 else p + Vector3(0, 0.2, 0)
		var d: Vector3 = ponto - global_position
		_vel = d.normalized() * minf((9.0 if _acao < 0.38 else 21.0) * minf(1.0, 0.4 + _acao * 2.0), d.length() / dt)
		global_position += _vel * dt
		if _acao >= 0.38 and d.length() < 0.7 + 0.4 * presa.tamanho:
			_acerta(2, plano.normalized() * 5.0)
	else:
		var d: Vector3 = p + Vector3(0, 1.5, 0) - plano.normalized() * 1.9 - global_position
		_vel = d.normalized() * minf(10.0, d.length() * 5.0)
		global_position += _vel * dt
		if d.length() < 0.6 and _acao > 0.45:
			Efeito.estouro(jogo, p, 2.6)
			Som.toca("magia", -5.0, 1.25)
			for s in jogo.sombras.duplicate():
				if is_instance_valid(s) and s != presa and s.nome_chefe == "" and s.global_position.distance_to(presa.global_position) < 3.4:
					s.cega()
			var quem: Sombra = presa
			_acerta(1, plano.normalized() * 3.0)
			if is_instance_valid(quem) and quem.nome_chefe == "":
				quem.cega()


func _acerta(dano: int, empurra: Vector3) -> void:
	golpes += 1
	Efeito.faisca(jogo, Tiro.peito(presa), DADOS[classe]["cor"], 14)
	presa.apanha(alvo.forca(dano), empurra)
	_larga()


func _larga() -> void:
	estado = "volta"
	presa = null
	espera = float(DADOS[classe]["espera"])
	_acao = 0.0


func _segue(dt: float) -> void:
	var d_heroi: float = global_position.distance_to(alvo.global_position)
	if estado == "volta" and d_heroi < 4.0:
		estado = "segue"
	if d_heroi > (22.0 if ave() else 17.0):
		_some()
		return
	if ave():
		_segue_voando(dt)
	else:
		_segue_correndo(dt)


func _segue_voando(dt: float) -> void:
	var pousa: bool = _parado > 1.6 and estado == "segue"
	var p: Vector3
	if pousa:
		p = _lugar
		if voa > 0.9 and _conta % 12 == 0:
			p = _lado(1.15, 0.15)
			var c: float = _piso(p + Vector3(0, 1.0, 0), 1.8)
			_lugar = Vector3(p.x, c, p.z) if c != -INF and _livre(alvo.global_position + Vector3(0, 0.8, 0), p + Vector3(0, 0.8, 0)) else Vector3.INF
			p = _lugar
		pousa = p != Vector3.INF
	_conta += 1
	if not pousa:
		p = _lado(1.25, 0.35) + Vector3(0, 1.55 + sin(_t * 1.7) * 0.14, 0)
	var d: Vector3 = p - global_position
	var alto: float = d.length()
	var quer: Vector3 = d.normalized() * minf(alto * 4.2, 15.0)
	_vel = _vel.lerp(quer, 1.0 - exp(-9.0 * dt))
	global_position += _vel * dt
	if pousa and alto < 0.12:
		global_position = global_position.lerp(p, 1.0 - exp(-14.0 * dt))
		_vel = Vector3.ZERO
		voa = maxf(0.0, voa - dt * 4.0)
	else:
		voa = minf(1.0, voa + dt * 5.0)
	var olha: Vector3 = Vector3(_vel.x, 0, _vel.z)
	_vira(olha if olha.length() > 1.4 else alvo.frente(), dt, 7.0)


func _segue_correndo(dt: float) -> void:
	voa = 0.0
	_conta += 1
	if _conta % 5 == 0: # o melhor lugar é ao lado; se ali não tem chão ou tem parede, vai por onde o herói passou
		var p: Vector3 = _lado(1.45, 0.55)
		var c: float = _piso(p + Vector3(0, 1.2, 0), 2.6)
		if alvo.is_on_floor() and c != -INF and absf(c - alvo.global_position.y) < 0.9 and _livre(alvo.global_position + Vector3(0, 0.7, 0), p + Vector3(0, 0.7, 0)) \
				and global_position.distance_to(alvo.global_position) < 4.5 and _livre(global_position + Vector3(0, 0.7, 0), p + Vector3(0, 0.7, 0)):
			_lugar = Vector3(p.x, c, p.z)
			while _trilha.size() > 4:
				_trilha.remove_at(0)
		elif not _trilha.is_empty():
			var k: int = 0 # ponto da trilha mais perto dele; segue para o próximo
			for i in _trilha.size():
				if _trilha[i].distance_to(global_position) < _trilha[k].distance_to(global_position):
					k = i
			_lugar = _trilha[mini(k + 2, _trilha.size() - 1)]
			if _lugar.distance_to(alvo.global_position) < 1.5: # não fica em cima do herói
				_lugar = global_position
	var d := Vector3(_lugar.x - global_position.x, 0, _lugar.z - global_position.z)
	var quer: float = clampf(d.length() * 3.6, 0.0, 14.0)
	if d.length() < 0.22 or (_parado > 0.4 and d.length() < 0.7):
		quer = 0.0
	_vel = _vel.lerp(d.normalized() * quer, 1.0 - exp(-10.0 * dt))
	global_position += Vector3(_vel.x, 0, _vel.z) * dt
	var chao: float = _piso(global_position + Vector3(0, 1.3, 0), 4.0)
	if chao == -INF: # caiu num buraco: volta brilhando
		_longe += dt * 4.0
	else:
		global_position.y = lerpf(global_position.y, chao, 1.0 - exp(-16.0 * dt))
	_longe = _longe + dt if global_position.distance_to(alvo.global_position) > 6.5 else maxf(0.0, _longe - dt)
	if _longe > 1.4 or absf(global_position.y - alvo.global_position.y) > 4.0:
		_longe = 0.0
		_some()
		return
	if _vel.length() > 0.5:
		_vira(_vel, dt, 9.0)
	elif _parado > 0.6:
		_vira(alvo.frente(), dt, 3.0)
	_sentado = move_toward(_sentado, 1.0 if _parado > 4.0 and _vel.length() < 0.3 else 0.0, dt * (1.4 if _parado > 4.0 else 4.0))


func _vira(d: Vector3, dt: float, k: float) -> void:
	if d.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-k * dt))


func _gira(osso: String, x: float, y: float = 0.0, z: float = 0.0) -> void:
	_esq.set_bone_pose_rotation(_o[osso], Quaternion.from_euler(Vector3(x, y, z)))


func _posa(dt: float) -> void:
	if ave():
		_posa_ave(dt)
	else:
		_posa_leao(dt)


## Para onde a cabeça olha: um inimigo, o herói ou em volta.
func _olhar() -> float:
	if alvo != null and presa == null and _parado > 1.0:
		var d: Vector3 = alvo.global_position - global_position
		if fmod(_t, 9.0) < 4.0:
			return clampf(wrapf(atan2(-d.x, -d.z) - rotation.y, -PI, PI), -0.9, 0.9)
	return sin(_t * 0.6) * 0.35


func _posa_leao(dt: float) -> void:
	var v: float = Vector2(_vel.x, _vel.z).length()
	var anda: float = clampf(v / 2.0, 0.0, 1.0)
	var corre: float = smoothstep(3.5, 7.0, v)
	_fase += dt * (2.2 + v * 1.55) * anda
	var bote: float = clampf((global_position.y - _de.y) * 1.2, 0.0, 1.0) if estado == "ataca" else 0.0
	var s: float = _sentado * _sentado * (3.0 - 2.0 * _sentado)
	var amp: float = lerpf(0.42, 0.72, corre) * anda * (1.0 - bote)
	# passo: diagonais; corrida: as da frente juntas e as de trás juntas
	var f: Array[float] = [_fase, _fase + lerpf(PI, 0.55, corre), _fase + lerpf(PI, PI * 0.95, corre), _fase + lerpf(0.0, PI * 0.95 + 0.5, corre)]
	for i in 2:
		var l: String = "ED"[i]
		var p: float = sin(f[i])
		var sobe: float = maxf(0.0, cos(f[i])) * anda * (1.0 - bote)
		_gira("braco" + l, p * amp - sobe * 0.15 + bote * 1.25 - s * 0.62)
		_gira("ante" + l, -sobe * 1.1 - bote * 0.35 + s * 0.14)
		_gira("pata" + l, sobe * 0.8 - bote * 0.4 - s * 0.06)
		p = sin(f[i + 2])
		sobe = maxf(0.0, cos(f[i + 2])) * anda * (1.0 - bote)
		_gira("coxa" + l, p * amp + sobe * 0.35 - bote * 0.8 + s * 0.4, 0.0, (-1.0 if i == 0 else 1.0) * s * 0.2)
		_gira("canela" + l, -sobe * 0.8 + bote * 0.3 - s * 1.08)
		_gira("jarrete" + l, sobe * 0.75 + bote * 0.4 + s * 1.17)
		_gira("pe" + l, -sobe * 0.3 - s * 1.11)
	var onda: float = sin(_fase * (1.0 if corre > 0.5 else 2.0))
	_corpo.position.y = absf(onda) * 0.05 * anda + sin(_t * 2.0) * 0.004
	var incl: float = onda * 0.07 * corre + bote * 0.35
	_esq.set_bone_pose_position(_o["quadril"], Vector3(0, 0.80 - s * 0.385, 0.42 - s * 0.04))
	_gira("quadril", incl + s * 0.62)
	_gira("meio", -onda * 0.13 * corre - s * 0.05)
	_gira("peito", -onda * 0.06 * corre - incl * 0.4 + sin(_t * 2.0) * 0.012 + s * 0.05)
	var ruge: float = clampf(_boca * 3.0, 0.0, 1.0)
	var y: float = _olhar() * (1.0 - anda * 0.8)
	_gira("pescoco", -incl * 0.3 - 0.12 * corre + ruge * 0.18 - s * 0.3, y * 0.4)
	_gira("cabeca", -0.05 * onda * anda + ruge * 0.2 - s * 0.28 + sin(_t * 1.1) * 0.03, y * 0.6, sin(_t * 0.7) * 0.05)
	_gira("queixo", -ruge * 0.55 - (0.13 + 0.05 * sin(_t * 9.0)) * corre)
	_gira("rabo1", 0.2 * corre + sin(_t * 1.6) * 0.06 - s * 0.95, sin(_t * 1.9) * 0.28)
	_gira("rabo2", 0.35 * corre + 0.12 - s * 0.8, sin(_t * 1.9 - 0.8) * 0.35)
	_gira("rabo3", 0.45 + 0.2 * corre - s * 0.4, sin(_t * 1.9 - 1.6) * 0.45)


func _posa_ave(dt: float) -> void:
	var v: float = Vector2(_vel.x, _vel.z).length()
	var mergulha: float = 1.0 if estado == "ataca" and bicho == "aguia" and _acao > 0.38 else 0.0
	var ar: float = smoothstep(0.0, 1.0, voa)
	var rapido: float = smoothstep(1.5, 6.0, v)
	var plana: float = rapido * smoothstep(0.2, 0.8, sin(_t * 0.9)) * (1.0 if estado != "ataca" else 0.0) # de vez em quando só plana
	_fase += dt * (13.0 if bicho == "coruja" else 11.0) * lerpf(1.0, 0.82, rapido)
	var bate: float = sin(_fase) * lerpf(0.75, 0.55, rapido) * (1.0 - plana * 0.92) * (1.0 - mergulha)
	var tomba: float = -lerpf(0.62, 1.32, rapido) * ar * (1.0 - mergulha * 0.55)
	var meio: float = 0.23 if bicho == "coruja" else 0.33
	_corpo.position.y = -cos(_fase) * 0.035 * ar * (1.0 - plana) + (0.0 if ar > 0.0 else sin(_t * 2.0) * 0.004)
	_esq.set_bone_pose_position(_o["corpo"], Vector3(0, meio, 0))
	_gira("corpo", tomba, 0.0, 0.0)
	var aberta: Vector3 = Vector3.ONE * lerpf(0.02, 1.0, smoothstep(0.1, 0.7, ar))
	for i in 2:
		var l: String = "ED"[i]
		var lado: float = -1.0 if i == 0 else 1.0
		_gira("asa" + l, 0.0, -lado * (bate + 0.12 + mergulha * 0.5), -lado * mergulha * 0.75)
		_gira("ponta" + l, 0.0, -lado * (sin(_fase - 0.9) * lerpf(0.6, 0.42, rapido) * (1.0 - plana) * (1.0 - mergulha) - 0.05), -lado * mergulha * 0.6)
		_esq.set_bone_pose_scale(_o["asa" + l], aberta)
	_esq.set_bone_pose_scale(_o["fechada"], Vector3.ONE * lerpf(1.0, 0.02, smoothstep(0.1, 0.5, ar)))
	_gira("pes", lerpf(0.0, 1.0, ar) - mergulha * 2.0)
	_gira("rabo", -0.25 * ar + sin(_t * 1.3) * 0.05 + mergulha * 0.2)
	var y: float = _olhar() * (1.0 - ar) * (1.7 if bicho == "coruja" else 1.0) # coruja vira a cabeça toda
	var torto: float = smoothstep(0.55, 0.8, sin(_t * 0.8 + 1.0)) * 0.45 * (1.0 - ar)
	_gira("cabeca", -tomba * 0.86 + sin(_t * 1.4) * 0.03, y, torto)
	_gira("bico", -clampf(_boca * 3.0, 0.0, 1.0) * 0.4)
