# Aula 7 — O cadeado da escada (Cifra de César)

Roteiro, cena 1.5: a saída do bloco é uma grade com cadeado de quatro números. Ao lado,
um bilhete velho com letras embaralhadas, **"WUHV YHCHV"**. Cada letra andou três casas
no alfabeto; decifrado, o bilhete diz **"TRES VEZES"**. A senha é **0859**.

O roteiro não dizia como a Bia chega na senha, então o bilhete ganhou uma segunda linha,
também cifrada com a chave 3: **"CHUR RLWR FLQFR QRYH"** = "ZERO OITO CINCO NOVE".

| Requisito do GDD | Onde está |
|---|---|
| Comp 9 — aritmética modular: Cifra de César (mod 26) | `scripts/puzzles/cifra.gd` |
| Comp 9 — aritmética modular: discos do cadeado (depois do 9 vem o 0, mod 10) | `scripts/puzzles/tela_cadeado.gd` |
| Puzzle "cada um numa tela própria" (PLANO.md, etapa 7) | `scripts/puzzles/tela_puzzle.gd` |

**Arquivos novos:**
`scripts/puzzles/cifra.gd`, `tela_puzzle.gd`, `tela_bilhete.gd`, `tela_cadeado.gd`,
`scripts/objetos/bilhete_cifrado.gd`, `scripts/objetos/grade_cadeado.gd`.

**Mudou:** `cenas/fases/porta_escada.tscn`. O nó `Interagiveis/Grade` agora usa
`grade_cadeado.gd` e o `Interagiveis/Bilhete` usa `bilhete_cifrado.gd`.

## Testar
1. Abra o projeto no Godot normalmente; não precisa fazer mais nada.
   (Se aparecer o erro "Could not find type Cifra", use **Project → Reload Current Project**.)
2. Vá até a porta da escada (do corredor, saída de baixo).
3. **E no bilhete** → a Bia comenta → abre o bilhete. **← →** mudam a chave.
   Na chave **3** as duas linhas ficam legíveis, toca o som de acerto e a senha vai para
   as **Notas** do celular (Tab).
4. **E na grade** → abre o cadeado. **← →** escolhem o disco, **↑ ↓** giram, **E** tenta.
   Errar: o cadeado treme e o Medo sobe um pouco. **0859**: abre.
5. Com a grade aberta, **E** de novo leva para a próxima fase (veja "Ligar na próxima fase").

As duas telas **pausam o jogo** (igual ao celular): a Loira e o Medo param. **Esc** fecha.

---

## Como funciona

### A cifra (`cifra.gd`)
Cada letra vira um número (A = 0, B = 1, ..., Z = 25), anda `chave` casas e volta a ser letra.
O "resto da divisão por 26" faz o alfabeto dar a volta: depois do Z vem o A.

```
cifrar:    nova  = (letra + chave) mod 26        T(19) + 3 = 22 → W
decifrar:  letra = (nova  − chave) mod 26        C(2)  − 3 = −1 → 25 → Z
```

Cuidado com o **resto de número negativo**: em GDScript `-1 % 26` dá `-1`, e não `25`.
Por isso o código usa `posmod(-1, 26)`, que sempre devolve um valor entre 0 e 25.
Decifrar é só cifrar andando para trás (`_andar(texto, -chave)`).

O texto do bilhete **não está escrito cifrado no código**: `tela_bilhete.gd` guarda a
mensagem limpa (`MENSAGEM`) e cifra no `_ready` com `CHAVE_CERTA`. Para trocar o bilhete,
basta mudar essas duas constantes.

### As telas (`tela_puzzle.gd`)
`TelaPuzzle` é a base das telas de puzzle. Ela:
- é uma `CanvasLayer` (camada 6: acima do HUD, abaixo do celular);
- pausa o jogo e roda com `PROCESS_MODE_ALWAYS`;
- escurece o fundo e cria um `Panel`;
- fecha com Esc e avisa pelo sinal `fechou`.

Cada puzzle herda dela e só escreve `_montar(painel)` e `_tecla(event)`. Os próximos
puzzles do GDD (catálogo, carrinho de livros, painel binário, fila da cantina) podem
nascer do mesmo jeito.

