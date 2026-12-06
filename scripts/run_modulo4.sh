#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C.UTF-8
export GOTOOLCHAIN=local

raiz="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$raiz"
artefatos="$(mktemp -d)"
trap 'rm -rf -- "$artefatos"' EXIT

printf 'Bloco 4 — tópicos 21 a 25\n'
gm2 --version | sed -n '1p'
go version

for par in \
  '21 modula2/subprogramas/Abstracao.mod go/subprogramas/abstracao.go' \
  '22 modula2/tipos/TADPilha.mod go/tipos/tad_pilha.go' \
  '23 modula2/escopo/Encapsulamento.mod go/escopo/encapsulamento.go' \
  '24 modula2/escopo/Modularizacao.mod go/escopo/modularizacao.go'; do
  read -r topico fonte_modula fonte_go <<< "$par"
  printf '\n--- %s | Modula-2 | %s ---\n' "$topico" "$fonte_modula"
  gm2 -fpim -o "$artefatos/exemplo-modula2" "$fonte_modula"
  "$artefatos/exemplo-modula2"

  printf '\n--- %s | Go | %s ---\n' "$topico" "$fonte_go"
  go build -o "$artefatos/exemplo-go" "$fonte_go"
  "$artefatos/exemplo-go"
done

printf '\n--- 25 | Modula-2 | compilação separada ---\n'
(
  cd exemplos/compilacao-separada/modula2
  gm2 -fpim -c Aritmetica.mod -o "$artefatos/Aritmetica.o"
  gm2 -fpim -c -fscaffold-main CompilacaoSeparada.mod -o "$artefatos/CompilacaoSeparada.o"
  gm2 -fpim "$artefatos/CompilacaoSeparada.o" "$artefatos/Aritmetica.o" -o "$artefatos/exemplo-modula2"
  "$artefatos/exemplo-modula2"
)

printf '\n--- 25 | Go | compilação separada ---\n'
(
  cd exemplos/compilacao-separada/go
  go build -o "$artefatos/aritmetica.a" ./aritmetica
  go build -o "$artefatos/exemplo-go" .
  "$artefatos/exemplo-go"
)
