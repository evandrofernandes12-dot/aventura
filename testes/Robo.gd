extends Node
## Jogador-robô: joga do começo ao fim usando só os mesmos comandos do jogador.
## Uso: godot --headless --fixed-fps 60 -- robo=1 ir=vila heroi=nara   (sai com 0 se terminou, 1 se falhou)

var j: Jogo
static var t: float = 0.0 # continuam valendo depois do portal
var _rota: int = 0
var _pausa: float = 0.0
var _falou: float = 0.0
var _preso: float = 0.0
var _ant := Vector3.ZERO
static var _tempo_real: int = Time.get_ticks_msec()
static var _fez: Dictionary = {}
var _golpe: float = 0.0
static var _mortes: int = 0
var _passo: int = -1
var _passo_t: float = 0.0
var _golpes: int = 0
var _vida_ant: int = 0
var _luta_t: float = 0.0
var _vivo: bool = true
var _livre_t: float = 0.0
var _afasta: bool = false
var _desvio: float = 0.0 # contornando uma árvore
var _lado: float = 1.0
var _marca := Vector3.ZERO
var _voltas: int = 0
var _parado: float = 0.0


func _ready() -> void:
	j = get_parent() as Jogo
	Controle.robo = true
	seed(int(j.arg("robo")))


func _quem(p: Vector3) -> String:
	var s: Sombra = j.mais_perto(p, 14.0)
	return "ninguém" if s == null else "%d %s %s vida %d" % [s.indice, s.estado, s.global_position.snapped(Vector3.ONE * 0.1), s.vida]


func _erro(m: String) -> void:
	print("ROBO FALHOU: ", m, " | fase ", j.fase, " tempo ", snappedf(t, 0.1), " pos ", j.heroi.global_position)
	get_tree().quit(1)
	set_physics_process(false)


func _anda(p: Vector3) -> float:
	var d: Vector3 = p - j.heroi.global_position
	d.y = 0
	var v: Vector3 = d.normalized().rotated(Vector3.UP, -j.camera.giro + (_lado * (2.3 if _voltas % 2 == 0 else 1.5) if _desvio > 0.0 else 0.0))
	Controle.mover_toque = Vector2(v.x, v.z)
	return d.length()


func _clica(a: String) -> void:
	if a == "atacar" and j.arg("semgolpe") == "" and j.heroi.tem_golpe() and j.heroi.is_on_floor() and j.mais_perto(j.heroi.global_position, 9.0) != null:
		a = "golpe"
	_fez[a] = int(_fez.get(a, 0)) + 1
	Controle.aperta(a)
	if a != "escudo":
		Controle.solta(a)


## Segue o caminho de terra até perto de `z`.
func _segue(z: float) -> void:
	var c: Array[Vector2] = Mundo.CAMINHO
	var h: Vector3 = j.heroi.global_position
	var alvo: Vector2 = c[c.size() - 1]
	for p in c:
		if p.y < h.z - 1.5:
			alvo = p
			break
	if h.z > 34.0 and h.z < 42.0: # contorna a torre do relógio
		alvo = Vector2(4.2, 33.5)
	if z > -900.0 and alvo.y < z:
		alvo.y = z
	_anda(Vector3(alvo.x, 0, alvo.y))


