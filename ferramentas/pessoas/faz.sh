#!/bin/bash
# faz.sh heroi... : monta (até 4 em paralelo) e empacota no protótipo
S=${OFICINA:?pasta de trabalho com heroi2/ e ve/}; cd $S/heroi2; P=$S/ve/bin/python
for n in $*; do $P pessoa.py g $n > g/$n.log 2>&1 & done; wait
for n in $*; do echo "== $n"; grep -vE "^$|Warn" g/$n.log | tail -${L:-4}; rm -rf e_$n; mkdir e_$n; cp g/$n.glb g/$n.json g/${n}_*.png e_$n/ ; $P empacota.py e_$n $S/sombrio/assets/pessoas | tail -2; done
cd $S/sombrio/assets/pessoas; for n in valete mago trovao flamejante; do for m in corpo relevo metal luz cabelo; do f=${n}_$m.webp.import; [ -f $f ] && sed -i 's/mipmaps\/generate=false/mipmaps\/generate=true/' $f; done; done
