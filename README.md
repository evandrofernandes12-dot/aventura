# Aventura Multiversal

![Logo](ferramentas/logo.webp)

Aventura 3D original para jogar no navegador do celular, do tablet ou do computador.

**Jogar:** https://evandrofernandes12-dot.github.io/aventura/ (celular deitado)

## História
O tempo rachou. A Rainha do Tempo abriu fendas que misturam todas as épocas do mundo. Uma delas puxou um herói de outro
universo, que precisa fechá-las uma a uma com a ajuda de um pet que voa ao seu lado: morcego (Valete), coruja (Mago), águia (Trovão) ou fênix (Flamejante).

## Versão 0.16.3
**Vozes novas:** cada herói grita o nome do golpe que está dando ("Card storm!", "Giant rune!", "Thunder storm!", "Phoenix fire!"), feitas com `ferramentas/gera_falas.py`.
**Músicas novas:** trilhas de ação e terror feitas por músicos, no lugar das antigas. Autores e licenças em `ferramentas/creditos.txt`.
**Câmera:** não vira mais sozinha enquanto o herói anda ou voa, não sobe por causa de árvore e volta igual depois das conversas. Só o jogador gira (arrastar do lado direito; Z e C no teclado).
Dois toques do lado direito (ou X) olham para o objetivo. Contra chefão, ela só o traz de volta se ele sair da tela.
**Conversa:** com duas pessoas perto, fala com quem tem a missão ou com a mais próxima.

## Versão 0.16.2
Falas de luta em inglês, com voz de homem no Valete e no Mago e de mulher na Trovão e na Flamejante (`ferramentas/gera_falas.py`).
O chefe das Ilhas do Futuro agora é o Guardião do Futuro.

## Versão 0.16.1
**Corrida e caminhada:** braços refeitos (`_bracos` em `Boneco.gd`): balançam com a perna contrária, com ombro, cotovelo e mão soltos, e cada herói tem
o seu jeito (`JEITO`). O bastão do Valete fica firme na mão.

## Versão 0.16.0
**Pets:** no lugar do besouro Tico, cada herói tem um bicho pequeno que voa ao lado dele e dá as dicas (`scripts/heroi/Pet.gd`). O corpo é esculpido e coberto
pena por pena, ou tufo por tufo de pelo (`ferramentas/pets/pets.py`; quem desenha a pena é `assets/pets/pena.gdshader`). Nas falas, quem se chama
"Pet" vira o nome do bicho. **Nomes novos** de fases, chefões, inimigos do mar e moradores; nomes de classes, arquivos e do progresso salvo continuam os antigos.

## Versão 0.15.1
**Porto Sem Volta:** fase nova antes do mar (`Porto.gd` = lugar, `Cais.gd` = missão). Vila dos pescadores, estaleiro, quebra-mar e farol: em cada parte há uma
peça da Máscara das Profundezas (`Mascara.gd`), a última com o Faroleiro Maldito. Sem ela não se entra no Mar Sombrio.
**Falas de luta:** os heróis falam nos golpes, poderes e especiais (`assets/sons/falas`, geradas por `ferramentas/gera_falas.py`).
**Cenas de cinema** nos especiais (`Poder.gd`) e na morte dos chefões (`Final.gd`). **Baús e potes** próprios de cada época (`Achado.gd`). **Logo nova.**

## Versão 0.14.0
**Mar Sombrio:** época nova no fundo do mar, entre as Ilhas do Futuro e a Torre (`Abissal.gd` = lugar, `Abismo.gd` = missão). Seis partes: recife morto,
floresta de algas, cemitério de navios, cidade submersa, fossa e covil do Kraken. Nada-se segurando PULAR; a barra azul é o ar, que enche nos respiros.
**Travessia:** as épocas 2 a 5 começam mais longe: emboscada em três levas → três Âncoras da Fenda → o Vigia (`Travessia.gd`).