func _physics_process(dt: float) -> void:
	if j.heroi == null:
		if j.arg("ir") == "menu" and is_instance_valid(j.menu) and not _fez.has("continuar"): # botão Continuar
			_fez["continuar"] = 1
			j.menu.jogar.emit(true)
		return
	t += dt
	_pausa -= dt
	var h: Heroi = j.heroi
	if j.arg("em") != "" and not _fez.has("em") and t > 0.5: # começa num ponto escolhido: em=x,y,z
		_fez["em"] = 1
		var e: PackedStringArray = j.arg("em").split(",")
		h.global_position = Vector3(float(e[0]), float(e[1]), float(e[2]))
	var p: Vector3 = h.global_position
	if not is_finite(p.x + p.y + p.z) or p.y < (Mundo.altura(p.x, p.z) - 2.0 if Mundo.regiao < 4 else -14.0) or p.y > 60.0:
		return _erro("herói fora do mundo")
	if j.arg("conta") != "" and fmod(t, 5.0) < dt:
		print("ROBO ", snappedf(t, 1), " fase ", j.fase, " pos ", p.snapped(Vector3.ONE * 0.1), " ", h.acao, " vida ", h.vida, " ", j.estado, " núcleos ", j.nucleos, " selos ", j.selos, " etapa ", j.jornada.etapa, " meta ", j.meta().snapped(Vector3.ONE * 0.1), " perto ", _quem(p), " chefe ", (str(j.chefe.vida) + " " + j.chefe.estado) if is_instance_valid(j.chefe) else "-")
	if t > 5400.0: # o jogo inteiro, com a travessia e o mar
		return _erro("demorou demais")
	var passo: int = j.fase * 1000000 + j.jornada.etapa * 100000 + j.cacos * 10000 + j.jornada.pegas * 100 + (j.jornada.trav.etapa * 53 + j.jornada.trav.faltam() * 17 if j.jornada.trav != null else 0) + j.sombras.filter(func(x: Variant) -> bool: return is_instance_valid(x)).size()
	if j.abismo != null:
		passo += j.abismo.etapa * 7919 + j.abismo._ligados * 577 + j.abismo.vivos() * 31
		if is_instance_valid(j.chefe):
			passo += j.chefe.vida
	if passo != _passo:
		_passo = passo
		_passo_t = t
	elif t - _passo_t > 400.0: # nada muda há muito tempo: diz o que estava acontecendo
		print("ROBO TRAVOU ação ", h.acao, " chão ", h.is_on_floor(), " livre ", h.livre, " estado ", j.estado, " etapa ", j.jornada.etapa, " fôlego ", h.folego, " meta ", j.meta(), " perto ", _quem(p), " anda ", Controle.mover_toque, " capitão ", (j.jornada.capitao.estado + str(j.jornada.capitao.global_position)) if is_instance_valid(j.jornada.capitao) else "-", " chefe ", (j.chefe.estado + str(j.chefe.global_position)) if is_instance_valid(j.chefe) else "-")
		if t - _passo_t > 401.0:
			return _erro("parou de avançar")
	if h.vida <= 0 and _vivo:
		_mortes += 1
		print("ROBO caiu na fase ", j.fase, " etapa ", j.jornada.etapa, " t ", int(t), " com ", _quem(p))
		if _mortes > int(j.arg("quedas") if j.arg("quedas") != "" else "14"):
			return _erro("morreu vezes demais")
	_vivo = h.vida > 0
	if h.vida < _vida_ant:
		_golpes += 1
	_vida_ant = h.vida
	if is_instance_valid(j.chefe) and j.chefe.alerta():
		_luta_t += dt
	if j.arg("ate") == "chefe" and (not is_instance_valid(j.chefe) or not j.chefe.viva()): # só mede a luta
		print("ROBO MEDIU ", j.arg("ir"), " dif ", j.arg("dif"), " ", h.quem, ": luta ", int(_luta_t), " s, levou ", _golpes, " golpes, quedas ", _mortes)
		get_tree().quit(0)
		set_physics_process(false)
		return
	Controle.mover_toque = Vector2.ZERO
	Controle.solta("escudo")
	if h.acao != "voa" and h.is_on_floor():
		Controle.solta("pular")
	if j.estado == "conversa":
		_falou += dt
		if fmod(_falou, 0.3) < dt:
			j.hud.avanca()
		return
	if j.estado == "forja":
		if _pausa <= 0.0 and j.forja != null:
			_pausa = 0.5
			for i in 3:
				j.forja.melhora(i)
			j.forja.fecha()
		return
	if not h.livre or not _vivo:
		return
	if Melhoria.pode_algo() and j.pode_forja() and _pausa <= 0.0:
		_clica("forja")
		_pausa = 0.6
		return
	# preso? tenta pular
	if p.distance_to(_ant) < 0.02 and _pausa <= 0.0 and h.acao == "":
		_preso += dt
		if _preso > 1.0:
			_clica("pular")
			_preso = 0.0
	else:
		_preso = 0.0
	_ant = p
	_desvio -= dt
	if p.distance_to(_marca) > 5.0:
		_voltas = 0
	if p.distance_to(_marca) > 5.0 or _desvio > 0.0:
		_marca = p if _desvio <= 0.0 else _marca
		_parado = 0.0
	elif j.mais_perto(p, 9.0) == null and j.jornada.etapa in [Jornada.CHEFE, Jornada.COLETA, Jornada.VOLTA]:
		_parado += dt
		if _parado > 3.0:
			_parado = 0.0
			_voltas += 1
			_desvio = 0.7 * (1 + _voltas % 5)
			_lado = -_lado
	if j.abismo != null:
		return _mar(dt)
	if (j.arg("ir").begins_with("mar") or j.arg("ir").begins_with("porto") or j.arg("ir") == "kraken") and Mundo.regiao == 5: # o teste do mar acaba quando chega na torre
		if int(Save.le("mar", 0)) != Abismo.FEITO or not Save.le("mar_feito", false):
			return _erro("o mar não foi salvo")
		print("ROBO TERMINOU o mar com ", h.quem, " em ", snappedf(t, 0.1), " s de jogo (", Time.get_ticks_msec() - _tempo_real, " ms), quedas ", _mortes, ", golpes ", _golpes, ", usou ", _fez)
		set_physics_process(false)
		get_tree().quit(0)
		return
	if _foge_do_chao():
		return
	if j.jornada.objetivo() != "":
		return _jornada(dt)
	var f: int = j.fase
	if f < Jogo.FIM_JOGO: # voltou sem querer pelo portal: atravessa a época de novo até o portal seguinte
		f = mini(f, [Jogo.FIM_JOGO, Jogo.FIM, Jogo.FIM_VALE, Jogo.FIM_DESERTO, Jogo.FIM_FUTURO, Jogo.FIM_JOGO, Jogo.FIM_JOGO, Jogo.FIM_JOGO][Mundo.regiao])
	match f:
		Jogo.CONHECER:
			var o: Vector3 = j.aldeoes[0].position
			if _anda(o) < 2.4:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("falar")
					_pausa = 0.5
		Jogo.CACAR:
			_luta(dt)
		Jogo.FECHAR:
			if p.z > -60.0:
				_segue(-999.0)
			elif _anda(Vector3(Mundo.CIRCULO.x, 0, Mundo.CIRCULO.y)) < 3.0:
				Controle.mover_toque = Vector2.ZERO
				if h.is_on_floor() and _pausa <= 0.0 and h.acao == "":
					_clica("pular")
					_pausa = 1.4
				elif not h.is_on_floor() and h.velocity.y < 1.5 and h.acao == "":
					_clica("atacar")
		Jogo.LIVRE:
			_livre_t += dt
			if j.mundo.fenda_chao != null or _livre_t > 15.0:
				return _erro("fim da parte 1 incompleto")
			if j.mundo.portal("norte") != null and _livre_t > 0.5:
				_anda(j.mundo.portal("norte").position)
		Jogo.CHEGAR, Jogo.CHEGAR_VALE:
			if _anda(j.aldeoes[0].position) < 2.4:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("falar")
					_pausa = 0.5
		Jogo.RUNAS:
			_busca_runa()
		Jogo.GIGANTE:
			_gigante()
		Jogo.FIM:
			_livre_t += dt
			if _livre_t > 20.0:
				return _erro("portal do Vale não abriu")
			var pv: Node3D = j.mundo.portal("vale")
			if pv != null:
				if h.global_position.z > -30.0 and Mundo.regiao == 1: # jogador antigo: volta da aldeia até a arena
					_livre_t = 0.0
				if h.global_position.z > Mundo.riacho(0) - 9.5:
					_gigante()
				else:
					_anda(pv.position)
		Jogo.OVOS:
			var s: Sombra = j.mais_perto(p, 9.0)
			if h.global_position.z > 17.0 and j.cacos < 3:
				_segue(-999.0)
			elif s != null and h.global_position.z < 16.0:
				_luta(dt)
			else:
				_anda(j.meta())
		Jogo.MURO:
			if h.montaria == null:
				if _anda(j.trovoada.global_position) < 3.2 and _pausa <= 0.0:
					Controle.mover_toque = Vector2.ZERO
					_fez["montar"] = 1
					_clica("falar")
					_pausa = 0.5
			else:
				_segue(-999.0)
				if p.z < Vale.MURO_Z + 9.0 and _pausa <= 0.0:
					_clica("atacar")
					_pausa = 1.5
		Jogo.REX:
			if h.montaria != null:
				_clica("pular")
			else:
				_rex()
		Jogo.FIM_VALE:
			_livre_t += dt
			var pd: Node3D = j.mundo.portal("deserto")
			if _livre_t > 25.0:
				return _erro("portal do deserto não abriu")
			if pd != null:
				if p.z > -40.0: # jogador antigo: volta do acampamento até a arena
					_livre_t = 0.0
				if p.z > Mundo.riacho(p.x) - 6.0:
					_gigante()
				else:
					_anda(pd.position)
		Jogo.CHEGAR_DESERTO, Jogo.CHEGAR_FUTURO:
			if _anda(j.aldeoes[0].position) < 2.4:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("falar")
					_pausa = 0.5
		Jogo.ESPELHOS:
			_espelhos(dt)
		Jogo.TEMPLO:
			_avenida()
		Jogo.FIM_DESERTO:
			_livre_t += dt
			if _livre_t > 25.0:
				return _erro("portal do futuro não abriu")
			var pf: Node3D = j.mundo.portal("futuro")
			if pf != null:
				if p.z > -54.6: # jogador antigo: volta do oásis até a arena
					_livre_t = 0.0
					_avenida()
				else:
					_anda(pf.position)
		Jogo.NUCLEOS:
			_nucleos(dt)
		Jogo.GUARDIAO:
			_guardiao()
		Jogo.FIM_FUTURO:
			_livre_t += dt
			if _livre_t > 25.0:
				return _erro("portal da torre não abriu")
			var pt: Node3D = j.mundo.portal(j._rumo_mar()) if j.mundo.portal("torre") == null else j.mundo.portal("torre")
			if pt != null:
				if p.z > -52.0: # jogador antigo: volta da praça até a arena
					_livre_t = 0.0
					_guardiao()
				else:
					_anda(pt.position)
		Jogo.SELOS:
			_selos(dt)
		Jogo.RAINHA:
			_rainha()
		Jogo.FIM_JOGO:
			_livre_t += dt
			if Mundo.regiao == 5:
				if _livre_t > 30.0:
					_erro("não voltou para a vila")
				return
			if j.hud.objetivo != "" or j.aldeoes.size() != 8 or not Mundo.salvo:
				return _erro("fim incompleto")
			if not _fez.has("aurora") and _livre_t < 20.0:
				if _anda(j.aldeoes[3].position) < 2.4: # conversa com a Aurora
					Controle.mover_toque = Vector2.ZERO
					if _pausa <= 0.0 and h.is_on_floor():
						_fez["aurora"] = 1
						_clica("falar")
						_livre_t = 0.0
			elif _livre_t > 1.0:
				_fim()


