#!/bin/sh
# testes.sh — harness do ARA 372 (sh puro, sem framework).
# Cada comando do núcleo GAP roda uma vez e várias verificações
# conferem trechos exatos da saída capturada (âncoras numéricas
# conferidas antes em Python puro, com permutações na mão).
# Sai com 0 se tudo passar, 1 se algo falhar.
set -u
DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DIR" || exit 1
BIN=./bin/ara372
TOTAL=0
FALHAS=0

# contem <nome> <saída> <trecho esperado>
contem() {
  TOTAL=$((TOTAL + 1))
  case "$2" in
    *"$3"*) ;;
    *)
      echo "FALHOU: $1 (não achei: $3)"
      FALHAS=$((FALHAS + 1))
      ;;
  esac
}

# confere_codigo <nome> <código esperado> <comando...>
confere_codigo() {
  nome=$1; esperado=$2; shift 2
  TOTAL=$((TOTAL + 1))
  "$@" >/dev/null 2>&1
  codigo=$?
  if [ "$codigo" -ne "$esperado" ]; then
    echo "FALHOU: $nome (código $codigo, esperado $esperado)"
    FALHAS=$((FALHAS + 1))
  fi
}

# --- versão e demo -------------------------------------------------
VERSAO=$($BIN --version)
contem "versão" "$VERSAO" "ARA 372 1.0.0"
DEMO=$($BIN demo)
DEMO2=$($BIN demo)
TOTAL=$((TOTAL + 1))
if [ "$DEMO" != "$DEMO2" ]; then
  echo "FALHOU: demo determinística"
  FALHAS=$((FALHAS + 1))
fi
contem "demo título" "$DEMO" "Teoria computacional de grupos em GAP"
contem "demo slogan" "$DEMO" "Colecionando simetrias, selo a selo"
contem "demo catálogo" "$DEMO" "S3=6, S4=24, S5=120, A4=12, A5=60, D8=8"
contem "demo catálogo 2" "$DEMO" "C6=6, Q8=8, V4=4, PSL(2,5)=60, SL(2,5)=120"
contem "demo classes S4" "$DEMO" "S4: 24 = 1 + 3 + 6 + 6 + 8"
contem "demo classes A5" "$DEMO" "A5: 60 = 1 + 12 + 12 + 15 + 20"
contem "demo normais S4" "$DEMO" "Subgrupos normais de S4 têm ordens 1, 4, 12, 24"
contem "demo A5 simples" "$DEMO" "Já A5 só tem 1, 60: é simples"
contem "demo sylow S4" "$DEMO" "em S4, n2=3 (ordem 8) e n3=4"
contem "demo sylow A5" "$DEMO" "em A5, n2=5, n3=10 e n5=6"
contem "demo centro D8" "$DEMO" "Z(D8) tem ordem 2"
contem "demo derivado" "$DEMO" "S4' = A4"
contem "demo perfeito" "$DEMO" "A5' = A5 (60): A5 é perfeito"
contem "demo sinal" "$DEMO" "Sinal em S4: 12 permutações pares, 12 ímpares"
contem "demo órbita pontos" "$DEMO" "24 = 4 x 6 (ação nos pontos)"
contem "demo órbita conjugação" "$DEMO" "24 = 6 x 4 (conjugação nas transposições)"
contem "demo burnside 2" "$DEMO" "6 desenhos"
contem "demo burnside 3" "$DEMO" "com 2 cores (48/8) e 21 com 3 cores (168/8)"
contem "demo psl" "$DEMO" "PSL(2,5) tem ordem 60 e é simples"
contem "demo sl centro" "$DEMO" "SL(2,5) tem ordem 120 e centro 2"

# --- grupos (catálogo) ---------------------------------------------
GRUPOS=$($BIN grupos)
contem "grupos S3" "$GRUPOS" "cat. 372.01  S3"
contem "grupos S4 classes" "$GRUPOS" "ordem 24 · classes 5 (1, 3, 6, 6, 8) · centro 1"
contem "grupos S5 classes" "$GRUPOS" "classes 7 (1, 10, 15, 20, 20, 24, 30)"
contem "grupos A4 normais" "$GRUPOS" "derivado 4 · normais 1, 4, 12"
contem "grupos A5 simples" "$GRUPOS" "expoente 30 · abeliano não · simples sim"
contem "grupos D8 centro" "$GRUPOS" "classes 5 (1, 1, 2, 2, 2) · centro 2"
contem "grupos C6 abeliano" "$GRUPOS" "normais 1, 2, 3, 6 · expoente 6 · abeliano sim"
contem "grupos V4" "$GRUPOS" "ordem 4 · classes 4 (1, 1, 1, 1) · centro 4"
contem "grupos SL classes" "$GRUPOS" "classes 9 (1, 1, 12, 12, 12, 12, 20, 20, 30) · centro 2"

