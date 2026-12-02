# Montagem, parte C — Capítulo 2: a biblioteca

Roteiro 2.1 a 2.6. Fragmentos F05, F08 e F09; **escolha 3** (Yasmin).

| Cena do roteiro | Onde | O que acontece |
|---|---|---|
| — | `porta_escada.tscn` | Com o cadeado aberto, **E** na grade leva à passarela. |
| 2.1 Passarela coberta | `cenas/cap2/passarela.tscn` | No meio do caminho, a Loira aparece atrás do vidro do Bloco D, levanta a cabeça e some. A biblioteca é o Bloco E (**E** na entrada). |
| 2.2 Biblioteca | `cenas/cap2/biblioteca.tscn` | **Primeira patrulha:** a Loira anda entre as estantes pelo grafo da Aula 6. **Catálogo** (fichário ao lado do balcão) → **carrinho de devolução** (à direita) → a ficha "vai se esconder onde?" (**F05**). Embaixo da mesa do meio dá para se esconder; na primeira vez, o rádio: "Respira devagar. Ela ouve até o coração." |
| 2.3 Memória 2 | `cenas/memorias/memoria_2.tscn` | Começa sozinha depois do carrinho. Como Marina: a mesa de trás (o "algodãozinho", **F09**) e a Helena escrevendo o bilhete (**F08**). Precisa ver as duas para voltar. |
| 2.4 Cabine de estudo | biblioteca, canto de cima à esquerda | Yasmin escondida. **Escolha 3** (+2, +1 ou −1). Ela entrega o **bilhete de Helena** (vai para as Notas e marca `pegou_bilhete_helena`) e passa a seguir a Bia. |
| 2.6 Saída dos fundos | biblioteca, porta de cima | Com a Yasmin junto, chegar perto da porta: a Loira para de frente para ela, "Com você também ninguém fez nada", e deixa passar. Chega no celular a foto do laboratório, mandada pelo Théo. |

**Arquivos novos:**
- cenas: `cenas/cap2/passarela.tscn`, `cenas/cap2/biblioteca.tscn`, `cenas/memorias/memoria_2.tscn`;
- diálogos: `dados/dialogos/cap2_*.json` e `memoria_2_*.json`;
- `scripts/objetos/aparece_com_flag.gd`.

**Mudaram:**
- `assets/cenarios/biblioteca_2026.png` e `biblioteca_1998.png`: escala ×2, proporcional à Bia;
- `cenas/fases/porta_escada.tscn`: a grade aberta leva à passarela (e a entrada `grade` para voltar);
- `scripts/objetos/puzzle_no_mapa.gd`:
  - **Precisa Flag**: o carrinho só abre depois do catálogo;
  - **Memoria Ao Resolver**: o carrinho abre a memória 2;
- `scripts/objetos/esconderijo.gd`: **Dialogo Primeira Vez**;
- `scripts/ui/caixa_dialogo.gd`: efeito `"mensagem"` (manda mensagem no celular).

## Testar
1. Feche o Godot, extraia o `montagem_c_capitulo2.zip` na pasta do projeto (substituir) e abra.
2. Jogo completo: **F5 → Novo jogo** e jogue até a porta da escada. Para ir direto: abra
   `cenas/cap2/passarela.tscn` e aperte **F6**.
3. Na passarela, ande para cima pelo caminho do meio: a Loira aparece no vidro à esquerda.
4. Na biblioteca: fichário (catálogo) → carrinho de devolução → memória 2 → cabine da Yasmin → porta dos fundos.
5. **Cuidado com a Loira:** lanterna apagada e andando devagar, ela não percebe. Se ela pegar a Bia, o jogo volta ao último save.

A porta dos fundos ainda diz "capítulo 3, na Aula 9". Ela vai levar ao laboratório na próxima parte.

## Como funciona

### A Loira no vidro (`aparece_com_flag.gd`)
Um `Sprite2D` da Loira, meio transparente, com duas flags:
- **Aparece** (`viu_loira_vidro`): o diálogo da passarela marca essa flag na fala em que ela aparece;
- **Some** (`loira_sumiu_vidro`): marcada na fala "quando o vidro clareia, ela não está mais lá".

O script só confere as duas a cada quadro, então a imagem aparece e some **no meio do diálogo**,
na fala certa.

### A patrulha na biblioteca
É a mesma `loira.tscn` da Aula 6, com **So Com Flag** vazio (ela aparece sempre). O nó `Grafo`
tem 14 pontos nos corredores entre as mesas e as estantes. As arestas são criadas sozinhas por
raios (Aula 6), e por isso não atravessam as estantes. O barulho da Bia e o erro no catálogo
(Aula 7) se espalham por esse grafo.

### Catálogo → carrinho → memória
Os dois são `puzzle_no_mapa.gd` (Aula 7):
- o catálogo marca `catalogo_ok`;
- o carrinho tem **Precisa Flag** = `catalogo_ok`. Antes disso a Bia só comenta que é "um carrinho cheio de livros esquecidos";
- resolvido o carrinho: F05, o pensamento da ficha e `Memoria.entrar(memoria_2)`. A memória espera o pensamento acabar.

### Memória 2 e a saída
`memoria_2.tscn` usa a **mesma geometria** da biblioteca (as duas imagens têm a mesma planta),
com **Como Marina** ligado. As silhuetas são os sprites dos amigos quase pretos, e a Helena é um
sprite esverdeado. O nó `SaidaDaMemoria` (Aula 8) pede F08 e F09 e, na volta, toca `cap2_volta_memoria.json`.

### O bilhete de Helena
Na escolha 3, o diálogo da Yasmin marca `pegou_bilhete_helena` e anota o bilhete. Na Aula 9, a
opção "Ler o bilhete de Helena" do confronto pode exigir essa flag (`"se": {"flag": "pegou_bilhete_helena"}`).
