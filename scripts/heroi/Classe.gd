class_name Classe
extends RefCounted
## As três classes. Nara e Téo podem ser qualquer uma; dá para trocar no menu sem perder o progresso.

const TODAS: Array[String] = ["guerreiro", "arqueiro", "mago"]
const DADOS: Dictionary = {
	"guerreiro": {
		"nome": "Guerreiro", "nome_f": "Guerreira", "desc": "Espada e escudo\nForte de perto",
		"botao": "LANÇAR", "tecla": "J atacar · K escudo · L lançar espada", "alcance": 4.6, "recarga": 0.0,
		"arma": "Essa espada nas suas mãos foi quebrada pelo próprio tempo. Só ela pode vencer as Sombras.",
		"dica": "Se estiver difícil, lance a espada de longe. Ela sempre volta para você.",
		"golpe": "O golpe da espada no chão", "bater": "bater a espada no chão", "minha": "a minha espada",
	},
	"arqueiro": {
		"nome": "Arqueiro", "nome_f": "Arqueira", "desc": "Mira automática\nRápido de longe",
		"botao": "TRIPLA", "tecla": "J flecha (segure) · K escudo · L tripla", "alcance": 14.0, "recarga": 2.6,
		"arma": "Esse arco nas suas mãos foi quebrado pelo próprio tempo. Só ele pode vencer as Sombras.",
		"dica": "Segure ATACAR para não parar de atirar. A FLECHA TRIPLA atravessa todo mundo na frente!",
		"golpe": "O golpe do arco no chão", "bater": "bater o arco no chão", "minha": "o meu arco",
	},
	"mago": {
		"nome": "Mago", "nome_f": "Maga", "desc": "Magia que explode\nAcerta vários",
		"botao": "RAIO", "tecla": "J magia (segure) · K escudo · L raio", "alcance": 11.5, "recarga": 4.0,
		"arma": "Esse cajado nas suas mãos foi quebrado pelo próprio tempo. Só ele pode vencer as Sombras.",
		"dica": "Segure ATACAR para soltar magia sem parar. O RAIO pula de um inimigo para o outro!",
		"golpe": "O golpe do cajado no chão", "bater": "bater o cajado no chão", "minha": "o meu cajado",
	},
}


static func valida(c: String) -> String:
	return c if c in TODAS else "guerreiro"


static func nome(c: String, quem: String) -> String:
	return DADOS[c]["nome_f" if quem == "nara" else "nome"]


## Troca de roupa: a mesma pessoa, com as cores da classe.
static func veste(v: Dictionary, quem: String, c: String) -> Dictionary:
	if c == "guerreiro":
		return v
	var n: Dictionary = v.duplicate()
	if c == "arqueiro":
		n["roupa"] = Color(0.16, 0.42, 0.22) if quem == "nara" else Color(0.42, 0.52, 0.16)
		n["manga"] = Color(0.88, 0.8, 0.62)
		n["detalhe"] = Color(0.12, 0.5, 0.3) if quem == "nara" else Color(0.9, 0.55, 0.14)
	else:
		n["roupa"] = Color(0.42, 0.2, 0.62) if quem == "nara" else Color(0.12, 0.2, 0.5)
		n["manga"] = n["roupa"]
		n["saia"] = (n["roupa"] as Color).darkened(0.08)
		n["detalhe"] = Color(0.95, 0.45, 0.65) if quem == "nara" else Color(0.95, 0.72, 0.2)
	return n