## Sai de cima dos círculos vermelhos e pula as ondas de choque. Devolve true se cuidou deste quadro.
func _foge_do_chao() -> bool:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	if not h.is_on_floor():
		return false
	for n in j.get_children():
		if n is Onda and n.visible:
			var o: float = Vector2(p.x - n.global_position.x, p.z - n.global_position.z).length() - (n as Onda).raio
			if o > 0.0 and o < 2.0 and h.acao == "":
				_clica("pular")
				return true
		elif n is Grito and h.acao in ["", "magia"] and _pausa <= 0.0:
			var g := n as Grito
			var q: Vector3 = p - g.global_position
			q.y = 0.0
			var falta: float = q.dot(g._rumo)
			if falta > 0.0 and falta < 3.2 and (q - g._rumo * falta).length() < 2.2:
				_anda(p + g._rumo.cross(Vector3.UP) * 3.0 * (1.0 if q.dot(g._rumo.cross(Vector3.UP)) > 0.0 else -1.0))
				_clica("rolar")
				_pausa = 0.35
				return true
		elif n is Perigo and n.visible and not (n as Perigo)._estourou:
			var q := n as Perigo
			var fora := Vector3(p.x - q.global_position.x, 0, p.z - q.global_position.z)
			if fora.length() < q.raio + 0.5:
				fora = fora.normalized() if fora.length() > 0.05 else Vector3.RIGHT
				if Mundo.altura(p.x + fora.x * 3.0, p.z + fora.z * 3.0) < p.y - 1.5:
					return false
				_anda(p + fora * 3.0)
				if q.t > q.tempo * 0.55 and _pausa <= 0.0 and h.acao in ["", "magia"]:
					_clica("rolar")
					_pausa = 0.5
				return true
	return false


## Etapas compridas de cada época (ver Jornada.gd).
func _jornada(dt: float) -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var g: Jornada = j.jornada
	var c: Vector2 = Chegada.arena()
	match g.etapa:
		Jornada.TRILHA, Jornada.CERCO:
			_fez["trilha"] = 1
			if g.trav.ligada():
				return _travessia(dt)
			if _salta_fosso():
				return
			if g._vivos() > 0 and j.mais_perto(p, 14.0) != null:
				return _luta(dt)
			if p.z > c.y + 6.0:
				_segue(-999.0)
			else:
				_anda(Vector3(c.x, 0, c.y))
		Jornada.SINOS:
			if _salta_fosso():
				return
			var s: Node3D = g.sino_certo()
			if p.z > Chegada.sinos().y + 7.0:
				_segue(-999.0)
			elif s != null:
				if _anda(s.position) < 1.9 and _pausa <= 0.0 and h.acao == "" and h.is_on_floor():
					_fez["sino"] = 1
					_clica("atacar")
					_pausa = 0.6
		Jornada.CHEFE, Jornada.VOLTA:
			if _salta_fosso():
				return
			var o: Vector3 = j.aldeoes[0].position
			if Mundo.regiao == 4 and _volta_praca():
				return
			if p.z > 60.0:
				_segue(-999.0)
			elif _anda(o) < 2.4:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("falar")
					_pausa = 0.5
		Jornada.COLETA:
			_fez["coleta"] = 1
			var m: Vector3 = g.meta()
			if j.mais_perto(p, 8.0) != null and h.acao != "voa":
				return _luta(dt)
			if Mundo.regiao != 4:
				_anda(m)
			elif m.z > 20.0:
				if not _volta_praca():
					_anda(m)
			elif _ilha() != 1 and p.z > 14.0:
				_viaja_ilha(1)
			elif absf(m.x) < 9.0:
				if _ilha() != 1:
					_viaja_ilha(1)
				else:
					_anda(m)
			elif _ilha() == 1 and Vector2(p.x, p.z - 4.0).length() < Mundo.ilhas()[1].z - 1.6:
				_anda(m)
			else:
				_voa_para(m, true)
		Jornada.CAPITAO:
			_capitao(dt)


