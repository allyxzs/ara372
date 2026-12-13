# ARA 372 — Teoria computacional de grupos em GAP

![logo](assets/logo.svg)

**Colecionando simetrias, selo a selo**

![demo](assets/demo.gif)

Um agente de teoria computacional de grupos escrito em **GAP** — o
sistema de álgebra computacional cujo nome já diz tudo (*Groups,
Algorithms and Programming*). Ele mantém um catálogo de onze grupos
clássicos e calcula, de verdade e na hora: ordens, classes de
conjugação e suas equações, centros, subgrupos derivados e normais,
números de Sylow contados conjugando subgrupos, ações e o teorema
órbita–estabilizador, o lema de Burnside colorindo o quadrado, a
tabela de Cayley de S3 e a simplicidade de A5 (com o disfarce
PSL(2,5) ao lado).

A identidade visual é a do **álbum de selos do colecionador**: cada
grupo é um selo com número de catálogo (`372.01`–`372.11`), valor
facial igual à ordem do grupo, cor de tinta própria e moldura
picotada; a página web é a folha do álbum, com o carimbo postal
**COLECIONADO** no canto. Sem gradientes, sem brilho: papel creme,
tinta e picote.

![print](assets/print.png)

## O que ele calcula

| Pergunta | Resposta do ARA 372 |
|---|---|
| Quais grupos estão no catálogo? | S3=6, S4=24, S5=120, A4=12, A5=60, D8=8, C6=6, Q8=8, V4=4, PSL(2,5)=60, SL(2,5)=120 (ordens calculadas). |
| Qual é a equação de classes de S4? | 24 = 1 + 3 + 6 + 6 + 8 (identidade, duplas transposições, transposições, 4-ciclos, 3-ciclos). |
| E a de A5? | 60 = 1 + 12 + 12 + 15 + 20 — os 24 5-ciclos, uma classe só em S5, partem-se em duas classes de 12 em A5. |
| Quais são os subgrupos normais de S4? | Só quatro, de ordens 1, 4, 12, 24: o trivial, o V4 das duplas transposições, o A4 e o próprio S4. |
| A5 é mesmo simples? | Sim: os únicos normais têm ordens 1 e 60. Enumerando por pares de geradores, A5 tem 59 subgrupos — nenhum próprio e não trivial é normal. |
| Quantos Sylow tem cada grupo? | S4: n2=3, n3=4. A5: n2=5, n3=10, n5=6. S5: n2=15, n3=10, n5=6. A4: n2=1 (o V4 é normal!), n3=4. |
| Quem tem centro não trivial? | D8 e Q8 (centro de ordem 2), C6 (6), V4 (4) e SL(2,5) (2). S3, S4, S5, A4, A5 e PSL(2,5) têm centro trivial. |
| E o subgrupo derivado? | S4′ = A4 (ordem 12), A4′ = V4 (ordem 4) e A5′ = A5 (ordem 60): A5 é perfeito, não tem quociente abeliano não trivial. |
| Órbita–estabilizador na prática? | S4 nos pontos: 24 = 4 × 6. S4 por conjugação nas transposições: 24 = 6 × 4. D8 nos vértices do quadrado: 8 = 4 × 2. |
| Quantos desenhos no quadrado? | Pelo lema de Burnside: 6 coloridas dos vértices com 2 cores (48/8), 21 com 3 cores (168/8) e 55 com 4 cores (440/8), a menos das 8 simetrias. |
| PSL(2,5) é um grupo novo? | Não: tem ordem 60, é simples, classes 1, 12, 12, 15, 20 — é o A5 disfarçado de matrizes. SL(2,5) tem ordem 120 e centro {I, −I}. |

![gráfico](assets/grafico.svg)

## Como rodar

Pré-requisito: GAP 4.12 (no Ubuntu 24.04: `sudo apt install gap`).
Só a biblioteca central é usada — nenhum pacote opcional do GAP é
necessário (o lançador passa `-A`, que nem carrega pacotes). O
lançador também aceita uma extração local dos pacotes em
`~/gap-ara372` (sem instalar nada no sistema; se houver um
`~/gap-ara372/workspace` salvo, a partida cai de ~2 s para ~0,4 s)
ou o caminho do binário em `$GAP_BIN`.

