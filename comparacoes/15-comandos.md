# 15. Comandos

## Visão Geral Comparativa

| Categoria / Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Comandos de seleção** | `IF ... THEN ... ELSIF ... ELSE ... END` e `CASE ... OF ... ELSE ... END` (aceita subfaixas como `9..10` e nunca faz *fallthrough*) | `if` (permite *init statement* com escopo restrito ao bloco), `switch` (múltiplos valores, expressões arbitrárias, sem *fallthrough* padrão) e `select` (para *channels*) |
| **Comandos de repetição** | **4 estruturas distintas:** `FOR ... TO ... BY ... DO`, `WHILE ... DO`, `REPEAT ... UNTIL` e `LOOP ... END` | **1 única palavra-chave (`for`):** cobre forma clássica de 3 partes, forma condicional (`while`), laço infinito e `for ... range` |
| **Comandos de desvio e saída** | `EXIT` (sai do `LOOP` mais interno), `RETURN` e `HALT` (sem `goto`) | `break` e `continue` (com suporte a rótulos), `return`, `goto` (restrito ao escopo da função) e `defer` |
| **Delimitadores de bloco** | Palavras-chave finais sem `BEGIN` interno nos blocos de controle (`IF ... END`, `WHILE ... END`, `FOR ... END`) | Chaves obrigatórias `{ ... }` (mesmo para uma única instrução) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo comparam três categorias de comandos: **seleção**, **repetição** e **desvios/finalização de fluxo**.

### Modula-2 (`modula2/controle/Comandos.mod`)
```modula2
MODULE Comandos;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

VAR
  nota, i, k, n: INTEGER;

BEGIN
  (* 1. Comandos de selecao: IF/ELSIF e CASE com subfaixas (sem fallthrough) *)
  nota := 8;
  IF nota >= 9 THEN
    WriteString("IF: Excelente");
  ELSIF nota >= 7 THEN
    WriteString("IF: Aprovado");
  ELSE
    WriteString("IF: Reprovado");
  END;
  WriteLn;

  CASE nota OF
    9..10: WriteString("CASE: Conceito A");
  | 7..8:  WriteString("CASE: Conceito B");
  ELSE
    WriteString("CASE: Em recuperacao");
  END;
  WriteLn;

  (* 2. Comandos de repeticao: FOR, WHILE e REPEAT *)
  WriteString("FOR: ");
  FOR i := 1 TO 5 BY 2 DO
    WriteInt(i, 0); WriteString(" ");
  END;
  WriteLn;

  k := 2;
  WriteString("WHILE: ");
  WHILE k > 0 DO
    WriteInt(k, 0); WriteString(" ");
    DEC(k);
  END;
  WriteLn;

  n := 1;
  WriteString("REPEAT: ");
  REPEAT
    WriteInt(n, 0); WriteString(" ");
    INC(n);
  UNTIL n > 2;
  WriteLn;

  (* 3. Laco infinito controlado por EXIT *)
  n := 1;
  WriteString("LOOP: ");
  LOOP
    WriteInt(n, 0); WriteString(" ");
    IF n = 3 THEN EXIT END;
    INC(n);
  END;
  WriteLn;
END Comandos.
```

### Go (`go/controle/comandos.go`)
```go
package main

import "fmt"

func main() {
	// 1. Comandos de selecao: if com init statement e switch sem fallthrough
	if media := (8 + 10) / 2; media >= 9 {
		fmt.Println("if: Excelente")
	} else if media >= 7 {
		fmt.Println("if: Aprovado")
	} else {
		fmt.Println("if: Reprovado")
	}

	nota := 8
	switch nota {
	case 9, 10:
		fmt.Println("switch: Conceito A")
	case 7, 8:
		fmt.Println("switch: Conceito B")
	default:
		fmt.Println("switch: Em recuperacao")
	}

	// 2. Repeticao unificada com for (classico, condicional e range)
	fmt.Print("for classico: ")
	for i := 1; i <= 5; i += 2 {
		fmt.Print(i, " ")
	}
	fmt.Println()

	k := 2
	fmt.Print("for condicional: ")
	for k > 0 {
		fmt.Print(k, " ")
		k--
	}
	fmt.Println()

	fmt.Print("for range: ")
	for _, v := range []int{1, 2} {
		fmt.Print(v, " ")
	}
	fmt.Println()

	// 3. Laco infinito com break e defer ao final da funcao
	defer fmt.Println("defer: executado ao sair de main")

	n := 1
	fmt.Print("for infinito: ")
	for {
		fmt.Print(n, " ")
		if n == 3 {
			break
		}
		n++
	}
	fmt.Println()
}
```

