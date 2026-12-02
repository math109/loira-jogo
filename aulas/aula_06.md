# Aula 6 — A Loira

Depois da primeira memória (flag `viu_memoria_1`), a Loira aparece no corredor. Ela segue
a máquina de estados do GDD: **Patrulha → Investigação (ouviu barulho) → Caça (viu a Bia)
→ Recuo (a Bia sumiu ou se escondeu bem)**. Se encostar na Bia: "Ela te encontrou." e o
jogo volta para o último save.

| Requisito do GDD | Onde está |
|---|---|
| Comp 1 — grafo com lista de adjacência, arestas com peso (distância) | `scripts/loira/grafo.gd` (`vizinhos`) |
| Comp 2 — BFS com custo e fila de prioridade (heap): o ruído | `grafo.gd`, `propagar_ruido()` e a classe `Heap` |
| Comp 3 — A* com heurística euclidiana, recalculado a cada 0,25 s | `grafo.gd`, `caminho_a_estrela()`; `loira.gd`, estado CACA |
| Comp 9 — probabilidade: chance de vistoriar o esconderijo | `loira.gd`, `_perdeu_a_bia()` |
| CG 2 — produto escalar: o cone de visão dela | `loira.gd`, `_ve_a_bia()` |
| Debug para ver nós e caminhos | **F4** |

**Arquivos novos:** `scripts/loira/grafo.gd`, `scripts/loira/loira.gd`, `cenas/personagens/loira.tscn`,
`scripts/objetos/esconderijo.gd`.
**Mudaram:** `cenas/fases/teste_corredor.tscn` (nó `Grafo` com 28 pontos, a `Loira` e o
esconderijo `EmbaixoDoBanco`) e `scripts/personagens/bia.gd` (`ruido()`, `escondida`).

## Testar
1. Extraia o zip na pasta do projeto (substituir). Não tem autoload novo.
2. F5 → Novo jogo → quadro de avisos → termine a memória. Quando o rádio acabar, a Loira aparece.
3. **F4** mostra o grafo (azul) e o caminho dela (vermelho).

| Faça | O que acontece |
|---|---|
| Ande agachada (sem lanterna) | silêncio: ela só patrulha |
| Corra, ou ande com a lanterna ligada | barulho: se chegar até ela, ela vem investigar |
| Fique no campo de visão dela | ela caça, mais rápida que você andando |
| Lanterna ligada | ela te vê de mais longe (a luz denuncia) |
| Corra para longe | ela vai até onde te viu por último; sem te achar, recua |
| **E no banco** (embaixo do banco) | a Bia se esconde; se a Loira estava caçando ali perto, ela pode vistoriar |
| Deixe ela encostar | tela vermelha e volta para o último save |

---

## Como funciona

### O grafo (Comp 1)
Cada `Marker2D` dentro do nó `Grafo` é um **vértice**. As **arestas** são criadas sozinhas:
dois vértices se ligam se estão a até 150 px e um **raio** entre eles não bate em parede nem
móvel. O **peso** de cada aresta é a distância em pixels. O resultado é a lista de adjacência:

```
vizinhos[3] = [2, 4, 11, 12]   → do ponto 3 dá para ir direto ao 2, 4, 11 ou 12
```

### O ruído: BFS com custo e heap (Comp 2)
A cada meio segundo, a Bia faz barulho (`bia.ruido()`):

| Ação | Barulho |
|---|---|
| correndo | 100 |
| andando | 35 |
| agachada ou parada | 0 |
| lanterna ligada | + 25 |

O barulho nasce no vértice da Bia e anda pelas arestas, perdendo `0,35` por pixel. Uma
**fila de prioridade** (um **heap**) sempre tira o vértice mais barato de alcançar, então cada
vértice recebe a maior intensidade possível. Se o barulho chega no vértice da Loira, ela vai ao
**vértice de maior intensidade** (onde a Bia estava).

O heap é uma árvore guardada num array: o pai de `i` fica em `(i-1)/2`, os filhos em `2i+1` e
`2i+2`, e o menor sempre fica no índice 0. Inserir e tirar custam O(log n).

### A caça: A* (Comp 3)
A cada **0,25 s**, o A* calcula o caminho até a Bia (ou até onde ela foi vista por último):
`f = g + h`, com `g` = quanto já andou e `h` = distância em linha reta.
Depois o caminho é **"puxado"**: os pontos que ficaram para trás, quando ela já enxerga o
seguinte, são pulados. Sem isso, ela voltava um passo a cada recálculo.

### Cone de visão (CG 2)
`direcao.dot(ate_bia.normalized()) >= cos(55°)`, a até 140 px (210 px com a lanterna
ligada), e um raio confere se tem parede no meio. Escondida, a Bia não é vista.

### Esconderijo e vistoria (Comp 9)
Se a Loira perde a Bia de vista e a Bia está escondida a menos de 70 px, ela vistoria:

```
chance = 0,10 + Medo/100 × 0,5 + tempo parada × 0,04   (no máximo 0,9)
```

`randf() < chance` → ela abre o esconderijo e te pega. Senão, ela recua. Quanto mais medo
e mais tempo parada no mesmo lugar, mais arriscado.

### Recuo
Ela vai até o vértice **mais longe da Bia** (BFS por saltos) e passa 2,5 s sem caçar antes
de voltar a patrulhar.

## Exercícios
1. No Inspector da Loira, mude **Perda Do Ruido** para 0,2. Ela passa a ouvir de mais longe?
2. Com F4, apague um ponto do `Grafo` no meio do corredor. O que muda nas arestas?
3. Mude **Intervalo Caca** para 1,0. A caça fica mais "burra"?
4. Desafio: coloque a Loira e um esconderijo na `porta_escada.tscn`.
