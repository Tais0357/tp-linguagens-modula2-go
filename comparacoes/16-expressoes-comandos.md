# 16. Expressões × Comandos

## Visão Geral Comparativa

| Construção | Modula-2 | Go |
| :--- | :--- | :--- |
| **Atribuição (`:=` / `=`, `:=`)** | É estritamente um **comando** (não produz valor; `y := (x := 10)` é erro sintático) | É estritamente um **comando** (não produz valor; `if x = f(); ...` só funciona porque `if` aceita um *init statement* antes do `;`) |
| **Incremento / Decremento** | São **procedimentos padrão** (`INC(x)`, `DEC(x)`), ou seja, comandos sem valor de retorno | `x++` e `x--` são **comandos** (`IncDecStmt`), não expressões (`y := x++` e `++x` são proibidos) |
| **Condicional (`IF` / `if`)** | É exclusivamente um **comando**; não existe `IF` como expressão nem operador ternário `?:` | É exclusivamente um **comando**; não existe `if` como expressão nem operador ternário `?:` |
| **Blocos de código (`BEGIN..END` / `{..}`)** | Não produzem valor (ao contrário de linguagens funcionais ou Rust) | Não produzem valor |
| **Chamadas de subprogramas** | Procedimentos próprios são **comandos**; procedimentos-função são **expressões** (não podem ser chamados como comando sem usar o retorno) | Funções sem retorno são **comandos**; funções com retorno são **expressões** (mas Go permite descartar o retorno chamando-as como comando) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo mostram que **nenhuma das duas linguagens** permite encadear atribuições, usar condicionais como expressões ou embutir incrementos dentro de expressões maiores.

### Modula-2 (`modula2/controle/ExpressoesComandos.mod`)
```modula2
MODULE ExpressoesComandos;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

VAR
  x, a, b, maior: INTEGER;

PROCEDURE Max(p, q: INTEGER): INTEGER;
BEGIN
  IF p > q THEN
    RETURN p;
  ELSE
    RETURN q;
  END;
END Max;

BEGIN
  x := 10;
  INC(x);

  (* Construcoes invalidas em Modula-2 (comandos nao produzem valores):
     y := (x := 10);
     y := INC(x);
     maior := IF a > b THEN a ELSE b END;
  *)

  a := 15;
  b := 22;
  IF a > b THEN
    maior := a;
  ELSE
    maior := b;
  END;

  WriteString("x apos INC(x): "); WriteInt(x, 0); WriteLn;
  WriteString("maior via IF: "); WriteInt(maior, 0); WriteLn;
  WriteString("maior via Max(): "); WriteInt(Max(a, b), 0); WriteLn;
END ExpressoesComandos.
```

### Go (`go/controle/expressoes_comandos.go`)
```go
package main

import "fmt"

func maxVal(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func main() {
	x := 10
	x++ // IncDecStmt: comando, nao expressao

	// Construcoes invalidas em Go (comandos nao produzem valores):
	// y := (x = 10)
	// y := x++
	// maior := a > b ? a : b
	// maior := if a > b { a } else { b }

	a, b := 15, 22
	var maior int
	if a > b {
		maior = a
	} else {
		maior = b
	}

	fmt.Println("x apos x++:", x)
	fmt.Println("maior via if:", maior)
	fmt.Println("maior via maxVal():", maxVal(a, b))
}
```

**Saída esperada:**
* Em Modula-2: imprime `x apos INC(x): 11`, `maior via IF: 22` e `maior via Max(): 22`.
* Em Go: imprime `x apos x++: 11`, `maior via if: 22` e `maior via maxVal(): 22`.

---

## Análise Comparativa e Decisões de Projeto

### 1. Separação Estrita entre Expressões e Comandos (Convergência Wirth–Go)
* **Mecanismo:** Diferentemente de C (onde `=` e `++` são operadores em expressões) e de linguagens orientadas a expressões (como Scala, Haskell ou Rust, onde `if` e blocos `{ ... }` retornam valores), **tanto Modula-2 quanto Go separam rigidamente o que produz valor (expressão) do que produz efeito/controle de fluxo (comando)**. Em Go, inclusive `x++` e `x--` foram explicitamente rebaixados da categoria de expressões para comandos (`IncDecStmt`).
* **Decisão de projeto:** Ambas rejeitam expressões com efeitos colaterais embutidos porque construções como `a[i++] = b[++i]` ou `if (x = 0)` geram ambiguidades de ordem de avaliação, erros sutis de digitação (`=` em vez de `==`) e código difícil de ler.
* **Vantagem / Desvantagem / Trade-off:** Essa separação aumenta significativamente a **legibilidade** e a **confiabilidade** (elimina o bug clássico de atribuição dentro de `if` e garante que expressões de incremento não causem comportamento indefinido). Em contrapartida, reduz a **redigibilidade** em inicializações condicionais simples (exigindo declarar a variável antes do `if`/`else`, já que não há `if` como expressão).

### 2. Ausência Deliberada do Operador Ternário (`?:`)
* **Mecanismo:** Nenhuma das duas linguagens oferece um operador condicional ternário como `cond ? a : b`. Em ambas, escolhas condicionais devem ser escritas como comandos `IF ... ELSE ... END` / `if ... else` ou encapsuladas em uma função auxiliar.
* **Decisão de projeto:** Conforme documentado no FAQ oficial de Go, o operador ternário é omitido deliberadamente porque costuma ser abusado para construir expressões aninhadas impenetráveis; um `if-else` é mais longo, porém inequivocamente claro. Modula-2 segue a mesma filosofia minimalista de Wirth.
* **Vantagem / Desvantagem / Trade-off:** Maximiza a **legibilidade** e mantém a linguagem enxuta (sem duas formas sintáticas para decisões condicionais), sacrificando um pouco de concisão (**redigibilidade**) em atribuições de uma linha.

### 3. Assimetria na Chamada de Funções como Comando
* **Mecanismo:** Modula-2 impede que uma função (procedimento com tipo de retorno) seja chamada como comando isolado — seu valor precisa ser atribuído ou usado em uma expressão (exceto extensões não padrão). Go adota uma postura mais pragmática: permite chamar funções que retornam valores como se fossem comandos, descartando silenciosamente os resultados (comum em `fmt.Println(...)`, que retorna `(int, error)`).
* **Decisão de projeto:** Modula-2 priorizou rigor estático total sobre o retorno de funções. Go buscou ergonomia no uso de funções utilitárias que devolvem metadados opcionais (como número de bytes escritos), deixando a verificação explícita de retornos críticos para linters (`errcheck`) ou revisão de código.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 evita que um código de status retornado por uma função seja ignorado acidentalmente (maior **confiabilidade**), enquanto Go melhora a **redigibilidade** ao evitar descartes explícitos (`_, _ = fmt.Println(...)`) em chamadas triviais, aceitando o risco de erros ignorados quando o programador não verifica o retorno `error`.