**Saída esperada:**
* Em Modula-2: imprime `IF: Aprovado`, `CASE: Conceito B`, `FOR: 1 3 5 `, `WHILE: 2 1 `, `REPEAT: 1 2 ` e `LOOP: 1 2 3 `.
* Em Go: imprime `if: Excelente`, `switch: Conceito B`, `for classico: 1 3 5 `, `for condicional: 2 1 `, `for range: 1 2 `, `for infinito: 1 2 3 ` e, por último (ao encerrar `main`), `defer: executado ao sair de main`.

---

## Análise Comparativa e Decisões de Projeto

### 1. Seleção Segura: Fim do *Dangling Else* e do *Fallthrough* Implícito
* **Mecanismo:** Tanto Modula-2 quanto Go corrigiram duas fontes históricas de erros em comandos de seleção. Modula-2 fechou todo `IF` com `END` (eliminando o problema do *dangling else* presente em Pascal e C) e introduziu `ELSIF` para cadeias sem aninhamento. Go exige chaves `{ ... }` obrigatórias em todo `if`/`else`. Além disso, **ambas eliminam o *fallthrough* implícito** em seleção múltipla (`CASE` em Modula-2 e `switch` em Go só executam o ramo selecionado, exigindo em Go a palavra-chave explícita `fallthrough` quando desejado).
* **Decisão de projeto:** Tanto Wirth quanto os autores de Go consideraram que a economia de algumas teclas (omitir chaves ou `END`, ou omitir `break` entre casos) produzia bugs silenciosos graves em produção.
* **Vantagem / Desvantagem / Trade-off:** Ganha-se substancialmente em **confiabilidade** e **modificabilidade** (adicionar ou reordenar linhas em um bloco condicional nunca altera o fluxo por acidente). A desvantagem é uma leve perda de concisão (**redigibilidade**) em blocos simples de uma única linha.

### 2. Repetição: Especialização (`FOR`/`WHILE`/`REPEAT`/`LOOP`) vs. Unificação (`for`)
* **Mecanismo:** Modula-2 oferece quatro comandos especializados: `FOR` (iteração contada com passo constante `BY`), `WHILE` (pré-condição), `REPEAT ... UNTIL` (pós-condição) e `LOOP ... EXIT` (laço com saída no meio). Go adota o minimalismo extremo: **existe apenas o comando `for`**, que se adapta a iteração contada (`for i := 0; i < n; i++`), pré-condicional (`for cond`), infinita (`for {}`) e sobre coleções/canais (`for k, v := range col`).
* **Decisão de projeto:** Modula-2 seguiu a tradição estruturada dos anos 1970, tornando explícita na sintaxe a intenção de cada tipo de laço (e permitindo ao compilador otimizar o `FOR` restrito). Go decidiu reduzir o número total de palavras-chave da linguagem para 25 e unificar o modelo mental de repetição.
* **Vantagem / Desvantagem / Trade-off:** Os quatro laços de Modula-2 favorecem a **legibilidade** da intenção (um `FOR` nunca altera manualmente o passo de iteração de forma arbitrária) e facilitam análises estáticas de terminação simples. A unificação do `for` em Go eleva a **ortogonalidade** e a **facilidade de aprendizado**, além de integrar iteração sobre `slices`, `maps`, `strings` UTF-8 e `channels` com `range`.

### 3. Comandos de Desvio e Gerenciamento de Saída (`EXIT` vs. `break` / `defer`)
* **Mecanismo:** Modula-2 proibiu `goto` e adotou apenas `EXIT` (restrito a sair do `LOOP` envolvente) e `RETURN` (para encerrar procedimentos), mantendo o fluxo estritamente estruturado. Go permite `break` e `continue` com rótulos (para laços aninhados), mantém um `goto` restrito (não pode pular declarações de variáveis nem entrar em blocos) e introduz **`defer`**, que agenda a execução de uma chamada para o momento em que a função atual retorna.
* **Decisão de projeto:** Nos anos 1970, a cruzada pela programação estruturada via o `goto` como prejudicial em qualquer contexto; em Modula-2, `LOOP ... EXIT` cobria saídas antecipadas sem perder a estrutura. Em Go, `defer` foi criado especificamente para resolver o problema prático de esquecer de fechar arquivos ou liberar *locks* em funções com múltiplos pontos de `return`.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 mantém o fluxo de controle extremamente previsível (**legibilidade**), mas obriga a duplicar código de limpeza (como fechar arquivos) antes de cada `RETURN`. O `defer` de Go melhora drasticamente a **confiabilidade** e a **modificabilidade** na liberação de recursos, ao custo de uma pequena sobrecarga de registro em tempo de execução.