## Das ilhas de trás de volta para a praça. Devolve true enquanto está no caminho.
func _volta_praca() -> bool:
	var p: Vector3 = j.heroi.global_position
	if p.z > 22.0:
		return false
	if _ilha() == 1 or absf(p.x) < 1.6:
		_anda(Vector3(0, 0, 11.0 if absf(p.x) > 1.4 else p.z + 4.0))
		if _ilha() != 1 and p.z < 10.0:
			_voa_para(Vector3(0, 1, 4), true)
	else:
		_viaja_ilha(1)
	return true


## Pula de pedra em pedra. Devolve true enquanto está no meio do salto.
func _salta_fosso() -> bool:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var alvos: Array[Vector3] = []
	if Mundo.regiao == 4:
		var pedras: Array = Mundo.ilhas().slice(9)
		pedras.sort_custom(func(a: Vector4, b: Vector4) -> bool: return a.y > b.y)
		for q: Vector4 in pedras:
			alvos.append(Vector3(q.x, q.w, q.y + (0.0 if q.z < 3.0 else q.z - 2.0)))
		alvos.append(Vector3(0, 1, 60.0))
		if p.z < 61.0 or (h.is_on_floor() and _ilha_grande(p)):
			return false
	else:
		var mais: float = Chegada.FOSSOS[1] - Chegada.FOSSOS[0] if p.z > 200.0 else 0.0
		if p.z > 119.4 + mais or p.z < 105.2 + mais:
			return false
		for i in 3:
			alvos.append(Chegada.pedra(i, mais))
		alvos.append(Vector3(Chegada.eixo(104.0 + mais), 0.5, 104.0 + mais))
	if h.is_on_floor():
		for a in alvos:
			if a.z < p.z - 1.0:
				_pedra = a
				break
		if _anda(_pedra) > 0.5 and h.acao == "" and _pausa <= 0.0 and Mundo.altura(p.x, p.z - 0.8) < -1.0:
			_clica("pular")
			_pausa = 0.35
	elif _anda(_pedra) < 0.35:
		Controle.mover_toque = Vector2.ZERO
	return true


## A travessia antes da trilha: emboscada, âncoras e Vigia.
func _travessia(dt: float) -> void:
	var v: Travessia = j.jornada.trav
	var p: Vector3 = j.heroi.global_position
	_fez["travessia"] = 1
	if _salta_fosso():
		return
	if v.etapa == Travessia.VIGIA and is_instance_valid(v.vigia) and p.distance_to(v.vigia.global_position) < 14.0:
		return _capitao(dt)
	if v.vivos() > 0 and j.mais_perto(p, 11.0) != null:
		return _luta(dt)
	var m: Vector3 = v.meta()
	if m == Vector3.INF:
		return
	if v.etapa == Travessia.ANCORAS and v.faltam() > 0:
		if p.z > m.z + 11.0:
			return _segue(-999.0)
		if _anda(m) < 2.1 and _pausa <= 0.0 and j.heroi.acao == "":
			_fez["ancora"] = 1
			_clica("atacar")
			_pausa = 0.4
	elif p.z > m.z + 6.0:
		_segue(-999.0)
	else:
		_anda(m)


var _pedra := Vector3(0, 0, 118) # para qual pedra está pulando


## No meio de uma ilha grande da trilha, longe da beirada da frente.
func _ilha_grande(p: Vector3) -> bool:
	for i in range(9, Mundo.ilhas().size()):
		var q: Vector4 = Mundo.ilhas()[i]
		if q.z > 5.0 and p.z > q.y - q.z + 2.2 and p.z < q.y + q.z:
			return true
	return false


func _capitao(dt: float) -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var k: Capitao = j.jornada.capitao if j.jornada.trav == null or not j.jornada.trav.ligada() else j.jornada.trav.vigia
	if k == null or not k.viva():
		return
	var d: float = p.distance_to(k.global_position)
	if Mundo.regiao == 4 and _ilha() != 1 and p.z < 60.0:
		_viaja_ilha(1)
		return
	if d > 14.0:
		if Mundo.regiao != 4 and p.z > 24.0:
			return _segue(-999.0)
		_anda(k.global_position)
		return
	_fez["capitao"] = 1
	if k._onda > 0.0 and h.is_on_floor():
		var o: float = Vector2(p.x - k._onda_c.x, p.z - k._onda_c.z).length() - k._onda
		if o > 0.0 and o < 2.0:
			_clica("pular")
			return
	if k.estado in ["carrega", "salto"]:
		_anda(p + (p - k.global_position))
		if k.estado == "salto" and k.t > 0.3 and d < 4.0 and _pausa <= 0.0 and h.is_on_floor():
			_clica("rolar")
			_pausa = 0.6
		return
	if k.aberto() and k._onda <= 0.0 or k.aberto() and d < k._onda:
		if d > 2.6:
			_anda(k.global_position)
		elif _pausa <= 0.0:
			_clica("atacar")
			_pausa = 0.2
		return
	_luta(dt)


## Em qual ilha grande o herói está pisando (-1 = nenhuma).
func _ilha() -> int:
	var p: Vector3 = j.heroi.global_position
	for i in 6:
		var q: Vector4 = Mundo.ilhas()[i]
		if Vector2(p.x - q.x, p.z - q.y).length() < q.z and p.y > q.w - 0.5:
			return i
	return -1


var _para: int = 1 # ilha para onde está indo


## Vai até a ilha `alvo` passando sempre pela ilha do meio. Devolve true quando chegou.
func _viaja_ilha(alvo: int) -> bool:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var aqui: int = _ilha()
	if p.z > 14.0 if Mundo.regiao == 4 else (aqui == 0 or (p.z > 22.5 and absf(p.x) < 4.0)):
		_segue(-999.0)
		return false
	if h.is_on_floor() and aqui >= 0:
		if aqui == alvo:
			return true
		_para = alvo if aqui == 1 else 1
	var q: Vector4 = Mundo.ilhas()[_para]
	var m := Vector3(q.x, q.w, q.y)
	var sai: bool = true
	if aqui >= 0:
		var a: Vector4 = Mundo.ilhas()[aqui]
		var certo: bool = Vector2(p.x - a.x, p.z - a.y).normalized().dot(Vector2(m.x - p.x, m.z - p.z).normalized()) > 0.3 # beirada do lado do destino
		sai = Vector2(p.x - a.x, p.z - a.y).length() > a.z - 1.6 and h.folego > 3.0 and certo
		if h.is_on_floor() and not sai:
			var d := Vector2(p.x - a.x, p.z - a.y)
			if d.length() < 4.5 and aqui != 1: # contorna o núcleo
				var lado: Vector2 = d.orthogonal().normalized()
				var rumo: Vector2 = Vector2(m.x - p.x, m.z - p.z).normalized()
				if d.normalized().dot(rumo) < 0.5:
					_anda(p + Vector3(lado.x, 0, lado.y) + Vector3(d.x, 0, d.y).normalized() * 0.6)
					return false
			if Vector2(p.x - a.x, p.z - a.y).length() > a.z - 1.7 and certo: # espera o fôlego na beirada
				return false
			_anda(m)
			return false
	_voa_para(m, sai)
	return false


