#!/usr/bin/env bash
set -euo pipefail

echo "=================================================================="
echo " EXECUCAO DOS EXEMPLOS EM GO"
echo "=================================================================="
while IFS= read -r -d '' gofile; do
  echo "--- go run $gofile ---"
  go run "$gofile"
  echo ""
done < <(find go -type f -name '*.go' -print0 | sort -z)

echo "=================================================================="
echo " COMPILACAO E EXECUCAO DOS EXEMPLOS EM MODULA-2"
echo "=================================================================="
while IFS= read -r -d '' modfile; do
  modname=$(grep -m1 -E '^\s*MODULE\s+[A-Za-z0-9_]+' "$modfile" | sed -E 's/^\s*MODULE\s+([A-Za-z0-9_]+).*/\1/')
  if [ -z "$modname" ]; then
    echo "[AVISO] Nome de modulo nao encontrado em $modfile"
    continue
  fi

  tmp_src="/tmp/${modname}.mod"
  tmp_bin="/tmp/${modname}_bin"
  cp "$modfile" "$tmp_src"

  echo "--- gm2 $modfile (MODULE $modname) ---"
  if grep -qE 'FROM\s+Strings\s+IMPORT' "$modfile"; then
    if gm2 -flibs=m2iso,m2pim,m2log,m2cor -o "$tmp_bin" "$tmp_src"; then
      "$tmp_bin"
    else
      echo "[AVISO] Falha ao compilar $modfile com bibliotecas estendidas (verifique dialeto Strings)."
    fi
  else
    if gm2 -fpim -o "$tmp_bin" "$tmp_src"; then
      "$tmp_bin"
    else
      echo "[AVISO] Falha ao compilar $modfile."
    fi
  fi
  echo ""
done < <(find modula2 -type f -name '*.mod' -print0 | sort -z)