## Versão 0.13.0
**Clima novo:** tudo mais sombrio e sério (sem sangue), com chefões, inimigos e heróis esculpidos. **Dificuldade** no menu (três níveis, `scripts/nucleo/Nivel.gd`):
inimigos que cercam, desviam e emendam golpes, chefões que ficam piores a cada parte da luta.

1. **Vila dos Tempos Atuais:** ponte, campo com três Sombras e o Círculo de Pedra.
2. **Montanhas do Norte:** aldeia viking, Asas do Vento, três runas nas ilhas do céu, abismo e o Gigante de Gelo.
3. **Vale dos Dinossauros:** acampamento na selva, ninhos de raptores, a Triceratops (de montar), rio de lava e o Rei Dentada.
4. **Império do Sol Eterno:** oásis, Escudo do Sol, múmias, três espelhos que levam a luz até o templo, avenida das bolas de pedra e a Naja.
5. **Ilhas do Futuro:** cidade do futuro, Impulso Cometa, drones, três Núcleos do Tempo, ponte de luz e o Guardião do Futuro.
6. **Torre da Rainha do Tempo:** quatro ilhas, quatro Selos (voar, quebrar, iluminar e atravessar), a escada das horas, a batalha final e o encerramento, com festa na vila.

**Missão comprida em cada época (2 a 5):** trilha com abismo de pedras → emboscada e resgate de um morador preso → sinos na ordem das luzes → o chefe da
aldeia pede ajuda e manda juntar cinco coisas → o chefe entrega o poder → a missão da época → o Capitão da Rainha → o chefão.

**Forja do Tempo** (botão FORJA, embaixo do mapa, longe de inimigos): gasta Lascas do Tempo (inimigos e vasos) e Engrenagens Douradas (baús, capitães e chefões).
Armadura (+1 coração por nível), Arma (+15% de força por nível) e Golpes (Giro do Tempo, Fenda Profunda, Mestre do Poder, Eco do Tempo, Escudo Trovão), cinco níveis cada.

**Heróis multiversais** (escolhe um no menu; não troca no meio da luta e o progresso vale para todos):

| Herói | Ataque | Poder (recarrega sozinho) | Segundo golpe | Especial (enche acertando golpes) |
|---|---|---|---|---|
| **Valete Neon** | bastão de neon | cartas, uma por vez: ♠ corta, ♥ cura, ♦ explode, ♣ prende | ONDA: bate o bastão no chão e a onda sonora corre até os inimigos | Chuva de Baralhos |
| **Mago das Runas** | runas de luz | pedras que giram em volta, ferem e seguram dois golpes | ABISMO: portal embaixo deles, queda do céu; chefão é puxado por correntes | Runa Gigante |
| **Trovão** | raio que pula para outro inimigo | tornado que puxa todos | LANÇA: molda um raio e arremessa | Tempestade |
| **Flamejante** | bola de fogo que explode | ergue e arremessa com a mente | MENTE: ergue vários, choca no ar e esmaga; no chefão, rochas | Fênix de Fogo |

Pets: morcego (Valete), coruja (Mago), águia (Trovão) e fênix (Flamejante). Só acompanham; não lutam.

| Ação | Toque | Teclado |
|---|---|---|
| Andar | dedo no lado esquerdo | WASD |
| Girar a câmera | arrastar no lado direito | botão direito do mouse |
| Atacar (quem ataca de longe: segurar atira sem parar) | ATACAR | J ou clique |
| Pular / Rolar | PULAR / ROLAR | Espaço / Shift |
| Escudo (segurar) | ESCUDO | K |
| Clarão do sol (depois de falar com Zahra) | ESCUDO dourado, perto de inimigos | K |
| Poder do herói | CARTAS / PEDRAS / TORNADO / ERGUER | L |
| Segundo golpe | ONDA / ABISMO / LANÇA / MENTE | Q |
| Especial (com a barra cheia) | ESPECIAL | R |
| Golpe da Fenda | PULAR e, no ar, ATACAR | Espaço e, no ar, J |
| Voar (depois de falar com Astrid) | PULAR, soltar e segurar VOAR | Espaço, soltar e segurar Espaço |
| Impulso Cometa (depois de falar com Íris) | PULAR e, no ar, IMPULSO | Espaço e, no ar, Shift |
| Conversar / Montar / Girar espelho / Ligar núcleo / Abrir baú | FALAR / MONTAR / GIRAR / LIGAR / ABRIR | E |
| Forja | FORJA | F |
| Giro do Tempo (golpe 1 da Forja) | ROLAR e, rolando, ATACAR | Shift e J |
| Montado: investir / descer | INVESTIR / DESCER | J / Espaço |