func _nucleos(dt: float) -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var n: Node3D = j.amanha.proximo()
	if n == null:
		return
	var i: int = n.get_meta("i")
	var alvo: int = Futuro.NUCLEOS[i]
	if _ilha() != alvo:
		_viaja_ilha(alvo)
		return
	if j.amanha.guardas(i):
		if h.acao == "voa":
			_anda(n.position)
			return
		return _luta(dt)
	var d: float = Vector2(p.x - n.position.x, p.z - n.position.z).length()
	if d < Amanha.RAIO - 0.3:
		if j.perto_de == n and _pausa <= 0.0:
			_fez["ligar"] = 1
			_clica("falar")
			_pausa = 0.6
		return
	_anda(n.position)
	if h.is_on_floor() and d < 5.2 and _pausa <= 0.0:
		_clica("pular")
		_pausa = 0.8
	elif not h.is_on_floor() and h.acao == "" and h.velocity.y < 6.0 and d < 5.2:
		_fez["impulso"] = 1
		_clica("rolar")


func _guardiao() -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	if p.z > -52.0:
		if p.z < -35.0 and absf(p.x) < 1.9:
			_anda(Vector3(0, 0, p.z - 4.0))
		elif _ilha() == 4:
			var sx: float = 1.0 if p.x >= 0.0 else -1.0 # contorna o núcleo pelo lado em que já está
			_anda(Vector3(3.2 * sx, 0, -31) if p.z > -30.0 and absf(p.x) > 2.0 else Vector3(3.4 * sx, 0, -26) if p.z > -30.0 else Vector3(0, 0, -36))
		else:
			_viaja_ilha(4)
		return
	_contra(j.chefe as Guardiao)


## Selos da torre: voar, quebrar com o golpe no chão, iluminar com o escudo e atravessar com o Impulso.
func _selos(dt: float) -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var n: Node3D = j.subida.proximo()
	if n == null:
		return
	var i: int = n.get_meta("i")
	if _ilha() != i + 2:
		_viaja_ilha(i + 2)
		return
	if j.subida.guardas(i):
		if h.acao == "voa":
			_anda(n.position)
			return
		return _luta(dt)
	var d: float = _anda(n.position)
	match i:
		0:
			if d < 1.0:
				Controle.mover_toque *= 0.2
				if h.is_on_floor() and h.folego > 3.0:
					_fez["voar"] = 1
					Controle.aperta("pular")
				elif not h.is_on_floor() and h.acao == "" and h.velocity.y < 1.0:
					Controle.solta("pular")
					Controle.aperta("pular")
		1:
			if d < 3.6:
				Controle.mover_toque = Vector2.ZERO
				if h.is_on_floor() and _pausa <= 0.0 and h.acao == "":
					_clica("pular")
					_pausa = 1.4
				elif not h.is_on_floor() and h.velocity.y < 1.5 and h.acao == "":
					_clica("atacar")
		2:
			if d < 4.5 and _pausa <= 0.0:
				_fez["espelho"] = 1
				_clica("escudo")
				_pausa = 0.4
		3:
			if h.is_on_floor() and d < 5.2 and _pausa <= 0.0:
				_clica("pular")
				_pausa = 0.8
			elif not h.is_on_floor() and h.acao == "" and h.velocity.y < 6.0 and d < 5.2:
				_fez["impulso"] = 1
				_clica("rolar")


func _rainha() -> void:
	var p: Vector3 = j.heroi.global_position
	if p.z < -38.0 and p.y > 9.0:
		var r := j.chefe as Rainha
		if is_instance_valid(r) and r.estado == "dorme":
			_anda(r.casa)
			return
		return _contra(r)
	if absf(p.x) < 2.2 and p.z < 1.0:
		_anda(Vector3(0, 0, p.z - 4.0))
	elif _ilha() == 1:
		_anda(Vector3(0, 0, 0.0))
	else:
		_viaja_ilha(1)


func _contra(g: Guardiao) -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	for s in j.sombras: # a guarda da Rainha
		if is_instance_valid(s) and s != g and s.viva() and s.estado in ["arma", "bote"] and s.global_position.distance_to(p) < 4.0 and _pausa <= 0.0:
			_anda(p + (s.global_position - p).cross(Vector3.UP))
			_clica("rolar")
			_pausa = 0.5
			return
	if not is_instance_valid(g) or not g.viva():
		return
	var fora: Vector3 = p - g.global_position
	fora.y = 0
	var d: float = fora.length()
	if g._onda > 0.0 and h.is_on_floor():
		var o: float = Vector2(p.x - g._onda_c.x, p.z - g._onda_c.z).length() - g._onda
		if o > 0.0 and o < 2.2:
			_clica("pular")
			return
	for n in j.get_children():
		if n is Gelo and not (n as Gelo)._devolvida and (n as Gelo).global_position.distance_to(p) < 6.0 and h.acao == "":
			_clica("escudo")
			return
	match g.estado:
		"dorme", "espera":
			_anda(g.global_position)
		"tonta", "preso":
			if d > 2.9:
				_anda(g.global_position)
			elif _pausa <= 0.0:
				_clica("atacar")
				_pausa = 0.2
		"ponteiros":
			if d < 5.0:
				_anda(p + fora)
			elif d > 7.0:
				_anda(g.global_position)
			var meu: float = atan2(-fora.x, -fora.z)
			for i in g._n:
				var falta: float = angle_difference(g._ang + TAU * i / g._n, meu) * g._sentido # raio ainda vem vindo
				if falta > 0.0 and falta < 0.32 and h.is_on_floor() and g.t > 0.8:
					_clica("pular")
		"chuva":
			_anda(p + (fora.cross(Vector3.UP) if fmod(t, 6.0) < 3.0 else -fora.cross(Vector3.UP)) + (g.casa - p) * 0.5)
			if _pausa <= 0.0 and h.is_on_floor():
				_clica("rolar")
				_pausa = 0.75
		"cupula":
			_anda(g.global_position)
			if h.is_on_floor() and d < 5.3 and _pausa <= 0.0:
				_clica("pular")
				_pausa = 0.8
			elif not h.is_on_floor() and h.acao == "" and h.velocity.y < 6.0 and d < 5.3:
				_fez["impulso"] = 1
				_clica("rolar")
		"sobe":
			if d < 6.0:
				_anda(p + (fora if d > 0.1 else Vector3.RIGHT))
		_:
			if d < 5.5:
				_anda(p + fora)
			elif d > 9.0:
				_anda(g.global_position)


