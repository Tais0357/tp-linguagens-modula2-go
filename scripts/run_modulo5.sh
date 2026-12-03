# Executa so o modulo 5. Qualquer falha inesperada encerra com codigo != 0.
set -euo pipefail
export LC_ALL=C

raiz="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$raiz"
GO_BIN="${GO_BIN:-go}"
GM2_BIN="${GM2_BIN:-gm2}"
"$GO_BIN" version
"$GM2_BIN" --version | head -n 1
temporario="$(mktemp -d)"
trap 'rm -rf -- "$temporario"' EXIT

verificar() {
  local nome="$1" esperado="$2" observado="$3"
  if [[ "$observado" != "$esperado" ]]; then
    printf '[FALHA] %s: saida diferente da esperada\n' "$nome" >&2
    diff -u <(printf '%s\n' "$esperado") <(printf '%s\n' "$observado") || true
    exit 1
  fi
  printf '[OK] %s\n%s\n\n' "$nome" "$observado"
}

for conceito in Polimorfismo Genericos Sobrecarga Erros; do
  "$GM2_BIN" -fpim -o "$temporario/$conceito" "modula2/avancados/$conceito.mod"
  case "$conceito" in
    Polimorfismo) esperado=$'area = 9\narea = 12' ;;
    Genericos) esperado=$'inteiros = 20 10\ncaracteres = B A' ;;
    Sobrecarga) esperado=$'soma inteira = 5\nsoma real = 6.0' ;;
    Erros) esperado=$'resultado = 4\nerro = divisao por zero\nprograma continua' ;;
  esac
  observado="$("$temporario/$conceito")"
  verificar "Modula-2/$conceito" "$esperado" "$observado"
done

for conceito in polimorfismo genericos sobrecarga erros; do
  "$GO_BIN" build -o "$temporario/$conceito" "go/avancados/$conceito.go"
  case "$conceito" in
    polimorfismo) esperado=$'area = 9\narea = 12' ;;
    genericos) esperado=$'inteiros = 20 10\ncaracteres = B A\nmaior Nota = 9\nmaior real = 3.5\nmaior string = bia' ;;
    sobrecarga) esperado=$'soma inteira = 5\nsoma real = 6.0\nconcatenacao = Modula-2 e Go' ;;
    erros) esperado=$'resultado = 4\nerro = calcular: divisao por zero\nerrors.Is = true\nprograma continua\ndefer = limpeza\nrecover = falha demonstrativa\nchamador continua apos recover' ;;
  esac
  observado="$("$temporario/$conceito")"
  verificar "Go/$conceito" "$esperado" "$observado"
done

casos="comparacoes/experimentos/modulo5/casos"
for caso in sobrecarga constraint interface operador; do
  cp "$casos/$caso.go.txt" "$temporario/$caso.go"
  if "$GO_BIN" build -o "$temporario/rejeitado" "$temporario/$caso.go" > "$temporario/diagnostico" 2>&1; then
    printf '[FALHA] Go aceitou o caso invalido %s\n' "$caso" >&2
    exit 1
  fi
  case "$caso" in
    sobrecarga) padrao='redeclared' ;;
    constraint) padrao='does not satisfy' ;;
    interface) padrao='does not implement' ;;
    operador) padrao='invalid operation|operator.*not defined' ;;
  esac
  if ! grep -Eq "$padrao" "$temporario/diagnostico"; then
    cat "$temporario/diagnostico" >&2
    exit 1
  fi
  printf '[OK] Go rejeitou %s pelo motivo esperado\n' "$caso"
  cat "$temporario/diagnostico"
done

# SemSobrecarga fica fora da contagem: GM2 14.2 apresentou erro interno
# nesse fonte invalido. Veja a limitacao documentada no Experimento 2.
for caso in TipoIncompativel; do
  cp "$casos/$caso.mod.txt" "$temporario/$caso.mod"
  if "$GM2_BIN" -fpim -o "$temporario/rejeitado" "$temporario/$caso.mod" > "$temporario/diagnostico" 2>&1; then
    printf '[FALHA] Modula-2 aceitou o caso invalido %s\n' "$caso" >&2
    exit 1
  fi
  if grep -qi 'internal compiler error' "$temporario/diagnostico" || ! grep -Eq 'parameter mismatch|incompatible type' "$temporario/diagnostico"; then
    cat "$temporario/diagnostico" >&2
    exit 1
  fi
  printf '[OK] Modula-2 rejeitou %s pelo motivo esperado\n' "$caso"
  cat "$temporario/diagnostico"
done