# --- classes ---------------------------------------------------------
CLASSES_S4=$($BIN classes s4)
contem "classes S4 identidade" "$CLASSES_S4" "representante () · tamanho 1"
contem "classes S4 duplas" "$CLASSES_S4" "representante (1,2)(3,4) · tamanho 3"
contem "classes S4 transposições" "$CLASSES_S4" "representante (1,2) · tamanho 6"
contem "classes S4 3-ciclos" "$CLASSES_S4" "representante (1,2,3) · tamanho 8"
contem "classes S4 equação" "$CLASSES_S4" "Equação de classes: 24 = 1 + 3 + 6 + 6 + 8"
contem "classes S4 ordens" "$CLASSES_S4" "1 de ordem 1, 9 de ordem 2, 8 de ordem 3, 6 de ordem 4"
CLASSES_A5=$($BIN classes a5)
contem "classes A5 5-ciclos a" "$CLASSES_A5" "representante (1,2,3,4,5) · tamanho 12"
contem "classes A5 5-ciclos b" "$CLASSES_A5" "representante (1,2,3,5,4) · tamanho 12"
contem "classes A5 equação" "$CLASSES_A5" "Equação de classes: 60 = 1 + 12 + 12 + 15 + 20"
contem "classes A5 ordens" "$CLASSES_A5" "1 de ordem 1, 15 de ordem 2, 20 de ordem 3, 24 de ordem 5"
confere_codigo "classes selo inválido sai 2" 2 $BIN classes errado

# --- normais / sylow / ação / burnside ------------------------------
NORMAIS=$($BIN normais)
contem "normais S5" "$NORMAIS" "S5 (ordem 120): 1, 60, 120"
contem "normais A5" "$NORMAIS" "A5 (ordem 60): 1, 60"
contem "normais D8" "$NORMAIS" "D8 (ordem 8): 1, 2, 4, 4, 4, 8"
contem "normais SL" "$NORMAIS" "SL(2,5) (ordem 120): 1, 2, 120"
contem "normais escada" "$NORMAIS" "1 < V4 < A4 < S4"

SYLOW=$($BIN sylow)
contem "sylow A4" "$SYLOW" "A4 (ordem 12): n2=1 (ordem 4) · n3=4 (ordem 3)"
contem "sylow S4" "$SYLOW" "S4 (ordem 24): n2=3 (ordem 8) · n3=4 (ordem 3)"
contem "sylow A5" "$SYLOW" "A5 (ordem 60): n2=5 (ordem 4) · n3=10 (ordem 3) · n5=6 (ordem 5)"
contem "sylow S5" "$SYLOW" "S5 (ordem 120): n2=15 (ordem 8) · n3=10 (ordem 3) · n5=6 (ordem 5)"

ACAO=$($BIN acao)
contem "ação órbita" "$ACAO" "a órbita de 1 é 1, 2, 3, 4 (tamanho 4)"
contem "ação estabilizador" "$ACAO" "estabilizador de 1 tem ordem 6"
contem "ação conjugação" "$ACAO" "tem 6 elementos (todas as transposições)"
contem "ação D8" "$ACAO" "8 = 4 x 2"

BURNSIDE=$($BIN burnside)
contem "burnside ciclos" "$BURNSIDE" "ciclos por simetria 1, 1, 2, 2, 2, 3, 3, 4"
contem "burnside 2 cores" "$BURNSIDE" "2 + 2 + 4 + 4 + 4 + 8 + 8 + 16 = 48; órbitas = 48/8 = 6"
contem "burnside 3 cores" "$BURNSIDE" "órbitas = 168/8 = 21"
contem "burnside 4 cores" "$BURNSIDE" "órbitas = 440/8 = 55"