```sh
chmod +x bin/ara372
./bin/ara372 demo        # a página de apresentação do álbum
make test                # 93 verificações
make serve               # página do álbum em http://127.0.0.1:3720/
```

## Comandos

```text
$ ./bin/ara372 --version
ARA 372 1.0.0
```

```text
$ ./bin/ara372 demo
ARA 372 — Teoria computacional de grupos em GAP
Colecionando simetrias, selo a selo

[1] O catálogo (ordens calculadas): S3=6, S4=24, S5=120, A4=12, A5=60, D8=8,
    C6=6, Q8=8, V4=4, PSL(2,5)=60, SL(2,5)=120

[2] Equações de classes de conjugação:
    S4: 24 = 1 + 3 + 6 + 6 + 8  (5 classes)
    A5: 60 = 1 + 12 + 12 + 15 + 20  (5-ciclos: 12+12)

[3] Subgrupos normais de S4 têm ordens 1, 4, 12, 24:
    1, V4, A4 e S4. Já A5 só tem 1, 60: é simples,
    o selo raro do álbum.

[4] Sylow: em S4, n2=3 (ordem 8) e n3=4;
    em A5, n2=5, n3=10 e n5=6 — nenhum é 1,
    logo nenhum Sylow de A5 é normal.

[5] Centro e derivado: Z(D8) tem ordem 2; S4' = A4 (12),
    A5' = A5 (60): A5 é perfeito.
    Sinal em S4: 12 permutações pares, 12 ímpares.

[6] Órbita–estabilizador em S4: 24 = 4 x 6 (ação nos pontos)
    e 24 = 6 x 4 (conjugação nas transposições).

[7] Burnside no quadrado, a menos das 8 simetrias: 6 desenhos
    com 2 cores (48/8) e 21 com 3 cores (168/8).

[8] PSL(2,5) tem ordem 60 e é simples: é o A5 disfarçado
    de matrizes. SL(2,5) tem ordem 120 e centro 2.

Tudo isso é calculado pelo GAP, selo a selo.
```

Outros comandos: `grupos` (ficha de todos os selos), `classes
<chave>` (chaves: `s3 s4 s5 a4 a5 d8 c6 q8 v4 psl25 sl25`),
`normais`, `sylow`, `acao`, `burnside`, `cayley`, `simples`,
`grafico` (SVG no stdout), `pagina` (HTML no stdout), `api <rota>
[parâmetro]` (JSON) e `ajuda`.

```text
$ ./bin/ara372 classes a5
Classes de conjugação de A5 (alternado de 5 letras (o selo raro)), ordem 60

  representante () · tamanho 1 · ordem do elemento 1 · centralizador 60
  representante (1,2,3,4,5) · tamanho 12 · ordem do elemento 5 · centralizador 5
  representante (1,2,3,5,4) · tamanho 12 · ordem do elemento 5 · centralizador 5
  representante (1,2)(3,4) · tamanho 15 · ordem do elemento 2 · centralizador 4
  representante (1,2,3) · tamanho 20 · ordem do elemento 3 · centralizador 3

Equação de classes: 60 = 1 + 12 + 12 + 15 + 20
Distribuição das ordens dos elementos: 1 de ordem 1, 15 de ordem 2, 20 de ordem 3, 24 de ordem 5
```

```text
$ ./bin/ara372 sylow
Subgrupos de Sylow: ordem e número de conjugados n_p
(n_p contado conjugando o Sylow por todos os elementos)

  A4 (ordem 12): n2=1 (ordem 4) · n3=4 (ordem 3)
  S4 (ordem 24): n2=3 (ordem 8) · n3=4 (ordem 3)
  A5 (ordem 60): n2=5 (ordem 4) · n3=10 (ordem 3) · n5=6 (ordem 5)
  S5 (ordem 120): n2=15 (ordem 8) · n3=10 (ordem 3) · n5=6 (ordem 5)
```

```text
$ ./bin/ara372 cayley
Tabela de Cayley de S3, com a = (1,2,3) e b = (1,2)
elementos: e=()  a=(1,2,3)  a²=(1,3,2)  b=(1,2)  ab=(2,3)  a²b=(1,3)

           e    a  a²    b   ab a²b
     e     e    a  a²    b   ab a²b
     a     a  a²    e   ab a²b    b
   a²   a²    e    a a²b    b   ab
     b     b a²b   ab    e  a²    a
    ab    ab    b a²b    a    e  a²
  a²b  a²b   ab    b  a²    a    e
```

