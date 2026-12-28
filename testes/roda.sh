#!/bin/bash
# Testes do jogo: medidas dos movimentos + robô jogando do começo ao fim com os dois heróis.
cd "$(dirname "$0")/.."
G=${GODOT:-godot}; T=$(mktemp -d); falhou=0
roda() { # nome, argumentos...
	local n=$1; shift
	XDG_DATA_HOME="$T/$n" timeout 170 $G --headless --path . --fixed-fps 60 "$@" > "$T/$n.txt" 2>&1; echo $? > "$T/$n.fim"
}
roda medidas res://testes/Medidas.tscn &
roda nara -- robo=1 ir=vila heroi=nara &
roda teo -- robo=2 ir=vila heroi=teo &
roda nara2 -- robo=3 ir=vila heroi=nara &
wait
for n in medidas nara teo nara2; do
	grep -hE "ROBO|MEDIDA" "$T/$n.txt"
	if [ "$(cat "$T/$n.fim")" != 0 ] || grep -q "SCRIPT ERROR" "$T/$n.txt"; then
		falhou=1; echo "FALHOU: $n"; grep -A3 "SCRIPT ERROR" "$T/$n.txt" | head -20
	fi
done
rm -rf "$T"
[ $falhou = 0 ] && echo "TODOS OS TESTES PASSARAM" || exit 1