func _espelhos(dt: float) -> void:
	var p: Vector3 = j.heroi.global_position
	var e: Espelho = j.imperio.atual()
	if e == null:
		return
	if p.z > 17.0:
		return _segue(-999.0)
	if j.mais_perto(p, 9.0) != null:
		return _luta(dt)
	if _anda(e.position) < 2.9:
		Controle.mover_toque = Vector2.ZERO
		if _pausa <= 0.0 and j.perto_de == e:
			_fez["girar"] = 1
			_clica("falar")
			_pausa = 0.6


func _avenida() -> void:
	var p: Vector3 = j.heroi.global_position
	if p.z < -54.6:
		return _naja()
	if p.z > -31.0:
		return _segue(-999.0)
	for b in j.imperio.bolas:
		if p.z > b.position.z + 2.0 and p.z < b.position.z + 3.4:
			var rel: float = (b.position.x - p.x) * b.sentido # negativo: ainda vem vindo
			if b.visible and rel > -b.rapidez * 1.1 - 2.0 and rel < 2.4:
				return # espera a bola passar
	_anda(Vector3(0, 0, p.z - 4.0))


func _naja() -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var n: Naja = j.chefe as Naja
	if not is_instance_valid(n) or not n.viva():
		return
	var foge: Vector3 = p - n.global_position
	foge.y = 0
	var d: float = foge.length()
	var volta: Vector3 = foge.cross(Vector3.UP).normalized() * 3.0
	if Vector2(p.x, p.z).distance_to(Mundo.CIRCULO) > 11.0: # não encosta na beirada
		volta += (Vector3(Mundo.CIRCULO.x, 0, Mundo.CIRCULO.y) - p) * 0.4
	match n.estado:
		"dorme", "espera":
			_anda(n.global_position)
		"tonta":
			if d > 2.6:
				_anda(n.global_position)
			elif _pausa <= 0.0:
				_clica("atacar")
				_pausa = 0.2
		"nada", "aviso":
			_anda(p + volta)
			if n.estado == "aviso" and d < 4.0 and _pausa <= 0.0:
				_clica("rolar")
				_pausa = 0.7
		"bote":
			_anda(p + volta)
			if n.t > 0.42 and _pausa <= 0.0:
				_clica("rolar")
				_pausa = 0.7
		"mira", "cospe":
			_clica("escudo")
		"ergue":
			if d > 8.0:
				_anda(n.global_position)


func _busca_runa() -> void:
	var h: Heroi = j.heroi
	var m: Vector3 = j.meta()
	var s: Sombra = j.mais_perto(h.global_position, 8.0)
	if s != null and h.is_on_floor() and h.global_position.y < m.y - 3.0:
		_luta(0.0)
		return
	var d := Vector2(m.x - h.global_position.x, m.z - h.global_position.z).length()
	if h.global_position.z > 22.0:
		return _segue(-999.0)
	var baixo: bool = h.is_on_floor() and h.global_position.y < m.y - 2.5
	if baixo and d < 5.5:
		_afasta = true
	if _afasta and baixo and d < 7.0: # embaixo da ilha: sai para o lado do meio do campo antes de voar
		_anda(h.global_position + Vector3(-signf(m.x), 0, 0.35))
		return
	_afasta = false
	_voa_para(m, d < 10.0 and h.folego > 3.0)


func _voa_para(m: Vector3, sai: bool) -> void:
	var h: Heroi = j.heroi
	var d: float = _anda(m)
	if h.is_on_floor():
		if sai and h.acao == "":
			_fez["voar"] = 1
			Controle.aperta("pular")
		elif d < 9.0 and not sai:
			Controle.mover_toque = Vector2.ZERO
	elif h.acao == "" and h.velocity.y < 1.0 and h.folego > 0.3:
		if _ilha() >= 0 and h.global_position.y < Mundo.ilhas()[_ilha()].w + 0.6: # voltando de uma queda: pousa antes de tentar de novo
			Controle.mover_toque = Vector2.ZERO
			return
		Controle.solta("pular")
		Controle.aperta("pular")
	elif h.acao == "voa":
		if h.global_position.y < m.y + 0.4 and d > 4.2:
			Controle.mover_toque *= 0.1 # sobe antes de chegar na beirada
		if h.global_position.y > m.y + 0.9:
			Controle.solta("pular")
		elif not Controle.segurando("pular"):
			Controle.aperta("pular")


func _rex() -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	if p.z > Mundo.riacho(p.x) - 6.0:
		return _gigante()
	var r: Rex = j.chefe as Rex
	if not r.viva():
		return
	var d: float = p.distance_to(r.global_position)
	var foge: Vector3 = p - r.global_position
	for n in j.get_children():
		if n is Pedregulho and n.visible and n.global_position.distance_to(p) < 2.2 and _pausa <= 0.0:
			_anda(p + (p - n.global_position) + Vector3(0.1, 0, 0))
			_clica("rolar")
			_pausa = 0.5
			return
	match r.estado:
		"dorme", "espera":
			_anda(r.global_position)
		"tonta":
			if d > 3.2:
				_anda(r.global_position)
			elif _pausa <= 0.0:
				_clica("atacar")
				_pausa = 0.2
		"mira", "corre":
			_anda(p + foge.cross(Vector3.UP) * (1.0 if Vector2(p.x, p.z + 68.0).length() < 11.0 else -1.0))
			if r.estado == "corre" and d < 7.0 and _pausa <= 0.0:
				_clica("rolar")
				_pausa = 0.6
		"morde", "cauda":
			_anda(p + foge)
			if _pausa <= 0.0 and h.is_on_floor():
				_clica("rolar" if r.estado == "morde" else "pular")
				_pausa = 0.7
		_:
			if d > 9.0:
				_anda(r.global_position)
			elif d < 6.0:
				_anda(p + foge)


