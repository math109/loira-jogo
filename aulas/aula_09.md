# Aula 9 — Capítulos 3 a 5, confronto e finais

Roteiro 3.1 a 5.6. Com esta aula, o jogo vai **do menu até os créditos** sem pular nada.
São 6 escolhas, 20 fragmentos, 5 memórias, 3 caças e os 3 finais.

## Parte 1 — Capítulos 3 a 5

| Cena do roteiro | Onde | O que acontece |
|---|---|---|
| 3.1 Laboratório | `cenas/cap3/laboratorio.tscn` | A porta dos fundos da biblioteca leva aqui. Théo preso no computador de tela verde: o chat de 1998 (**F07**), "você riu. no espelho", **escolha 4**. Depois ele segue a Bia. |
| 3.2 Memória 3 | `cenas/memorias/memoria_3.tscn` | Começa sozinha depois da escolha. Como Marina, **cada tecla escreve uma palavra**. Ela apaga a verdade letra por letra; a segunda frase é "tá tudo bem" (**F06**). Ninguém responde no chat. |
| 3.3 Servidor | laboratório | **LEDs** (rack, à direita) → **cabos** (parede esquerda) → a conversa salva da Turma (**F10**). |
| 3.4 Primeira caça | laboratório | A Loira aparece **na porta de entrada** e caça. A **porta de metal** fica na parede direita: corra pela faixa de cima, antes que ela suba pelo corredor do meio. |
| 4.1 Guarita | `cenas/cap4/guarita.tscn` | As batidas do outro lado da porta de metal. O livro de ocorrências (**F14**), o recorte de jornal (**F18**) e o prego vazio (**F20**). Com os três, o rádio fala: Seu Raimundo e a **escolha 5**. |
| 4.2 Cantina | `cenas/cap4/cantina.tscn` | O caderno do caixa: o **puzzle da fila** (Aula 7). Depois, a bandeja no chão. |
| 4.3 Memória 4 | `cenas/memorias/memoria_4.tscn` | Marina atravessa o salão com a bandeja. "Tá ocupado." A perna, a bandeja cai, as risadas. **E** em cada coisa do chão para recolher (**F04**). |
| 4.4 Caça longa | cantina → `cenas/cap4/patio.tscn` | As máquinas acendem, "Por que você riu?", e a maior caça: saia pela porta de vidro, atravesse o pátio e entre no **Bloco Antigo**, à direita. |
| 4.6 Hall | `cenas/cap4/hall.tscn` | **Ponto seguro** (caderno na mesa) e **mural parcial** (quadro de cortiça). O mural parcial libera a porta do subsolo. |
| 5.1 Subsolo | `cenas/cap5/subsolo.tscn` | A cantiga. Os riscos na parede (**F19**) e a presilha no degrau (**F11**). A Loira aparece no topo da escada e aponta o banheiro. |
| 5.2 Memória 5 | `cenas/memorias/memoria_5.tscn` | Começa ao chegar no corredor do banheiro. A fechadura gira (**F12**). **E** bate na porta, 3 vezes: "Alguém aí?"; "Por favor", e uma sombra passa e hesita (**F15**); "Abre a porta", e "é só trote" no rádio (**F13**). A cantiga (**F16**). Escurece. A manhã (**F17**). |
| 5.3 O mural | `cenas/cap5/corredor_banheiro.tscn` | Com os 20 cartões, o mural completo vira "MARINA DUARTE" e a porta do banheiro destranca → **confronto** (parte 2). |

### Testar
1. Feche o Godot, extraia o `aula09_capitulos_3a5.zip` na pasta do projeto (substituir) e abra.
2. Para jogar só esta parte, abra `cenas/cap3/laboratorio.tscn` e aperte **F6**. As cenas anteriores
   (Davi e Yasmin seguindo) não vão estar marcadas; para o jogo inteiro: **F5 → Novo jogo**.
3. **Nas caças, corra (Shift).** A Loira anda a 74; a Bia anda a 70 e corre a 120. Se ela pegar a
   Bia, o jogo volta ao último save (o caderno da sala dos professores ou o do hall).

### Peças novas (reaproveitáveis)
- **`interagivel_condicional.gd`**: um interagível que só funciona com as flags de **Precisa**.
  Funcionando, toca **Dialogo Ok** ou pensa **Texto Ok** e marca **Marca Flag**. Usado nos objetos
  da guarita, nas coisas da bandeja, nos riscos e na presilha.