## Para quem programa
- Godot 4.3, GDScript. Casas, inimigos e cenário são feitos por código (`scripts/nucleo/Forma.gd`, `scripts/mundo/Mundo.gd`).
- Pessoas: `ferramentas/pessoas/receitas.py` (aparência e roupa) → `pessoa.py` → `empacota.py` → `assets/pessoas`. `scripts/heroi/Boneco.gd` dá os movimentos.
- Inimigos e chefões: `ferramentas/feras` esculpe (campo de distância) → `assets/feras` (`.glb`). `scripts/inimigos/Fera.gd` veste o corpo.
- Golpes de longe: `scripts/heroi/Tiro.gd`. Poderes e especiais: `scripts/heroi/Poder.gd`. Efeitos e armas: `scripts/heroi/Multi.gd`. Nomes e números: `Classe.gd`.
- Pets: `ferramentas/pets/pets.py` esculpe e pinta → `assets/pets` (`.glb`). `scripts/heroi/Pet.gd` dá o voo.
- Trilha de chegada: `scripts/mundo/Chegada.gd`. Etapas da missão, vasos e baús: `scripts/mundo/Jornada.gd`. Melhorias: `scripts/heroi/Melhoria.gd` e `scripts/ui/Forja.gd`.
- `testes/roda.sh`: mede cada movimento e faz um robô jogar do começo ao fim. Se falhar, nada é publicado.
- Todo envio ao ramo `main` testa e publica (`.github/workflows/publicar.yml`).
- Atalhos: `?ir=vila|campo|circulo|norte|runas|gigante|vale|ovos|muro|rex|deserto|espelhos|templo|futuro|ilhas|guardiao` no link, ou `godot -- ir=campo heroi=trovao foto=/tmp/a.png`.
- Cenas de cinema: `scripts/nucleo/Cena.gd` (planos de câmera e momentos). Para rever: `?ir=muro&cena=rex` ou `?ir=espelhos&cena=naja`.
- Logo, capa e ícone: `ferramentas/logo3d.py` (Blender, uma vez com `fundo` e outra com `letras`; fonte Cinzel Black, licença OFL) → `logojunta.py` → `monta_capa.py`.
- Capa do link e tela de carregamento: `ferramentas/capa.jpg`, `ferramentas/fundo.jpg` e `versionar_web.sh`.
- Não mudar `config/custom_user_dir_name` nem o arquivo de `Save.gd`: o progresso dos jogadores fica ali.

## Créditos
- Texturas de grama, terra, areia, pedra, calçamento, capim e galho: ambientCG e Poly Haven (licença CC0).
- Pessoas: corpo do MakeHuman e roupas, cabelos e peles da comunidade MakeHuman (só pacotes CC0). Feitas em `ferramentas/pessoas`.
- Movimentos de andar, correr, conversar e rir: "The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217."
- Sons: criados por código em `ferramentas/gera_sons.py`.
- Músicas: OpenGameArt, licenças CC0, CC-BY 3.0 e CC-BY 4.0. Lista completa em `ferramentas/creditos.txt` (também publicada junto do jogo).
- Vozes dos heróis: sintéticas, Qwen3-TTS (licença Apache 2.0).
- Motor: Godot Engine (licença MIT).
