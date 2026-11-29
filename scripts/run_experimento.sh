#!/usr/bin/env bash
set -euo pipefail

MOD_SRC="comparacoes/experimentos/memoria_runtime/ExperimentoMemoria.mod"
GO_SRC="comparacoes/experimentos/memoria_runtime/experimento_memoria.go"
MOD_BIN="/tmp/exp_modula2"
GO_BIN="/tmp/exp_go"

echo "=================================================================="
echo " AMBIENTE DE EXECUCAO"
echo "=================================================================="
echo "Sistema:  $(uname -srm)"
echo "Modula-2: $(gm2 --version | head -n 1)"
echo "Go:       $(go version)"
echo ""

echo "=================================================================="
echo " 1. COMPILACAO E ESCAPE ANALYSIS"
echo "=================================================================="
echo "[Modula-2] Compilando $MOD_SRC (-fpim -O2)..."
gm2 -fpim -O2 -o "$MOD_BIN" "$MOD_SRC"
echo "Compilacao Modula-2 concluida com sucesso."
echo ""

echo "[Go] Compilando $GO_SRC com diagnostico de Escape Analysis (-gcflags=-m)..."
go build -gcflags="-m" -o "$GO_BIN" "$GO_SRC" 2>&1 | grep "experimento_memoria.go" || true
echo ""

echo "=================================================================="
echo " 2. TAMANHO DE BINARIO, SECOES ELF E DEPENDENCIAS"
echo "=================================================================="
MOD_BYTES=$(stat -c%s "$MOD_BIN")
GO_BYTES=$(stat -c%s "$GO_BIN")
RATIO=$(awk "BEGIN { printf \"%.1f\", $GO_BYTES / $MOD_BYTES }")

ls -lh "$MOD_BIN" "$GO_BIN"
echo ""
echo "Razao de tamanho (Go / Modula-2): ${RATIO}x maior em Go"
echo ""
echo "--- Secoes ELF (size) ---"
size "$MOD_BIN" "$GO_BIN"
echo ""
echo "--- Dependencias dinamicas (ldd) ---"
echo "[Modula-2]"
ldd "$MOD_BIN" || true
echo "[Go]"
ldd "$GO_BIN" || true
echo ""

echo "=================================================================="
echo " 3. EXECUCAO SOB /usr/bin/time -v (200 ciclos x 1000 nos)"
echo "=================================================================="
echo "--- Executando Modula-2 ---"
/usr/bin/time -v "$MOD_BIN" 2> /tmp/time_mod.txt
echo ""
echo "--- Executando Go ---"
/usr/bin/time -v "$GO_BIN" 2> /tmp/time_go.txt
echo ""

echo "=================================================================="
echo " 4. RESUMO COMPARATIVO DE RECURSOS"
echo "=================================================================="
extract_metric() {
  local file="$1"
  local label="$2"
  grep -F "$label" "$file" | head -n 1 | awk -F': ' '{print $2}'
}

echo "Modula-2:"
echo "  - Tamanho do binario: ${MOD_BYTES} bytes"
echo "  - User time (s):      $(extract_metric /tmp/time_mod.txt 'User time (seconds)')"
echo "  - System time (s):    $(extract_metric /tmp/time_mod.txt 'System time (seconds)')"
echo "  - Elapsed time:       $(extract_metric /tmp/time_mod.txt 'Elapsed (wall clock) time')"
echo "  - Max RSS (KB):       $(extract_metric /tmp/time_mod.txt 'Maximum resident set size')"
echo ""
echo "Go:"
echo "  - Tamanho do binario: ${GO_BYTES} bytes"
echo "  - User time (s):      $(extract_metric /tmp/time_go.txt 'User time (seconds)')"
echo "  - System time (s):    $(extract_metric /tmp/time_go.txt 'System time (seconds)')"
echo "  - Elapsed time:       $(extract_metric /tmp/time_go.txt 'Elapsed (wall clock) time')"
echo "  - Max RSS (KB):       $(extract_metric /tmp/time_go.txt 'Maximum resident set size')"