- **`ao_completar.gd`**: quando **todas** as flags de **Precisa** existem (conferido no fim de cada
  diálogo), toca um diálogo uma vez. Exemplos: o rádio depois dos três objetos da guarita, a Loira
  apontando depois da presilha e dos riscos. É a mesma ideia do `SaidaDaMemoria` da Aula 8.
- **Loira** (`loira.gd`):
  - **Comeca Cacando**: as caças do roteiro começam direto em CAÇA (A* até a Bia, Aula 6);
  - **Some Com Flag**: depois da fuga, ela não aparece mais naquela fase;
  - ela **espera enquanto há diálogo na tela**.
- **`tela_email.gd`** (memória 3): uma `TelaPuzzle` em que cada tecla acrescenta a próxima palavra
  (`split(" ")` da frase). A frase verdadeira é apagada com um laço que tira uma letra a cada 0,04 s,
  e o jogador não consegue impedir.
- **`memoria_5.gd`**: o roteiro da memória 5 em código. A Marina não anda (`escondida = true`), e o jogo
  espera o **E** três vezes. Cada batida tem sua fala, seu som e seu fragmento. A sombra embaixo da
  porta é um `Polygon2D` levado por um `Tween`.
- **`corredor_banheiro.gd`**: na primeira chegada, chama `Memoria.entrar(memoria_5)`. Na volta, o
  `Memoria.sair()` toca `memoria_5_volta.json` (5.3).
- **Partículas (CG 9)**: `scripts/efeitos/particulas.gd` é um `CPUParticles2D` com três receitas
  (**Tipo**):
  - **POEIRA**, no subsolo;
  - **ALGODAO**, no banheiro do confronto;
  - **CHUVA**, a mesma ideia do ônibus do prólogo.

  Cada partícula nasce numa área, ganha velocidade e gravidade e some aos poucos (`color_ramp`).
  **Brilho** compensa a escuridão da fase.

### Onde está cada fragmento
| Fragmento | Onde |
|---|---|
| F01–F03 | memória 1 (corredor, quadro de avisos) |
| F04 | memória 4 (cantina) |
| F05 | carrinho (biblioteca) |
| F06 | memória 3 (e-mail) |
| F07 | chat do Théo (laboratório) |
| F08, F09 | memória 2 (biblioteca) |
| F10 | servidor (laboratório) |
| F11, F19 | subsolo |
| F12, F13, F15, F16, F17 | memória 5 |
| F14, F18, F20 | guarita |

### As cenas são geradas por script
As cenas desta parte (e da Montagem) foram montadas com os mesmos nós de sempre (Paredes, Moveis,
Interagiveis, Portas, Entradas, Recortes). Podem ser editadas normalmente no editor do Godot.

---

# Aula 9, parte 2 — O confronto no banheiro e os 3 finais

Roteiro 5.4 a F.5. A Bia, Seu Raimundo, Davi, Yasmin e Théo chegam ao banheiro do Bloco
Antigo. Marina está do outro lado do espelho. A **escolha 6** é a última resposta da noite;
depois dela o jogo soma a **Empatia** e mostra um dos 3 finais:

| Empatia no fim | Final | Música |
|---|---|---|
| 5 a 10 | bom, "Ouvida" (Raimundo abre a porta, Marina descansa) | `07_final_bom_ouvida` |
| 0 a 4 | neutro, "Amanhecer" (o grupo escapa sem entender) | `08_final_neutro_amanhecer` |
| −6 a −1 | ruim, "O Ciclo" (é noite de novo, novos calouros) | `09_final_ruim_ciclo` |

Em todos os finais vêm depois: o título, o relatório **"Escolhas que importaram"** (a Empatia
aparece pela primeira vez), a **tela de apoio** (CVV 188) e os **créditos**, que voltam ao menu.

**Arquivos novos:**
- `cenas/fases/banheiro_confronto.tscn`: o banheiro, o grupo e a Marina no espelho.
- `scripts/objetos/reflexo_marina.gd`: a Marina tremendo no vidro e reagindo à resposta.
- `dados/dialogos/cap5_chegada.json`: "Faz vinte e oito anos que eu não subo essa escada."
- `dados/dialogos/cap5_confronto.json`: a escolha 6.
- `cenas/finais/final.tscn` e `scripts/finais/final.gd`: o fim do jogo.
- `dados/finais.json`: todos os textos dos finais, do relatório, do apoio e dos créditos.

