# Montagem, parte A — O prólogo

Roteiro A.1 e 0.1 a 0.3. Agora o jogo começa do jeito do roteiro: **Novo jogo → aviso de
conteúdo → dentro do ônibus → portão → trote → ritual → corredor**. Quase não tem sistema novo aqui. É montar as peças das aulas
anteriores (diálogos, escolhas, interagíveis, transições) na ordem da história.

| Cena do roteiro | Onde | O que acontece |
|---|---|---|
| A.1 Aviso de conteúdo | `cenas/prologo/aviso.tscn` | O texto do roteiro, em fundo preto. **E** continua. |
| 0.1 Ônibus da turma da noite | `cenas/prologo/onibus.tscn` | Uma tela de diálogo dentro do ônibus: janelas embaçadas, chuva escorrendo, luzes da rua passando, som do ônibus e da chuva. |
| 0.2 Portão do campus | `cenas/prologo/portao.tscn` | A Bia desce do ônibus. Tutoriais de andar e do celular (as mensagens do grupo e da Mamãe já estão lá). Os veteranos esperam no caminho do portão, com lanternas; quando a Bia chega perto, eles **cercam o grupo** e o trote começa (**escolha 1**, as 3 opções do roteiro). |
| 0.3 O ritual | `cenas/prologo/ritual.tscn` | Théo chama três vezes, a lâmpada pisca, a Marina aparece no espelho, a luz apaga, "Você me chamou?", "Os portões do campus se trancaram." → corredor. |

**Arquivos novos:**
- `scripts/prologo/aviso.gd` e `cenas/prologo/aviso.tscn`; `scripts/prologo/onibus.gd` e `cenas/prologo/onibus.tscn`;
- `dados/dialogos/prologo_chegada.json` (a chegada ao portão);
- `scripts/objetos/gatilho.gd`: o **Gatilho** (veja abaixo);
- `scripts/prologo/portao.gd` e `scripts/prologo/ritual.gd`;
- `cenas/prologo/portao.tscn` e `cenas/prologo/ritual.tscn`;
- `dados/dialogos/prologo_onibus.json` e `prologo_ritual.json`.

**Mudaram:**
- `scripts/ui/menu.gd`: `PRIMEIRA_FASE` agora é o aviso de conteúdo (o Novo jogo começa na abertura);
- `dados/dialogos/prologo_portao.json`: depois da escolha, os veteranos vão embora e o grupo entra no Bloco Antigo; a 4ª opção (exemplo de condição da Aula 3, que não está no roteiro) saiu;
- `assets/cenarios/banheiro_antigo_2026.png`: escala ×2, proporcional à Bia (o mesmo banheiro do confronto).

## Testar
1. Feche o Godot, extraia o `montagem_a_prologo.zip` na pasta do projeto (substituir) e abra.
2. Aperte **F5** → **Novo jogo** (o save antigo começava no corredor).
3. Passe o diálogo do ônibus com **E**. Abra o celular com **Tab** e veja as mensagens.
4. Ande até os veteranos (caminho do portão, para cima). O trote começa sozinho. Escolha.
5. No banheiro, só passe as falas: o ritual acontece e o jogo vai para o corredor.

## Como funciona

### O Gatilho (`gatilho.gd`)
Um `Area2D` que, quando a **Bia entra nele**, começa um diálogo (uma vez só) e, se quiser, muda
de cena quando o diálogo acabar. No Inspector:
- **Dialogo**: o .json que toca;
- **Cena Depois** e **Entrada Depois**: para onde ir depois (vazio = fica na mesma cena);
- **Precisa Flag**: só dispara se essa flag existir (ex.: só depois de achar um item).

No portão, o gatilho `Trote` fica no caminho, logo abaixo dos veteranos. Ele toca
`prologo_portao.json` e depois vai para `ritual.tscn`. Ele lembra que já disparou com a flag
`gatilho:<cena>/<nó>`, que vai no save.

**Diferença para o Interagível:** o Interagível precisa do **E**; o Gatilho dispara só de chegar perto.

### Cenas com roteiro próprio (`extends "res://scripts/fases/fase.gd"`)
`portao.gd` e `ritual.gd` **herdam** do script de fase: tudo o que uma fase faz continua
(Y-Sort, câmera, Bia na entrada, diálogo ao entrar), e elas acrescentam a parte delas depois de
`super._ready()`:
- **portão**: espera o diálogo do ônibus terminar (`await Dialogo.terminou`) e mostra os tutoriais com `Avisos.mostrar()`;
- **ritual**: faz a lâmpada piscar (escurece o `CanvasModulate` por alguns quadros, em tempos
  aleatórios); quando o diálogo termina, mostra a Marina no espelho, apaga tudo com um
  `ColorRect` preto, toca o sussurro e muda para o corredor com `Transicao.ir_para()`.

### O ônibus (`onibus.gd`) — partículas (CG 9)
Uma cena só de interface (`Control`): três `ColorRect` são as janelas. Em cada uma:
- um **`CPUParticles2D`** solta gotas no topo, com gravidade, e elas escorrem. A textura da gota é um risquinho de 1 × 7 pixels criado em código (`_textura_gota`);
- uma faixa amarela atravessa a janela de tempos em tempos (um `Tween` em loop): as luzes da rua;
- um `ColorRect` claro e transparente por cima: o vidro embaçado.

Quando o diálogo acaba, `Transicao.ir_para()` leva ao portão.

### Os veteranos cercam o grupo
O `Gatilho` ganhou o sinal **`disparou`**. O `portao.gd` liga esse sinal a `_cercar()`, que, com
um `Tween` em paralelo, leva os amigos para perto da Bia e os quatro veteranos para posições em
volta dela, cada um virado para ela (o quadro do sprite muda).

### Os veteranos
São os sprites dos amigos com **modulate quase preto** (viram silhuetas) e um `PointLight2D`
com a textura `halo.png` na mão: a "lanterna" de cada um. Não precisou de sprite novo.

### Narração
Falas sem personagem usam `"quem": "NARRADOR"` (nome vazio) com `"tipo": "pensamento"`: aparecem
como texto de descrição, sem retrato.

### A lanterna só chega no corredor (roteiro 1.1)
No prólogo a Bia ainda não "tem" a lanterna:
- `lanterna.gd` tem `disponivel()`, que confere a flag `tem_lanterna`. Sem ela, a lanterna começa apagada e o **F** não faz nada;
- o HUD esconde o "LANTERNA %" enquanto a flag não existe (`hud.gd`);
- no corredor, a última fala do rádio (`cap1_corredor.json`) tem os efeitos `"flag": "tem_lanterna"` e `"aviso": "F: lanterna do celular..."`. O efeito **`aviso`** é novo: mostra um texto no topo da tela (`Avisos.mostrar`).

### A assombração no espelho
No ritual, o reflexo usa o sprite da **Loira** (não o da Marina), clareado, com
`assombracao_tremendo.gd`: a cada quadro ele mexe a posição 1 ou 2 pixels e às vezes
deixa a imagem quase transparente, como um reflexo ruim no vidro.

## Exercício
Mude o texto da faixa (interagível `Faixa` no `portao.tscn`) ou acrescente um veterano a mais:
copie um nó `VeteranoN` dentro de `Grupo` e mude a posição.
