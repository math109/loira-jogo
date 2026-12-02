# Aula 8 — O mural de pistas

Roteiro 1.3, 4.6 e 5.3. Cada memória que a Bia vê vira um **cartão** (fragmento F01 a F20).
No mural, o jogador liga os cartões na ordem em que as coisas aconteceram. Se ligar algo ao
contrário, o jogo avisa **"essa ligação não faz sentido"** e destaca a contradição. Com os 20
cartões em ordem, o título **"A LOIRA"** vira **"MARINA DUARTE"** e a flag `mural_completo`
destranca a porta do banheiro.

| Requisito do GDD | Onde está |
|---|---|
| Comp 4 — grafo dirigido acíclico (DAG): fragmentos são vértices, "aconteceu antes de" são arestas | `dados/fragmentos.json` e `scripts/mural/mural.gd` |
| Comp 4 — ordenação topológica de **Kahn**, que valida a cronologia e detecta ciclos | `mural.gd`, função `kahn()` |
| "O mural aceita mais de uma ordem correta" (roteiro 5.3) | só as relações de `"antes"` são obrigatórias |
| "Ligar F17 antes de F13 destaca o ciclo" (roteiro 5.3) | `mural.gd`, função `_so_o_ciclo()` |
| Tutorial do mural no celular (roteiro 1.3) | nova aba **MURAL** no celular (Tab) |

**Arquivos novos:**
- `dados/fragmentos.json`: os 20 cartões e o que aconteceu antes do quê;
- `scripts/mural/mural.gd`: o grafo e o Kahn (classe `Mural`);
- `scripts/puzzles/tela_mural.gd`: a tela do mural (herda de `TelaPuzzle`, como os puzzles da aula 7).

**Mudaram:**
- `scripts/ui/celular.gd`: aba MURAL com o botão "Abrir o mural";
- `scripts/objetos/porta.gd`: nova propriedade **Abre Com Flag**;
- `scripts/objetos/puzzle_no_mapa.gd`: o puzzle "Mural" (para pôr o mural numa parede);
- `scripts/testes/teste_puzzles.gd`: duas entradas de mural na cena de teste.

## Testar
1. Feche o Godot, extraia o `aula08_mural.zip` na pasta do projeto (substituir) e abra.
2. Abra `cenas/testes/teste_puzzles.tscn` e aperte **F6**.
3. Escolha **"Mural — com os 20 cartões (teste)"** (finge que a Bia achou todos).

| Teclas | O que faz |
|---|---|
| ↑ ↓ | escolhe o cartão (à esquerda) |
| E | põe o cartão no fim da linha do tempo (à direita) |
| ← | tira o último cartão da linha |
| H | dica |
| Esc | fecha; a linha fica guardada e volta como estava |

**Teste a contradição do roteiro:** ponha F10, F11, F12, F15, **F17** e depois **F13**.
Aparece "Essa ligação não faz sentido: F13, F16, F17" em vermelho. Aperte ← para desfazer.

**Uma ordem certa (há outras):**
F01, F02, F06, F03, F09, F05, F07, F04, F08, F10, F11, F12, F14, F15, F13, F16, F17, F20, F18, F19.

**No jogo de verdade:** jogue a memória 1 (ela dá F01, F02 e F03), aperte **Tab** e vá na aba
**MURAL**. Com os 3 cartões em ordem aparece "Por enquanto, a história faz sentido. Faltam 17
cartões", que é o mural parcial do roteiro.

---

## Como funciona

### O grafo da história (`dados/fragmentos.json`)
```json
"antes": [ ["F01","F02"], ["F02","F03"], ..., ["F15","F13"], ["F13","F16"], ["F16","F17"], ... ]
```
Cada par é uma aresta "o primeiro aconteceu antes do segundo". Só estão aqui as relações
que a história **garante**. Por exemplo, a ficha do livro (F05) e o algodãozinho (F09)
aconteceram depois do apelido (F03) e antes do trote (F10), mas a história não diz qual veio
primeiro. Por isso o mural aceita os dois jeitos.