**Mudaram:**
- `scripts/ui/caixa_dialogo.gd`: novo efeito `"final"` e o campo `"relatorio"` nas opções.
- `scripts/sistemas/historia.gd`: `registrar_escolha()` guarda a frase do relatório.
- `dados/dialogos/prologo_portao.json`: as opções do trote ganharam a frase do relatório.
- `assets/cenarios/banheiro_antigo_2026.png`: escala ×2, proporcional à Bia (como a sala e a escada).

## Testar

1. Abra `cenas/fases/banheiro_confronto.tscn` e aperte **F6** (roda só esta cena).
2. Seu Raimundo fala ao chegar. Ande até o **espelho**; com o "E", começa o confronto.
3. Escolha uma resposta. Quando o diálogo acaba, a tela escurece e começa o final.
4. **E** passa as falas e as páginas. Nos créditos, **E** volta ao menu.

Rodando só esta cena, a Empatia começa em 0. Então:
- pedir desculpas ou ler o bilhete (+2) leva ao final **neutro**;
- as respostas negativas levam ao **ruim**;
- jogando desde o começo, as escolhas anteriores também contam.

**Ver um final específico:** abra `cenas/finais/final.tscn`, selecione o nó `Final`, mude
**Forcar Final** no Inspector para `bom`, `neutro` ou `ruim` e aperte **F6**.
**Volte para "pela Empatia" antes de salvar**, senão o jogo sempre mostra esse final.

---

## Como funciona

### A escolha 6 e o relatório
A escolha usa o mesmo sistema de diálogo das outras. Cada opção tem:
- `"empatia"`: +2, +2, −1 e −2, como no roteiro;
- `"relatorio"`: a frase que aparece no fim (ex.: "Você entregou o bilhete que ninguém entregou.").

```json
{ "texto": "Ler o bilhete de Helena em voz alta.", "empatia": 2,
  "relatorio": "Você entregou o bilhete que ninguém entregou.",
  "efeitos": { "flag": "confronto_bilhete" }, "proximo": "bil1" }
```

`Historia.registrar_escolha()` guarda id, texto, Empatia e frase. O relatório lê essa lista
e usa os nomes de `nomes_escolhas` em `finais.json` ("1. O trote", "6. Marina"...).
As escolhas 2 a 5 (Davi, Yasmin, Théo, Raimundo) entram sozinhas no relatório assim que os
diálogos delas existirem: basta usar `"id_escolha": "davi"` etc. e pôr `"relatorio"` nas opções.

### O efeito "final"
O último nó de cada reação tem `"efeitos": {"final": true}`. A caixa de diálogo então espera o
diálogo **terminar** (sinal `terminou`) e chama `Transicao.ir_para("res://cenas/finais/final.tscn")`.

### O final (`final.gd`)
1. `Historia.final()` decide `bom`, `neutro` ou `ruim` pela Empatia (5 e 0 são os limites).
2. Carrega daquele final em `finais.json`: o fundo, a música e as falas.
3. Monta um diálogo com as falas e usa a **mesma caixa de diálogo** do jogo.
   Fala sem personagem vira narração.
4. Depois mostra as páginas uma a uma, com `await` (cada `_mostrar()` espera o E).

Para mudar qualquer texto (falas, apoio, créditos), edite só o `dados/finais.json`.

### A Marina no espelho (`reflexo_marina.gd`)
Um `Sprite2D` com o pedaço de cima do quadro de frente da Marina (`AtlasTexture`), claro e
meio transparente. Antes da resposta ela tremula. Depois, lê as flags do confronto:
- desculpa ou bilhete: some devagar;
- "não é culpa minha": o vidro embaça e ela some de uma vez;
- grito: fica vermelha e cresce, encostando no vidro.

## Ligações (feitas na parte 1)
- A porta do banheiro no corredor (5.3) tem **Abre Com Flag** = `mural_completo` e leva aqui.
- A opção "Ler o bilhete de Helena" só aparece se a Yasmin entregou o bilhete (`"se": {"flag": "pegou_bilhete_helena"}`).
- O banheiro do confronto tem **Sem Seguidores** (o grupo já está posicionado) e flocos de algodão caindo (partículas).
