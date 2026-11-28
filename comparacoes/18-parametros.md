# 18. Parâmetros

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Parâmetros formais vs. reais** | Formais declarados na assinatura do `PROCEDURE` (`a, b: INTEGER`); reais/argumentos passados na chamada | Formais declarados na assinatura da `func` (`a, b int`); reais/argumentos passados na chamada |
| **Correspondência posicional** | **Exclusivamente posicional** (ordem e tipo estritos) | **Exclusivamente posicional** (ordem e tipo estritos) |
| **Parâmetros nomeados** | **Não suporta** | **Não suporta** |
| **Valores *default* (padrão)** | **Não suporta** | **Não suporta** |
| **Parâmetros de tamanho variável / flexível** | ***Open array parameters*** (`a: ARRAY OF T`), indexados sempre de `0` até `HIGH(a)` independentemente dos limites originais do array | **Parâmetros variádicos** (`valores ...T`), recebidos internamente como um `slice` `[]T` (podem receber 0 ou $N$ argumentos, ou um *slice* com `s...`) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo mostram a correspondência estritamente posicional nas duas linguagens e comparam os mecanismos de flexibilidade de argumentos: ***open arrays*** em Modula-2 contra **parâmetros variádicos** em Go.

### Modula-2 (`modula2/subprogramas/Parametros.mod`)
```modula2
MODULE Parametros;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

(* Open array parameter: aceita arrays de qualquer tamanho e faixa de indice *)
PROCEDURE Somar(a: ARRAY OF INTEGER): INTEGER;
VAR
  i: CARDINAL;
  soma: INTEGER;
BEGIN
  soma := 0;
  FOR i := 0 TO HIGH(a) DO
    soma := soma + a[i];
  END;
  RETURN soma;
END Somar;

VAR
  v1: ARRAY [0..2] OF INTEGER;
  v2: ARRAY [1..4] OF INTEGER;

BEGIN
  v1[0] := 10; v1[1] := 20; v1[2] := 30;
  v2[1] := 5;  v2[2] := 15; v2[3] := 25; v2[4] := 35;

  (* Correspondencia estritamente posicional (sem nomeados ou valores default) *)
  WriteString("Somar(v1) = "); WriteInt(Somar(v1), 0); WriteLn;
  WriteString("Somar(v2) = "); WriteInt(Somar(v2), 0); WriteLn;
END Parametros.
```

### Go (`go/subprogramas/parametros.go`)
```go
package main

import "fmt"

// Parametro variadico: recebe zero ou mais argumentos empacotados em um slice
func somar(valores ...int) int {
	total := 0
	for _, v := range valores {
		total += v
	}
	return total
}

func main() {
	// Correspondencia estritamente posicional (sem nomeados ou valores default)
	fmt.Println("somar(10, 20, 30) =", somar(10, 20, 30))

	nums := []int{5, 15, 25, 35}
	fmt.Println("somar(nums...) =", somar(nums...))
}
```

**Saída esperada:**
* Em Modula-2: imprime `Somar(v1) = 60` e `Somar(v2) = 80`.
* Em Go: imprime `somar(10, 20, 30) = 60` e `somar(nums...) = 80`.

---

## Análise Comparativa e Decisões de Projeto

### 1. Rejeição Compartilhada a Parâmetros Nomeados e Valores *Default*
* **Mecanismo:** Tanto Modula-2 quanto Go exigem que todo argumento na chamada corresponda **por posição** exata ao parâmetro formal na definição do subprograma. Nenhuma das duas permite omitir argumentos por meio de valores *default* nem passá-los fora de ordem por nome (`f(b = 2, a = 1)`).
* **Decisão de projeto:** Ambas priorizaram assinaturas de função simples, inequívocas e fáceis de analisar estaticamente sem ambiguidades de resolução de chamadas. Em Go, quando há muitas configurações opcionais, a convenção idiomática usa uma `struct` de opções (cujos campos omitidos assumem automaticamente seus *zero values*) ou o padrão *functional options*.
* **Vantagem / Desvantagem / Trade-off:** Garante alta **legibilidade** da assinatura real no ponto de chamada (todos os argumentos estão visíveis) e simplicidade do compilador, mas reduz a **redigibilidade** e a ergonomia em APIs com muitos parâmetros opcionais (em comparação com Python ou Kotlin).

### 2. *Open Array Parameters* (Modula-2) vs. *Slices* e Parâmetros Variádicos (Go)
* **Mecanismo:** Em Pascal clássico, o tamanho fazia parte do tipo do parâmetro, impedindo escrever uma única função `Somar` que aceitasse vetores de tamanhos diferentes. Wirth resolveu isso em Modula-2 criando os ***open array parameters*** (`ARRAY OF T`), nos quais o compilador passa implicitamente o endereço e o limite superior (`HIGH(a)`), reindexando o vetor de `0` a `HIGH(a)`. Go resolve o problema de coleções de tamanho variável diretamente com **`slice`** (`[]T`, que já carrega ponteiro, comprimento e capacidade) e adiciona **parâmetros variádicos** (`...T`) para aceitar número arbitrário de argumentos avulsos ou a expansão de um *slice* (`nums...`).
* **Decisão de projeto:** Modula-2 precisava contornar a rigidez de arrays de tamanho estático apenas na fronteira de procedimentos, sem introduzir vetores dinâmicos na linguagem inteira. Go generalizou o conceito no tipo `slice` de primeira classe e ofereceu `...T` como açúcar sintático sobre ele.
* **Vantagem / Desvantagem / Trade-off:** O *open array* de Modula-2 preserva a alocação estática no chamador e aumenta a **reusabilidade** de subprogramas sem custo de *heap*, mas restringe a flexibilidade (só existe como parâmetro, não como variável local). Os *slices* e parâmetros variádicos de Go oferecem muito mais **ortogonalidade** e **redigibilidade**, ao custo de possível alocação dinâmica na criação do *slice* subjacente.