### Quem abre as telas
- `BilheteCifrado` e `GradeComCadeado` herdam de `Interagivel`: ganham o "E", o
  "olhando para" e a memória entre fases, e só trocam o `interagir()`.
- A grade lembra que já foi aberta com a flag `usado:<fase>/<nó>:aberta` em `Historia`.
  Como `Historia` vai no save, a grade continua aberta depois de carregar o jogo.
- O bilhete marca `bilhete_escada_decifrado` e anota a senha no celular com `Celular.anotar()`.

## Ligar na próxima fase
No editor, selecione `Interagiveis/Grade` na `porta_escada.tscn` e preencha no Inspector:
- **Cena Destino**: a fase do outro lado da grade (pelo roteiro, a passarela que leva à biblioteca);
- **Entrada Destino**: o nome do `Marker2D` em `Entradas` daquela fase.

Enquanto a fase não existir, com a grade aberta a Bia só pensa
"A grade está aberta. A escada desce para o escuro."

**Senha diferente?** Mude **Senha** no Inspector da Grade e a segunda linha de `MENSAGEM`
no `tela_bilhete.gd`.

---

# Aula 7, parte 2 — Os outros cinco puzzles

Cada puzzle é uma tela que herda de `TelaPuzzle` e usa a estrutura de dados que o GDD pede.

| Puzzle (roteiro) | Arquivo | Requisito do GDD | Como resolve |
|---|---|---|---|
| Catálogo da biblioteca (2.2) | `tela_catalogo.gd` | Comp 8, tabela hash | `prateleira = código mod 7`. O livro 52 cairia na prateleira 3, mas não está lá. Errar derruba livros e faz barulho: a Loira ouve. |
| Carrinho de livros (2.2) | `tela_carrinho.gd` | Comp 6, pilha | Só sai o de cima. O livro da Marina está no fundo. |
| Painel de LEDs (3.3) | `tela_leds.gd` | Comp 9, binário | A tela não diz o número: a data do trote estava no papel do quadro de avisos (e nas Notas). 12 = 8 + 4 = `00001100`. |
| Rede de cabos (3.3) | `tela_cabos.gd` | Comp 1 e Comp 3, grafo e BFS | Caminho da tomada ao servidor sem cabo rompido, em 40 segundos. |
| Fila da cantina (4.2) | `tela_fila.gd` | Comp 7, fila (FIFO) | As horas apagaram: monta a fila do caixa pelas anotações; a fila (FIFO) dá a ordem de saída. |

**Arquivos novos:**
- `scripts/puzzles/tela_catalogo.gd`, `tela_carrinho.gd`, `tela_leds.gd`, `tela_cabos.gd`, `tela_fila.gd`;
- `scripts/objetos/puzzle_no_mapa.gd`: o objeto do mapa que abre um puzzle;
- `cenas/testes/teste_puzzles.tscn` e `scripts/testes/teste_puzzles.gd`.

**Mudou:**
- `scripts/personagens/bia.gd`: `fazer_barulho()`, um barulho de uma vez que a Loira ouve pelo grafo;
- `dados/dialogos/cap1_quadro.json`: o papel velho agora diz "quinta, 12 de março, meia-noite";
- `tela_puzzle.gd` ganhou o sinal `resolveu` e as funções `resolver()`, `errar()`, `bloco()`, `direcao()` e `confirmou()`;
- o cadeado agora usa `resolver()`.

## Testar
Abra `cenas/testes/teste_puzzles.tscn` e aperte **F6**. As setas escolhem o puzzle, **E** abre e **Esc** fecha.

| Puzzle | Teclas | Solução |
|---|---|---|
| Catálogo | ← → prateleira, E procura | prateleira **3** (52 mod 7 = 3). Errar faz barulho e sobe o Medo |
| Carrinho | ← → carrinho, E pega ou solta | Revista→2, Enciclopédia→3, Revista→3 (em cima da Enciclopédia), Atlas→2, pegar M. Duarte |
| LEDs | ← → LED, ↑ acende ou apaga, E envia | o trote foi dia **12**: acender o **8** e o **4** |
| Cabos | setas andam pelo cabo, E recomeça | o menor caminho tem 9 cabos; são 40 s, e nos últimos 10 as luzes piscam |
| Fila | ↑ ↓ aluno, E entra na fila, ← tira o último | pelas anotações: Paulo, Carla, Renato, Fábio, Marina, Helena |

