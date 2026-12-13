# Makefile do ARA 372 — Teoria computacional de grupos em GAP.
# O núcleo é interpretado (src/main.g + src/grupos.g); "build" só
# confere que o GAP responde. O lançador acha o GAP em $GAP_BIN,
# em ~/gap-ara372 (extração local) ou no PATH.

.PHONY: build test demo grafico serve clean

build:
	./bin/ara372 --version

test:
	sh tests/testes.sh

demo:
	./bin/ara372 demo

grafico:
	./bin/ara372 grafico > assets/grafico.svg

serve:
	python3 src/servidor.py 3720

clean:
	rm -rf src/__pycache__ tools/__pycache__
