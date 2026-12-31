#!/bin/bash
# Dá nome novo aos arquivos do jogo a cada publicação, para nenhum navegador usar a versão antiga guardada.
# Uso: versionar_web.sh <pasta da exportação> <versão>
set -euo pipefail
AQUI="$(cd "$(dirname "$0")" && pwd)"
cd "$1"; V="${2:0:10}"
mv index.pck "index-$V.pck"
mv index.js "index-$V.js"
sed -i "s/\"index\.pck\":/\"index-$V.pck\":/; s/const GODOT_CONFIG = {/const GODOT_CONFIG = {\"mainPack\":\"index-$V.pck\",/; s/src=\"index\.js\"/src=\"index-$V.js\"/" index.html
echo "$V" > versao.txt
cat > atualizar.html <<J
<script>
(function () { // pergunta ao site qual é a versão atual; se esta página for velha, recarrega
	var v = '$V', hidden = 0;
	function check() {
		fetch('versao.txt?' + Date.now(), { cache: 'no-store' }).then(function (r) { return r.ok ? r.text() : ''; }).then(function (t) {
			t = t.trim();
			if (/^[0-9a-f]{7,40}\$/.test(t) && t !== v && location.search !== '?v=' + t) location.replace(location.pathname + '?v=' + t);
		}).catch(function () {});
	}
	check();
	document.addEventListener('visibilitychange', function () { // aba esquecida aberta por mais de 10 minutos
		if (document.hidden) hidden = Date.now();
		else if (hidden && Date.now() - hidden > 600000) check();
	});
})();
</script>
J
# cartão que aparece quando o link é mandado numa conversa + tela de carregamento
P="https://evandrofernandes12-dot.github.io/aventura"
cat >> atualizar.html <<J
<meta property="og:type" content="website"><meta property="og:title" content="Aventura Multiversal">
<meta property="og:description" content="Aventura 3D no navegador: atravesse geleiras, dinossauros, desertos e o fundo do mar para salvar o tempo.">
<meta property="og:url" content="$P/"><meta property="og:image" content="$P/capa.jpg?5"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image"><meta name="description" content="Aventura 3D no navegador, para tablet, celular e computador.">
<style>
#status{background:linear-gradient(rgba(8,10,16,.1),rgba(8,10,16,.92)),url(fundo.jpg) center/cover #080a10!important}
#status-splash{display:none!important}
#status::before{content:"";width:min(92vw,102vh);height:76vh;background:url(logo.webp) center/contain no-repeat}
#status-progress{order:2;position:static!important;-webkit-appearance:none;appearance:none;width:min(46vw,420px)!important;height:12px;margin:4vh auto 0!important;border:0;border-radius:9px;overflow:hidden;background:#ffffff38}
#status-progress::-webkit-progress-bar{background:#ffffff38}#status-progress::-webkit-progress-value{background:#8a5cff;border-radius:9px}#status-progress::-moz-progress-bar{background:#8a5cff}
#status-notice{order:3}
</style>
J
cp "$AQUI/capa.jpg" "$AQUI/fundo.jpg" "$AQUI/logo.webp" "$AQUI/creditos.txt" .
sed -i '/<head>/r atualizar.html' index.html
rm atualizar.html
for t in "\"mainPack\":\"index-$V.pck\"" "\"index-$V.pck\":" "src=\"index-$V.js\"" "versao.txt" "og:image"; do
	grep -qF "$t" index.html || { echo "ERRO: faltou $t no index.html"; exit 1; }
done