### A linha do tempo do jogador
Cada cartão posto na linha cria uma aresta do cartão anterior para ele.
`[F10, F11, F12]` vira as arestas `F10 → F11` e `F11 → F12`.

### Kahn (`kahn()` em `mural.gd`)
O jogo junta as arestas da história com as do jogador e roda o Kahn:
1. conta quantas setas **chegam** em cada cartão (grau de entrada);
2. põe numa **fila** os cartões com grau 0 (nada aconteceu antes deles);
3. tira o primeiro da fila, coloca na ordem e apaga as setas que saem dele; quem ficar com grau 0 entra na fila;
4. repete até a fila esvaziar.

Se todos os cartões entraram na ordem, a cronologia é possível (é um DAG). Se **sobrou** algum,
existe um **ciclo**: uma coisa teria que acontecer antes dela mesma.

```
jogador: F17 → F13        história: F13 → F16 → F17
juntos:  F13 → F16 → F17 → F13   ← ciclo! Kahn nunca consegue começar por nenhum dos três
```

### Destacar só o ciclo (`_so_o_ciclo()`)
O que sobra do Kahn é o ciclo **mais** o que vem depois dele (F18, F19, F20 também sobram, porque
dependem do F17). Para pintar só a contradição, o jogo tira repetidamente quem não aponta para
ninguém que sobrou. Ficam só os cartões que formam o ciclo.

### Relações indiretas (`_fechamento()`)
No mural parcial, alguns cartões ainda não foram encontrados. Se a Bia tem F01 e F03, mas não F02,
a história ainda sabe que F01 vem antes de F03 (F01 → F02 → F03). `_fechamento()` calcula todas
essas relações indiretas com uma busca a partir de cada cartão, e assim o mural parcial também
detecta contradições.

### Onde o mural aparece
- **Celular (Tab → MURAL)**: em qualquer lugar, com os cartões encontrados até agora.
- **Numa parede**: um `Area2D` com `puzzle_no_mapa.gd` e **Puzzle = Mural** (o hall do Bloco
  Antigo e o corredor do banheiro, no roteiro).
- **A porta do banheiro**: uma `Porta` com **Trancada** ligado e **Abre Com Flag** = `mural_completo`.
  Sem a história completa, a Bia não chega ao confronto.

### A memória 1 agora dá os 3 cartões
Antes, ler o poster "LOIRINHA" já tirava a Bia da memória, e a porta de vidro (F02) ficava
para trás. Agora, para sair, é preciso ver **o poster E a porta de vidro**, em qualquer ordem:
- F01 vem sozinho, no diálogo de chegada;
- F02 vem na porta de vidro (o reflexo do cabelo pintado);
- F03 vem no poster.

Quem decide a saída é o nó **`SaidaDaMemoria`** (`scripts/memorias/saida_da_memoria.gd`), filho da
`memoria_1.tscn`. Toda vez que um diálogo termina, ele confere se as flags da lista **Precisa**
(`fragmento:F02` e `fragmento:F03`) já existem. Com as duas, chama `Memoria.sair()`. Com só uma,
a Marina pensa uma vez: "Ainda não. Tem mais coisa para lembrar aqui."
O efeito `"sair_memoria"` saiu do `memoria_1_loirinha.json`.

Para as próximas memórias, o mesmo nó serve: é só mudar a lista **Precisa** no Inspector.

## Exercícios
1. Abra `dados/fragmentos.json` e acrescente `["F05", "F09"]` em `"antes"`. Teste: agora a
   ordem F09, F05 dá contradição. Depois desfaça.
2. No `kahn()`, acrescente um `print(ordem)` antes do `return` e veja no Output a ordem que o
   Kahn encontrou para a sua linha do tempo.
3. Pergunta para a apresentação: por que um ciclo no mural significa uma contradição na
   história? (Resposta: ciclo = algo aconteceu antes de si mesmo.)
