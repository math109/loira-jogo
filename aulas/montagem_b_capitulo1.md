# Montagem, parte B — Capítulo 1 completo

Roteiro 1.1 a 1.5. O capítulo 1 já tinha quase tudo:
- o corredor com o rádio;
- o quadro de avisos e a memória 1;
- a sala dos professores (save);
- o cadeado da escada.

Faltava a cena **1.4**: o Davi escondido na sala de aula, com a **escolha 2**.

| Cena do roteiro | O que entrou |
|---|---|
| 1.4 Sala de aula (D-13) | O Davi está encolhido no canto direito, atrás das cadeiras. **E** nele começa o diálogo e a **escolha 2** (+1, 0 ou −1). Em todas as opções ele levanta e passa a **seguir a Bia**. |
| 1.5 Porta da escada | Com o Davi junto, ao abrir o bilhete ele fala "Tem um padrão aqui. Soma, resto de 26." Quando o cadeado abre, o rádio do Seu Raimundo diz que a biblioteca fica do outro lado do pátio (e isso vai para as Notas). |

**Arquivos novos:**
- `scripts/personagens/seguidor.gd`: o amigo que acompanha a Bia;
- `scripts/objetos/some_com_flag.gd`: some com o Davi encolhido quando ele passa a seguir;
- `dados/dialogos/cap1_davi.json`: a cena 1.4 e a escolha 2;
- `dados/dialogos/cap1_cadeado_aberto.json`: a Bia e o rádio depois do cadeado.

**Mudaram:**
- `scripts/fases/fase.gd`:
  - cria os seguidores (flag `seguindo:davi`, `seguindo:yasmin`, `seguindo:theo`);
  - nova propriedade **Sem Seguidores**, para cenas onde os amigos já estão posicionados (o ritual, o confronto);
- `cenas/fases/sala_2026.tscn`: o Davi e o interagível dele;
- `scripts/objetos/bilhete_cifrado.gd` e `scripts/objetos/grade_cadeado.gd`: as falas do Davi e do rádio;
- `cenas/prologo/ritual.tscn`: **Sem Seguidores** ligado.

## Testar
1. Feche o Godot, extraia o `montagem_b_capitulo1.zip` na pasta do projeto (substituir) e abra.
2. Para testar rápido: abra `cenas/fases/sala_2026.tscn` e aperte **F6**. Ande até o canto direito,
   perto do armário, e aperte **E** no Davi.
3. Depois da escolha, ande: ele vem atrás. Saia da sala; no corredor, ele continua junto.
4. Vá até a porta da escada e abra o bilhete: quem fala é o Davi.
5. Para ver a escolha no relatório: Tab → nada muda (a Empatia é escondida); ela só aparece no final.

## Como funciona

### O Seguidor (`seguidor.gd`)
O amigo guarda o caminho da Bia numa **fila** de posições (FIFO, a mesma estrutura da fila
da cantina):
- a cada quadro em que a Bia anda, a posição dela **entra no fim** (`push_back`);
- a mais antiga **sai da frente** (`pop_front`) e vira a posição do amigo.

Como a fila tem 16 posições, ele anda sempre 16 passos atrás, pelo **mesmo caminho**. Por isso
contorna as paredes sem precisar de colisão nem de navegação. Se a Bia para, nada entra na
fila e ele para também.

A animação escolhe a linha da spritesheet pela direção do movimento (baixo, esquerda, direita,
cima) e alterna as colunas 1 e 2 para os passos.

### Quem cria os seguidores (`fase.gd`)
Em `_process`, a fase confere as flags `seguindo:<amigo>`. Se a flag existe e o seguidor ainda
não foi criado, ela cria um `Seguidor` com a textura do amigo. Como confere todo quadro, o Davi
aparece **na hora** em que a escolha termina, sem precisar mudar de fase. Nas memórias
(`como_marina`) e nas cenas com **Sem Seguidores**, ninguém segue.

### O Davi encolhido some (`some_com_flag.gd`)
O sprite parado do Davi na sala tem esse script com **Flag** = `seguindo:davi`. Quando a flag
aparece, ele se apaga (`queue_free`), e quem fica no lugar é o seguidor.