func _gigante() -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var beira: float = Mundo.riacho(p.x)
	if p.z > beira - 9.5:
		if p.z > beira + 9.8 or (not h.is_on_floor() and p.z > beira + 9.0 and h.acao == ""):
			if absf(p.x) > 3.0 or p.z > beira + 14.0:
				_segue(-999.0)
			else:
				_anda(Vector3(0, 0, beira + 8.0))
			return
		if h.is_on_floor():
			_fez["voar"] = 1
			Controle.aperta("pular")
		elif h.acao == "" and h.velocity.y < 1.0 and h.folego > 0.3:
			Controle.solta("pular")
			Controle.aperta("pular")
		_anda(Vector3(0, 0, -50 if Mundo.regiao == 1 else -58))
		return
	var g: Gigante = j.chefe as Gigante
	if g == null or not is_instance_valid(g) or not g.viva():
		return
	var d: float = p.distance_to(g.global_position)
	if g.estado == "dorme" or g.estado == "acorda":
		if d > 6.0:
			_anda(g.global_position)
		return
	if g._onda > 0.0 and h.is_on_floor(): # pula a onda
		var o: float = Vector2(p.x - g._onda_centro.x, p.z - g._onda_centro.z).length() - g._onda
		if o > 0.0 and o < 2.0:
			_clica("pular")
			return
	for n in j.get_children():
		if n is Gelo and (n as Gelo).global_position.distance_to(p) < 6.0 and h.acao == "":
			_clica("escudo")
			return
	if g.aberto():
		if d > 3.0:
			_anda(g.global_position)
		elif _pausa <= 0.0:
			_clica("atacar")
			_pausa = 0.2
	elif g.estado == "varre" and d < 5.5 and _pausa <= 0.0 and h.is_on_floor():
		_anda(p + (p - g.global_position))
		_clica("rolar")
		_pausa = 0.6
	elif d < 5.2:
		_anda(p + (p - g.global_position))
	elif d > 9.0:
		_anda(g.global_position)


# ------------------------------------------------------------------ fundo do mar

var _ar_baixo: bool = false
var _ref := Vector3.ZERO
var _barrado: float = 0.0


## Vai nadando: longe sobe por cima das pedras, perto desce.
func _nada(p: Vector3) -> float:
	var h: Vector3 = j.heroi.global_position
	var d: float = _anda(p)
	var alto: float = h.y - Mundo.altura(h.x, h.z)
	if d > 7.0 and alto < 4.2 or _barrado > 0.8 and d > 3.2 and alto < 9.0:
		Controle.aperta("pular")
		_fez["nadar"] = 1
	return d


## Porto: acha as peças da máscara, vence o Faroleiro e entra no portal.
func _cais(dt: float) -> void:
	var a: Cais = j.abismo as Cais
	var p: Vector3 = j.heroi.global_position
	for q: Array in a._bracos: # sai da faixa vermelha
		var b: Tentaculo = q[0]
		if b.modo == "arma" and b.t > 0.0 and b.longe(p) < 2.6 and Vector2(p.x - b.base.x, p.z - b.base.z).length() < 16.0:
			_anda(p + Vector3(0, 0, 5.0 if (p - b.base).z > 0.0 else -5.0))
			if b.t > b.aviso * 0.5 and _pausa <= 0.0 and j.heroi.acao == "":
				_clica("rolar")
				_pausa = 0.5
			return
	if a.etapa == Cais.PRONTO:
		_livre_t += dt
		if _livre_t > 40.0:
			return _erro("o portal da Fossa não abriu")
		if j.mundo.portal("mar") != null:
			if not j.heroi.boneco._topo.has_node("Mascara"):
				return _erro("sem máscara")
			_fez["mascara"] = 1
			_anda(j.mundo.portal("mar").position)
		return
	if is_instance_valid(a._capitao) and a._capitao.viva() and p.z < -181.0 and j.sombras.filter(func(s: Variant) -> bool: return is_instance_valid(s) and s.viva()).size() == 1:
		j.jornada.capitao = a._capitao
		return _capitao(dt)
	var s: Sombra = a.mais_perto()
	if s != null and s.global_position.distance_to(p) < 9.0:
		return _luta(dt)
	var n: Node3D = a.proximo()
	if n != null and not a._esperando and not a._perto_dele(n):
		if _anda(n.position) < 2.4:
			Controle.mover_toque = Vector2.ZERO
			if _pausa <= 0.0:
				_clica("falar")
				_fez["peca_" + Cais.PECA[a.etapa]] = 1
				_pausa = 0.5
		return
	if s != null:
		var z: float = p.z + clampf(s.global_position.z - p.z, -8.0, 8.0)
		_anda(s.global_position if absf(s.global_position.z - p.z) < 9.0 else Vector3(Porto.eixo(z), 0, z))