## Web e API

`make serve` sobe um despachante HTTP em Python (só stdlib,
`src/servidor.py`) escutando **só em 127.0.0.1:3720**. Ele não faz
matemática nenhuma: chama `bin/ara372 pagina|api ...` e devolve o
que o núcleo GAP gerou.

| Rota | Resposta |
|---|---|
| `GET /` | página do álbum em HTML (gerada pelo GAP) |
| `GET /api/resumo` | projeto, versão, porta, linguagem, chaves do catálogo |
| `GET /api/grupo?nome=s4` | ficha JSON de um selo |
| `GET /api/classes?nome=a5` | classes com representantes e centralizadores |
| `GET /api/sylow?nome=a5` | ordens e números n_p de Sylow |
| `GET /api/burnside?cores=3` | soma de Burnside e número de desenhos |
| `GET /api/simples` | A5, PSL(2,5) e SL(2,5) em JSON |

Parâmetro inválido → 400; rota desconhecida → 404; método diferente
de GET → 405.

```text
$ ./bin/ara372 api grupo a5
{"chave":"a5","nome":"A5","catalogo":"372.05","ordem":60,"classes":[1, 12, 12, 15, 20],"centro":1,"derivado":60,"normais":[1, 60],"expoente":30,"abeliano":false,"simples":true}
```

## Testes

```sh
make test
```

93 verificações em `tests/testes.sh` (sh puro): cada comando do
núcleo roda uma vez e os trechos exatos da saída são conferidos,
incluindo o `grafico` byte a byte contra `assets/grafico.svg`, os
códigos de saída de erro (1 comando desconhecido, 2 parâmetro
inválido, 3 rota de API desconhecida) e a demo determinística. As
âncoras numéricas (classes, centros, distribuições de ordens e
Burnside) foram conferidas independentemente em Python puro, com
permutações escritas à mão, antes de entrarem no álbum.

## Estrutura

```text
ara372/
├── bin/ara372            lançador (acha o GAP e passa os argumentos)
├── src/
│   ├── grupos.g          núcleo GAP: catálogo, classes, Sylow, Burnside
│   ├── main.g            CLI, demo, página HTML, gráfico SVG, API JSON
│   └── servidor.py       despachante HTTP (só stdlib, 127.0.0.1:3720)
├── tests/testes.sh       93 verificações
├── tools/make_gifs.py    gera demo.gif e print.png (PIL, 820x460)
├── assets/               logo.svg, grafico.svg, demo.gif, print.png
├── Makefile              build / test / demo / grafico / serve / clean
└── .github/workflows/ci.yml
```

## Ressalvas honestas

- **D8 ou D4?** Aqui D8 é o grupo diedral de **ordem 8** (simetrias
  do quadrado), a convenção do GAP (`DihedralGroup(8)`). Quem
  escreve D4 para o mesmo grupo está contando os lados do polígono.
  O álbum anota a ordem para ninguém brigar com o catálogo.
- **Sem pacotes opcionais.** Nada de `StructureDescription`/`IdGroup`
  (pedem a biblioteca de grupos pequenos) nem `Normalizer`/
  `AllSubgroups` em grupos grandes (pedem a biblioteca de grupos
  transitivos): o número de Sylow é contado conjugando o subgrupo
  por todos os elementos e deduplicando, e os 59 subgrupos de A5 são
  enumerados por pares de geradores. Assim, um `apt install gap`
  pelado basta.
- **O isomorfismo PSL(2,5) ≅ A5 é afirmado, não construído**: o
  agente mostra que os dois têm a mesma ordem, as mesmas classes e
  a mesma simplicidade, mas não exibe um isomorfismo explícito.
- **Partida do GAP.** Sem workspace salvo, cada comando leva ~2 s
  para o GAP carregar a biblioteca; com o workspace da extração
  local, ~0,4 s. Os testes rodam cada comando uma única vez por
  isso.
- Os argumentos chegam ao núcleo pela variável `ARA372_ARGS`,
  porque o GAP não entrega argv de forma portável para scripts;
  argumentos com espaços não são suportados (nenhum comando precisa).

## Licença

MIT — veja [LICENSE](LICENSE). © 2026 allyxzs.