# --- cayley / simples -------------------------------------------------
CAYLEY=$($BIN cayley)
contem "cayley elementos" "$CAYLEY" "e=()  a=(1,2,3)  a²=(1,3,2)  b=(1,2)  ab=(2,3)  a²b=(1,3)"
contem "cayley ba" "$CAYLEY" "Note ba = a²b"
contem "cayley não abeliano" "$CAYLEY" "S3 não é abeliano"

SIMPLES=$($BIN simples)
contem "simples normais" "$SIMPLES" "únicos subgrupos normais têm ordens 1, 60"
contem "simples 59 subgrupos" "$SIMPLES" "achamos 59 subgrupos"
contem "simples distribuição" "$SIMPLES" "15 de ordem 2, 10 de ordem 3, 5 de ordem 4, 6 de ordem 5"
contem "simples psl" "$SIMPLES" "PSL(2,5) também tem ordem 60, normais 1, 60 e é simples: sim"
contem "simples isomorfo" "$SIMPLES" "PSL(2,5) é isomorfo a A5"

# --- gráfico e página ---------------------------------------------------
GRAFICO=$($BIN grafico)
TOTAL=$((TOTAL + 1))
if [ "$GRAFICO" != "$(cat assets/grafico.svg)" ]; then
  echo "FALHOU: grafico byte a byte com assets/grafico.svg"
  FALHAS=$((FALHAS + 1))
fi
contem "grafico svg" "$GRAFICO" "<svg xmlns="
contem "grafico título" "$GRAFICO" "Álbum de selos — classes de conjugação"
contem "grafico S4" "$GRAFICO" "S4 — equação de classes: 24 = 1 + 3 + 6 + 6 + 8"
contem "grafico A5" "$GRAFICO" "A5 — equação de classes: 60 = 1 + 12 + 12 + 15 + 20"

PAGINA=$($BIN pagina)
contem "página título" "$PAGINA" "ARA 372 — Teoria computacional de grupos em GAP"
contem "página slogan" "$PAGINA" "Colecionando simetrias, selo a selo"
contem "página carimbo" "$PAGINA" "COLECIONADO"
contem "página selo A5" "$PAGINA" "CAT. 372.05"
contem "página tabela S4" "$PAGINA" "<td>372.02</td><td>S4</td><td>24</td><td>1, 3, 6, 6, 8</td>"
contem "página formulário" "$PAGINA" "action=\"/api/grupo\""

# --- API JSON -----------------------------------------------------------
API_RESUMO=$($BIN api resumo)
contem "api resumo projeto" "$API_RESUMO" "\"projeto\":\"ARA 372\""
contem "api resumo porta" "$API_RESUMO" "\"porta\":3720"
contem "api resumo linguagem" "$API_RESUMO" "\"linguagem\":\"GAP\""
API_S4=$($BIN api grupo s4)
contem "api grupo s4" "$API_S4" "\"ordem\":24,\"classes\":[1, 3, 6, 6, 8],\"centro\":1"
contem "api grupo s4 normais" "$API_S4" "\"normais\":[1, 4, 12, 24]"
API_A5=$($BIN api grupo a5)
contem "api grupo a5 simples" "$API_A5" "\"simples\":true"
API_CLASSES=$($BIN api classes a5)
contem "api classes a5 equação" "$API_CLASSES" "\"equacao\":\"60 = 1 + 12 + 12 + 15 + 20\""
API_SYLOW=$($BIN api sylow a5)
contem "api sylow a5" "$API_SYLOW" "{\"p\":5,\"ordem\":5,\"n\":6}"
API_BURNSIDE=$($BIN api burnside 3)
contem "api burnside 3" "$API_BURNSIDE" "\"soma\":168,\"desenhos\":21"
API_SIMPLES=$($BIN api simples)
contem "api simples subgrupos" "$API_SIMPLES" "\"subgruposA5\":59"
confere_codigo "api grupo inválido sai 2" 2 $BIN api grupo errado
confere_codigo "api burnside inválido sai 2" 2 $BIN api burnside 9
confere_codigo "api rota desconhecida sai 3" 3 $BIN api nada
confere_codigo "comando desconhecido sai 1" 1 $BIN voar

AJUDA=$($BIN ajuda)
contem "ajuda" "$AJUDA" "Uso: ara372 <comando>"

echo "$((TOTAL - FALHAS))/$TOTAL testes passaram"
[ "$FALHAS" -eq 0 ]
