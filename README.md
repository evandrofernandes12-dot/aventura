# Aventura Multiversal

![Logo](ferramentas/logo.webp)

Aventura 3D original para jogar no navegador do celular, do tablet ou do computador.

**Jogar:** https://evandrofernandes12-dot.github.io/aventura/ (celular deitado)

## História
O tempo rachou. A Rainha Sem Hora abriu fendas que misturam todas as épocas do mundo. Nara ou Téo, com uma espada
quebrada pelo próprio tempo e o besouro Tico, precisa fechá-las uma a uma.

## Versão 0.11.0
1. **Vila do Presente:** ponte, campo com três Sombras e o Círculo de Pedra.
2. **Montanhas do Norte:** aldeia viking, Asas do Vento, três runas nas ilhas do céu, abismo e o Gigante de Gelo.
3. **Vale dos Dentes:** acampamento na selva, ninhos de raptores, Trovoada (tricerátops de montar), rio de lava e o Rei Dentada.
4. **Império do Sol Parado:** oásis, Escudo do Sol, múmias, três espelhos que levam a luz até o templo, avenida das bolas de pedra e a Naja.
5. **Ilhas do Amanhã:** cidade do futuro, Impulso Cometa, drones, três Núcleos do Tempo, ponte de luz e o Guardião do Amanhã.
6. **Torre da Rainha Sem Hora:** quatro ilhas, quatro Selos (voar, quebrar, iluminar e atravessar), a escada das horas, a batalha final e o encerramento, com festa na vila.

**Missão comprida em cada época (2 a 5):** trilha com abismo de pedras → emboscada e resgate de um morador preso → sinos na ordem das luzes → o chefe da
aldeia pede ajuda e manda juntar cinco coisas → o chefe entrega o poder → a missão da época → o Capitão da Rainha → o chefão.

**Forja do Tico** (botão FORJA, embaixo do mapa, longe de inimigos): gasta Lascas do Tempo (inimigos e vasos) e Engrenagens Douradas (baús, capitães e chefões).
Armadura (+1 coração por nível), Arma (+15% de força por nível) e Golpes (Giro do Tempo, Fenda Profunda, Mestre do Especial, Onda do Tempo, Escudo Trovão), cinco níveis cada.

**Classes** (Nara ou Téo; dá para trocar no menu sem perder o progresso):
- **Guerreiro:** espada, sequência de 3 golpes e a espada que vai e volta.
- **Arqueiro:** flechas com mira automática e a flecha tripla, que atravessa os inimigos.
- **Mago:** magia que explode em volta e o raio, que pula entre até 5 inimigos.

**Companheiros** (um para cada classe; seguem o herói, descansam quando ele para e atacam sozinhos de tempos em tempos; chefão, só quando está tonto):
- **Brasa, o leão** (guerreiro): corre e salta em cima do inimigo.
- **Lua, a coruja** (mago): solta uma magia que deixa tontos os inimigos em volta.
- **Rajada, a águia** (arqueiro): sobe e mergulha no inimigo de longe.

| Ação | Toque | Teclado |
|---|---|---|
| Andar | dedo no lado esquerdo | WASD |
| Girar a câmera | arrastar no lado direito | botão direito do mouse |
| Atacar (arqueiro e mago: segurar atira sem parar) | ATACAR | J ou clique |
| Pular / Rolar | PULAR / ROLAR | Espaço / Shift |
| Escudo (segurar) | ESCUDO | K |
| Clarão do sol (depois de falar com Zahra) | ESCUDO dourado, perto de inimigos | K |
| Especial da classe | LANÇAR / TRIPLA / RAIO | L |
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
- Companheiros: `ferramentas/pets/pets.py` esculpe e pinta → `assets/pets` (`.glb`). `scripts/heroi/Pet.gd` dá os movimentos e a ajuda na luta.
- Trilha de chegada: `scripts/mundo/Chegada.gd`. Etapas da missão, vasos e baús: `scripts/mundo/Jornada.gd`. Melhorias: `scripts/heroi/Melhoria.gd` e `scripts/ui/Forja.gd`.
- `testes/roda.sh`: mede cada movimento e faz um robô jogar do começo ao fim. Se falhar, nada é publicado.
- Todo envio ao ramo `main` testa e publica (`.github/workflows/publicar.yml`).
- Atalhos: `?ir=vila|campo|circulo|norte|runas|gigante|vale|ovos|muro|rex|deserto|espelhos|templo|futuro|ilhas|guardiao` no link, ou `godot -- ir=campo heroi=teo classe=mago foto=/tmp/a.png`.
- Cenas de cinema: `scripts/nucleo/Cena.gd` (planos de câmera e momentos). Para rever: `?ir=muro&cena=rex` ou `?ir=espelhos&cena=naja`.
- Capa do link e tela de carregamento: `ferramentas/capa.jpg`, `ferramentas/fundo.jpg` e `versionar_web.sh`.
- Não mudar `config/custom_user_dir_name` nem o arquivo de `Save.gd`: o progresso dos jogadores fica ali.

## Créditos
- Texturas de grama, terra, areia, pedra, calçamento, capim e galho: ambientCG e Poly Haven (licença CC0).
- Pessoas: corpo do MakeHuman e roupas, cabelos e peles da comunidade MakeHuman (só pacotes CC0). Feitas em `ferramentas/pessoas`.
- Movimentos de andar, correr, conversar e rir: "The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217."
- Sons e músicas: criados por código em `ferramentas/gera_sons.py`.
- Motor: Godot Engine (licença MIT).