func _mar(dt: float) -> void:
	var a: Abismo = j.abismo
	if a is Cais:
		return _cais(dt)
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	_barrado += dt
	if Vector2(p.x - _ref.x, p.z - _ref.z).length() > 1.5:
		_ref = p
		_barrado = 0.0
	Controle.solta("pular")
	var k: Kraken = j.chefe as Kraken if is_instance_valid(j.chefe) and j.chefe is Kraken else null
	var bracos: Array = a._bracos.map(func(q: Array) -> Tentaculo: return q[0])
	if k != null:
		bracos.append_array(k.bracos)
	for b: Tentaculo in bracos: # foge da faixa vermelha; na varrida, sobe
		if b.modo == "arma" and b.t > 0.0 and b.longe(p) < 2.8 and Vector2(p.x - b.base.x, p.z - b.base.z).length() < 16.0:
			var lado: Vector3 = b.dir.cross(Vector3.UP)
			_anda(p + lado * (5.0 if (p - b.base).dot(lado) > 0.0 else -5.0))
			if b.t > b.aviso * 0.5 and _pausa <= 0.0 and h.acao in ["", "magia"]:
				_clica("rolar")
				_pausa = 0.5
			return
		if b.modo in ["deita", "varre"] and Vector2(p.x - b.base.x, p.z - b.base.z).length() < 18.0:
			Controle.aperta("pular")
			return
	if a.ar < 0.4 and (k == null or not k.alerta() or a.ar < 0.2):
		_ar_baixo = true
	if a.ar > 0.93:
		_ar_baixo = false
	var perto: Sombra = null
	for s in a._guardas:
		if is_instance_valid(s) and s.viva() and s.global_position.distance_to(p) < 9.0:
			perto = s
	if _ar_baixo and (perto == null or a.ar < 0.15):
		_fez["respirar"] = 1
		if _nada(a.respiro_perto(p)) < 1.6:
			Controle.mover_toque = Vector2.ZERO
		return
	if a.etapa == Abismo.FEITO:
		var pt: Node3D = j.mundo.portal("torre")
		_livre_t += dt
		if _livre_t > 40.0:
			return _erro("o portal do covil não abriu")
		if pt != null:
			_anda(pt.position)
		return
	if a.etapa == Abismo.KRAKEN:
		if k == null or k.estado in ["dorme", "nasce"]:
			_nada(Mundo.no_chao(Abissal.ARENA.x, Abissal.ARENA.y))
			return
		if k.estado == "suga":
			_anda(p + (p - k.boca()))
			if _pausa <= 0.0:
				_clica("rolar")
				_pausa = 0.6
			return
		if perto != null:
			return _luta(dt)
		if k.aberto():
			if h.tem_especial() and h.acao == "":
				_clica("especial")
				_fez["especial"] = 1
			elif _anda(k.global_position) < 2.6:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("atacar")
					_pausa = 0.2
			return
		for n in j.get_children():
			if n is Gelo and (n as Gelo).global_position.distance_to(p) < 6.0 and h.acao == "":
				_clica("escudo")
				return
		if Vector2(p.x, p.z).distance_to(Abissal.ARENA) > 4.0:
			_anda(Vector3(Abissal.ARENA.x, 0, Abissal.ARENA.y))
		return
	if perto != null:
		return _luta(dt)
	var n: Node3D = a.proximo()
	if n != null and not a._esperando and not a._perto_dele(n):
		if _nada(n.position) < 2.9:
			Controle.mover_toque = Vector2.ZERO
			if _pausa <= 0.0:
				_clica("falar")
				_fez["ligar_" + Abismo.COISA[a.etapa]] = 1
				_pausa = 0.5
		return
	var alvo: Sombra = a.mais_perto()
	if n != null and not a._esperando: # limpa em volta do que vai ligar
		for s in a._guardas:
			if is_instance_valid(s) and s.viva() and s.global_position.distance_to(n.position) < 15.0:
				alvo = s
	if alvo != null:
		_nada(alvo.global_position)
	else:
		_nada(a.inicio() + Vector3(0, 0, -20))


func _luta(_dt: float) -> void:
	var h: Heroi = j.heroi
	var s: Sombra = j.mais_perto(h.global_position, 999.0)
	if s == null:
		return
	var d: float = h.global_position.distance_to(s.global_position)
	if Mundo.regiao == 0 and h.global_position.z > 1.0:
		return _segue(-999.0)
	if d > 9.0:
		_anda(s.global_position)
		if _pausa <= 0.0:
			_pausa = 2.0
			_clica("rolar")
		return
	if h.tem_especial() and d < 6.0 and h.acao == "" and h.is_on_floor():
		_clica("especial")
		_fez["especial"] = 1
		return
	if h.de_longe() and d < 8.5 and _fez.has("espada%d" % s.indice) and s.estado not in ["arma", "bote", "tonta"] and h.global_position.y - s.global_position.y < 3.0:
		if h.acao == "" and _pausa <= 0.0:
			_clica("poder" if h.recarga <= 0.0 else "atacar")
			_pausa = 0.1
		return
	if h.recarga <= 0.0 and not _fez.has("espada%d" % s.indice): # começa cada luta com o poder
		if h.acao == "" and h.is_on_floor():
			_fez["espada%d" % s.indice] = 1
			_clica("poder")
		return
	if s.estado == "arma": # defende uma vez, rola na outra
		if int(s.t * 1000.0) >= 0 and s.indice % 2 == 0:
			_clica("escudo")
		elif s.t > s._aviso - 0.12 and _pausa <= 0.0:
			_anda(h.global_position + (s.global_position - h.global_position).cross(Vector3.UP))
			_clica("rolar")
			_pausa = 0.4
		return
	if s.estado == "bote":
		if s.indice % 2 == 0:
			_clica("escudo")
		return
	if d > 5.0 and h.recarga <= 0.0 and _pausa <= 0.0:
		_clica("poder")
		_pausa = 1.0
	elif d > 2.4:
		_anda(s.global_position)
	elif _pausa <= 0.0:
		if s.estado == "tonta" and h.is_on_floor():
			_clica("pular")
			_pausa = 0.3
		else:
			_clica("atacar")
			_pausa = 0.2


func _fim() -> void:
	set_physics_process(false)
	for a: String in (["atacar", "pular", "rolar", "escudo", "poder", "especial", "falar", "voar", "montar", "girar", "ligar", "impulso", "trilha", "sino", "coleta", "capitao", "forja"] if j.arg("ir") == "vila" else (["continuar"] if j.arg("ir") == "menu" else (["aurora", "espelho"] if j.arg("ir") == "torre" else ["aurora"] if j.arg("ir") == "rainha" else ["girar", "ligar", "impulso"] if j.arg("ir") == "deserto" else (["ligar", "impulso"] if j.arg("ir") == "futuro" else ["voar", "montar", "girar", "ligar"])))):
		if not _fez.has(a):
			return _erro("nunca usou " + a)
	var c := ConfigFile.new()
	c.load(Save.ARQUIVO)
	if int(c.get_value("jogo", "fase", -1)) != Jogo.FIM_JOGO or (int(c.get_value("jogo", "ovos", 0)) != 7 and j.arg("ir") not in ["deserto", "futuro", "torre", "rainha"]) or int(c.get_value("jogo", "regiao", 0)) != 0 or not bool(c.get_value("jogo", "epilogo", false)) or int(c.get_value("jogo", "selos", 0)) != 15 or int(c.get_value("jogo", "nucleos", 0)) != 7 and j.arg("ir") not in ["torre", "rainha"]:
		return _erro("progresso não foi salvo")
	print("ROBO TERMINOU ", j.heroi.quem, " em ", snappedf(t, 0.1), " s de jogo (", Time.get_ticks_msec() - _tempo_real, " ms), vida ", j.heroi.vida, ", quedas ", _mortes, ", usou ", _fez)
	get_tree().quit(0)
