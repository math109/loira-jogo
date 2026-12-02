# Áudio, portas e volume — revisão final (Lara, 29/11)

Correções da semana livre na parte de level design e áudio. Nada de mecânica nova:
só som, volume e a opção de volume do menu.

## 1. Volume de cada fase (trilha equilibrada)

Antes, toda faixa de fundo estava em −8 dB, mas os arquivos têm alturas muito diferentes.
Medi a altura média (RMS) de cada arquivo e ajustei o `volume_db` do nó **Ambiente** de
cada fase para todas soarem no mesmo nível (~−26 dBFS):

| Arquivo | Altura do arquivo | volume_db no jogo |
|---|---|---|
| 02_ambiente_base | −17,9 | −8 |
| 03_tensao_camada_1 | −19,7 | −6 |
| 04_tensao_camada_2 | −16,8 | −9 |
| 05_perseguicao | −17,7 | −8 |
| 06_memoria_marina | −16,4 | −10 |
| 19_vento_noite | −20,8 | −5 |
| 15_lampada_zumbido (fundo do ritual) | −12,3 | −14 |
| música do menu | −18,2 | −8 |
| músicas dos finais | −18 a −21 | −5,5 a −7,5 (em `final.gd`) |

Sons de lugar (`AudioStreamPlayer2D`) que estavam altos demais: zumbido de lâmpada −10 dB,
ar-condicionado −6 dB, ônibus −6 dB.

**Regra:** para comparar sons, compare *arquivo + volume_db*. Um arquivo 6 dB mais alto
precisa de um volume_db 6 dB mais baixo.

## 2. Fases que ganharam som

| Fase | Antes | Agora |
|---|---|---|
| Hall do Bloco Antigo | só zumbido de lâmpada, alto, como música | música `03_tensao_camada_1` + zumbido 2D perto da escada |
| Corredor do banheiro | só zumbido, alto | música `04_tensao_camada_2` + zumbido + lâmpada piscando perto do banheiro |
| Subsolo | só pingos quase inaudíveis (−40 dB) | música `04_tensao_camada_2` + goteira 2D perto do aquecedor + zumbido da lâmpada |
| Cantina | só música | + freezer (`21_ar_condicionado`) perto da geladeira |

A música `04_tensao_camada_2`, que nunca tocava, agora marca a reta final (Cap. 5).

## 3. Som nas portas (`porta.gd`)

Toda porta agora tem som, sem precisar configurar nada:

- abrir → `portaAbrindo.mp3` (ou o que estiver em **Som Ao Abrir**)
- fechar → `portaFehcando.mp3`, 0,9 s depois, já na fase nova (ou **Som Ao Fechar**)
- trancada → `portaTrancando.mp3`, antes do pensamento da Bia (só nas portas com E)
- destrancou pela flag → `destrancandoPorta.mp3`
- portas automáticas (abrem ao encostar) também tocam: biblioteca, laboratório,
  guarita → cantina, cantina → pátio, pátio → hall, sala 2026 → corredor
- **Sem Som** marcado = passagem que não é porta. Está ligado em 4: saída de baixo do
  corredor, saída da porta da escada, volta da passarela e escada do subsolo

Cuidado no `.tscn`: uma propriedade do script (`sem_som = true`) precisa vir **depois**
da linha `script = ...` do nó, senão o Godot descarta o valor.

O som toca num player criado dentro do autoload `Transicao` (que roda com o jogo pausado
e nunca é apagado). Se ficasse na fase, seria cortado quando a tela escurece e a fase
antiga sai da árvore.

Também: o cadeado da grade toca `padlock.mp3` ao abrir, e o ponto seguro toca
`29_ponto_seguro.wav` ao salvar.

## 4. Passos por fase (`fase.gd`)

Novo campo na fase: **Som Dos Passos** e **Volume Dos Passos**. Vazio = concreto.
Subsolo, banheiro do ritual e banheiro do confronto usam `passosMolhados.mp3` a −11,5 dB
(o arquivo é 5,5 dB mais alto que o de concreto).

## 5. Volume no menu (`menu.gd`)

Opções agora tem três controles, um por **bus** de áudio (`default_bus_layout.tres`):

- **Volume geral** → bus Master (tudo)
- **Música** → bus Music (músicas e fundos das fases)
- **Efeitos** → bus SFX (passos, portas, Loira, menu)

Zero = mudo de verdade (`set_bus_mute`). Fica salvo em `user://opcoes.cfg`.

## Portas de mão única (de propósito)

Da guarita até o hall não dá para voltar: guarita → cantina → pátio → hall.
É a sequência da caça, e voltar quebraria a perseguição.

## Banheiro 1998 (memória 5)

Tem colisão só nas paredes porque a Marina não anda nessa cena: o script trava a
personagem (`bia.escondida = true`) e a única ação é bater na porta.

## Ônibus da memória 1 (campus 1998)

A Marina passava por cima do ônibus porque o fundo é uma imagem só. Agora tem:
- `Recortes/OnibusRecorte` (base 628): o ônibus é redesenhado na frente dela;
- `Moveis/Onibus`: colisão que para os pés dela em y≈468, para que só a cabeça
  apareça por cima do teto (sem isso ela sumia inteira atrás do ônibus).

## Para testar no editor
1. F6 em cada fase com **Debug → Visible Collision Shapes** ligado.
2. Ouvir cada fase com fone: se algo ainda estiver alto, ajuste o `volume_db` em passos de 2 dB.
3. Menu → Opções: zerar Música e conferir que os passos e as portas continuam tocando.