**Dica: tecla H.** Cada puzzle tem 3 dicas, da mais leve à que quase entrega a resposta.
Aperte H de novo para a próxima. Cada dica sobe 1 de Medo: pedir ajuda tem um custo pequeno.
As dicas ficam na lista `dicas` no `_montar()` de cada puzzle, e o código está em `mostrar_dica()`
no `tela_puzzle.gd`.

Errar treme a tela e sobe um pouco o Medo. No carrinho, depois de 8 movimentos a patrulha
passa perto, o Medo sobe e os livros voltam para o começo.

## Como funciona

### Catálogo: hash com encadeamento
```gdscript
static func prateleira(codigo: int) -> int:
	return codigo % PRATELEIRAS          # a função de hash
...
estantes[prateleira(livro[0])].append(livro)   # o livro cai no "balde" e entra na lista
```
45 e 52 caem os dois na prateleira 3: é uma **colisão**. Por isso cada prateleira é uma lista
(encadeamento separado), igual ao `HashTable` do inventário. Procurar é: calcular o balde e
percorrer só a lista dele.

### Carrinho: pilha
Cada carrinho é um `Array` usado só pelo fim: `pop_back()` tira o de cima e `push_back()`
põe em cima. A regra "maior não vai em cima de menor" é a mesma da Torre de Hanói. Ela obriga
a empilhar a Revista em cima da Enciclopédia para liberar um carrinho para o Atlas.

### LEDs: binário
Cada LED vale `1 << n` (2 elevado a n). O valor é a soma dos acesos:
`0000 1100 = 8 + 4 = 12`.

### Cabos: lista de adjacência e BFS
`_criar_grafo()` monta `vizinhos[ponto] = [pontos ligados]`, sem os cabos rompidos. O jogador
só anda para um ponto que está na lista do atual. No fim, `menor_caminho()` faz uma **BFS**
(fila de pontos a visitar, `pop_front` / `append`) e compara o caminho do jogador com o menor.

### Fila: FIFO
O jogador monta a fila do caixa na ordem de chegada (`push_back` = enqueue, entra no fim).
Quando os 6 estão na fila, `_conferir()` testa as anotações. Se baterem, `_atender()` esvazia
a fila com `pop_front()` (dequeue, sai quem está na frente): a ordem de saída aparece sozinha,
e é a mesma da chegada. É exatamente o que o GDD pede, "saber quem foi o último a ver Marina".

### O barulho do catálogo
`bia.fazer_barulho(100)` guarda um barulho de uma vez. Na próxima vez que a Loira escuta
(`_ouvir()`, a cada 0,5 s), `bia.ruido()` devolve esse valor e ele se espalha pelo grafo com a
BFS com heap da Aula 6. Se chegar até ela, a Loira vem investigar a biblioteca.

### O tempo dos cabos
`_process()` da tela desconta o tempo (a tela roda mesmo com o jogo pausado). Abaixo de 10 s,
o painel escurece em quadros aleatórios, e as luzes "piscam". No zero: Medo +12 e o caminho recomeça.

## Pôr um puzzle num mapa
1. Na fase, crie um `Area2D` dentro de `Interagiveis`, com um `CollisionShape2D`.
2. Ponha o script `scripts/objetos/puzzle_no_mapa.gd`.
3. No Inspector, preencha:
   - **Puzzle**: qual tela abre;
   - **Texto**: o que a Bia pensa na primeira vez;
   - **Flag Ao Resolver**: ex. `achou_livro_marina`;
   - **Fragmento**: pelo roteiro, `F05` no carrinho e `F10` nos cabos; vai para o mural da Aula 8;
   - **Pensamento Ao Resolver**: ex. "Ela nunca devolveu o livro."

O objeto lembra que o puzzle foi resolvido, e isso vai no save.
A biblioteca, o laboratório e a cantina entram no jogo na Aula 9, e os puzzles vão para lá.
