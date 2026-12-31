#!/bin/bash
# Testes do jogo: medidas dos movimentos + robô jogando do começo ao fim com os quatro heróis.
# Sem nada: roda todos. Com nomes (ex.: roda.sh medidas valete): só esses, para dividir o trabalho.
cd "$(dirname "$0")/.."
G=${GODOT:-godot}; T=$(mktemp -d); falhou=0
quer=" ${*:-medidas valete mago vale deserto futuro torre mar rainha continuar veterano veterano3 veterano4 veterano5} "
pede() { [[ "$quer" == *" $1 "* ]]; }
roda() { # nome, argumentos...
	local n=$1; shift; pede $n || return 0
	XDG_DATA_HOME="$T/$n" timeout 1500 $G --headless --path . --fixed-fps 60 "$@" > "$T/$n.txt" 2>&1; echo $? > "$T/$n.fim"
}
roda medidas res://testes/Medidas.tscn &
roda valete -- robo=1 ir=vila heroi=valete &
roda mago -- robo=2 ir=vila heroi=mago &
roda deserto -- robo=6 ir=deserto heroi=trovao &
roda futuro -- robo=8 ir=futuro heroi=flamejante &
roda mar -- robo=14 ir=porto heroi=valete &
roda torre -- robo=10 ir=torre heroi=trovao &
roda rainha -- robo=12 ir=rainha heroi=flamejante &
{ pede continuar && quer="$quer vale "; roda vale -- robo=3 ir=vale heroi=flamejante; mkdir -p "$T/continuar"; cp -r "$T/vale/." "$T/continuar/"; roda continuar -- robo=4 ir=menu; } &
# quem já tinha terminado a versão 0.2 a 0.7 aperta Continuar e segue para a próxima época
antigo() { # nome, robô, progresso
	pede $1 || return 0
	local P="$T/$1/godot/app_userdata"; [ -n "$(grep custom_user_dir_name project.godot)" ] && P="$T/$1/$(sed -n 's/.*custom_user_dir_name="\(.*\)"/\1/p' project.godot)"
	mkdir -p "$P"; printf '[jogo]\n\nmortas=7\nmortas_norte=15\nrunas=7\nheroi="teo"\nclasse="'${4:-guerreiro}'"\n'"$3" > "$P/progresso.cfg"
	roda "$1" -- robo=$2 ir=menu # herói e classe antigos viram um dos quatro
}
antigo veterano 5 'fase=7\nregiao=1\n' arqueiro &
antigo veterano3 7 'fase=12\nregiao=2\novos=7\nmortas_vale=63\n' mago &
antigo veterano4 9 'fase=16\nregiao=3\novos=7\nmortas_vale=63\nespelhos=3\nmortas_deserto=63\n' &
antigo veterano5 11 'fase=20\nregiao=4\novos=7\nmortas_vale=63\nespelhos=3\nmortas_deserto=63\nnucleos=7\nmortas_futuro=63\n' &
wait
for n in $quer; do
	grep -hE "ROBO|MEDIDA" "$T/$n.txt"
	if [ "$(cat "$T/$n.fim")" != 0 ] || grep -q "SCRIPT ERROR" "$T/$n.txt"; then
		falhou=1; echo "FALHOU: $n"; grep -A3 "SCRIPT ERROR" "$T/$n.txt" | head -20
	fi
done
rm -rf "$T"
[ $falhou = 0 ] && echo "TODOS OS TESTES PASSARAM" || exit 1
