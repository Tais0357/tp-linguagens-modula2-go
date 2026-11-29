# 14. Expressões

## Visão Geral Comparativa

| Categoria / Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Expressões aritméticas** | Separa divisão inteira (`DIV`, `MOD`) de divisão real (`/`). Proíbe mistura implícita entre `INTEGER`, `CARDINAL` e `REAL` | Usa `/` para ambos (divisão inteira se operandos forem inteiros; real se forem ponto flutuante) e `%` para resto inteiro. Sem coerções implícitas |
| **Expressões relacionais e booleanas** | Operadores `=`, `#` (ou `<>`), `<`, `<=`, `>`, `>=` e booleanos `NOT`, `AND` (ou `&`), `OR` com avaliação em **curto-circuito** | Operadores `==`, `!=`, `<`, `<=`, `>`, `>=` e lógicos `!`, `&&`, `||` com avaliação em **curto-circuito** |
| **Níveis de precedência** | **4 níveis** (herança de Pascal: `AND` tem precedência de `*` e maior que `<`, obrigando parênteses em `(a < b) AND (b < 20)`) | **5 níveis** binários (unários acima de `* / % << >> & &^` > `+ - \| ^` > `== != < <= > >=` > `&&` > `||`) |
| **Expressões de conjuntos / *bitwise*** | Operações nativas sobre `SET`/`BITSET`: união (`+`), interseção (`*`), diferença (`-`), diferença simétrica (`/`) e pertinência (`IN`) | Não possui tipo `SET`; oferece operadores *bitwise* completos sobre inteiros (`&`, `\|`, `^`, `<<`, `>>` e `&^` *bit clear*) |
| **Conversões em expressões** | Sempre explícitas via funções padrão (`FLOAT`, `TRUNC`, `VAL`, `ORD`, `CHR`) | Sempre explícitas via sintaxe `Tipo(expr)` (ex.: `float64(a)`) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo comparam três categorias de expressões estudadas na disciplina: **aritméticas**, **relacionais/booleanas** (destacando precedência e curto-circuito) e **conjuntos/*bitwise***.

### Modula-2 (`modula2/controle/Expressoes.mod`)
```modula2
MODULE Expressoes;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;
FROM RealInOut IMPORT WriteReal;

VAR
  a, b, quoc, resto: INTEGER;
  divReal: REAL;
  s1, s2, uniao, inter: BITSET;

BEGIN
  (* 1. Expressoes aritmeticas: DIV/MOD (inteiros) vs / (reais) *)
  a := 17;
  b := 5;
  quoc := a DIV b;
  resto := a MOD b;
  divReal := 17.0 / 5.0;

  WriteString("17 DIV 5 = "); WriteInt(quoc, 0); WriteLn;
  WriteString("17 MOD 5 = "); WriteInt(resto, 0); WriteLn;
  WriteString("17.0 / 5.0 = "); WriteReal(divReal, 8); WriteLn;

  (* 2. Relacionais e booleanas: 4 niveis de precedencia exigem parenteses *)
  (* Sem parenteses, a < b AND b < 20 falha pois AND tem precedencia maior que < *)
  IF (a < 20) AND (b # 0) AND (a DIV b >= 3) THEN
    WriteString("Curto-circuito e precedencia validos"); WriteLn;
  END;

  (* 3. Expressoes de conjunto (BITSET): uniao '+' e intersecao '*' *)
  s1 := {1, 2};
  s2 := {2, 3};
  uniao := s1 + s2;
  inter := s1 * s2;

  IF (2 IN inter) AND (1 IN uniao) AND (NOT (4 IN uniao)) THEN
    WriteString("Pertinencia em BITSET: 2 esta na intersecao"); WriteLn;
  END;
END Expressoes.
```

### Go (`go/controle/expressoes.go`)
```go
package main

import "fmt"

func main() {
	// 1. Expressoes aritmeticas: / (inteiros), % (resto) e / (ponto flutuante)
	a, b := 17, 5
	quoc := a / b
	resto := a % b
	divReal := 17.0 / 5.0

	fmt.Println("17 / 5 =", quoc)
	fmt.Println("17 % 5 =", resto)
	fmt.Printf("17.0 / 5.0 = %.2f\n", divReal)

	// 2. Relacionais e booleanas: 5 niveis de precedencia dispensam parenteses extras
	if a < 20 && b != 0 && a/b >= 3 {
		fmt.Println("Curto-circuito e precedencia validos")
	}

	// 3. Expressoes bitwise equivalentes a mascaras de bits
	s1 := 0b0110 // bits 1 e 2
	s2 := 0b1100 // bits 2 e 3
	uniao := s1 | s2
	inter := s1 & s2
	clear := s1 &^ s2 // bit clear: remove de s1 os bits presentes em s2

	if (inter&(1<<2)) != 0 && (uniao&(1<<1)) != 0 && (clear&(1<<2)) == 0 {
		fmt.Printf("Bitwise: uniao=%04b inter=%04b clear=%04b\n", uniao, inter, clear)
	}
}
```

**Saída esperada:**
* Em Modula-2: imprime `17 DIV 5 = 3`, `17 MOD 5 = 2`, a representação real de `3.4` via `WriteReal`, `"Curto-circuito e precedencia validos"` e `"Pertinencia em BITSET: 2 esta na intersecao"`.
* Em Go: imprime `17 / 5 = 3`, `17 % 5 = 2`, `17.0 / 5.0 = 3.40`, `"Curto-circuito e precedencia validos"` e `"Bitwise: uniao=1110 inter=0100 clear=0010"`.

---

## Análise Comparativa e Decisões de Projeto

### 1. Precedência de Operadores: 4 Níveis (Wirth) vs. 5 Níveis (Go)
* **Mecanismo:** Modula-2 herdou de Pascal uma tabela reduzida com apenas **4 níveis de precedência** (operadores relacionais no nível mais baixo, `+ - OR` no nível aditivo, `* / DIV MOD AND` no nível multiplicativo e `NOT` como unário). Como `AND` tem precedência superior a `<`, escrever `a < 20 AND b # 0` é interpretado como `a < (20 AND b) # 0`, gerando erro de tipo — obrigando o programador a usar parênteses: `(a < 20) AND (b # 0)`. Go define **5 níveis** de precedência binária (além dos unários no topo), posicionando comparações acima de `&&` e `||`.
* **Decisão de projeto:** Wirth manteve uma gramática LL(1) minúscula associando `AND` à multiplicação booleana e `OR` à adição booleana para simplificar o analisador sintático. Os projetistas de Go, cientes dos erros recorrentes em Pascal/Modula-2 (e do excesso de 15 níveis em C, difícil de memorizar), escolheram 5 níveis intermediários onde expressões booleanas compostas não exigem parênteses redundantes.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 entrega um compilador mais simples e incentiva o uso explícito de parênteses, mas reduz a **redigibilidade** e a **ortogonalidade** ao punir quem esquece os parênteses em comparações compostas. Go melhora a **legibilidade** e a **redigibilidade** sem cair na tabela confusa de 15 níveis de C.

### 2. Divisão Aritmética e Ausência de Coerções Implícitas
* **Mecanismo:** Ambas proíbem coerções implícitas entre inteiros e ponto flutuante (não é possível somar `INTEGER` com `REAL`, nem `int` com `float64`), mas diferem na sobrecarga do operador `/`: Modula-2 reserva `/` apenas para reais e exige `DIV`/`MOD` para inteiros, enquanto Go usa `/` para ambos (determinando a semântica pelo tipo dos operandos).
* **Decisão de projeto:** Em Modula-2, separar `DIV` de `/` evita que o programador divida dois inteiros esperando resultado fracionário (um erro clássico). Go manteve a notação única `/` da família C, compensando com a proibição estrita de mistura de tipos numéricos.
* **Vantagem / Desvantagem / Trade-off:** A separação `DIV` vs `/` de Modula-2 aumenta a **legibilidade** da intenção aritmética e previne truncamentos acidentais, ao custo de mais palavras-chave. Go reduz o vocabulário sintático, mas exige atenção do leitor ao tipo dos operandos para saber se `a / b` faz divisão inteira ou real.

### 3. Conjuntos (`BITSET`) vs. Operações *Bitwise*
* **Mecanismo:** Modula-2 modela manipulação de bits de forma declarativa por meio do tipo nativo `SET` / `BITSET`, usando operadores matemáticos de conjuntos (`+` união, `*` interseção, `-` diferença, `/` diferença simétrica e `IN` para pertinência), enquanto omite operadores tradicionais de deslocamento de bits (`<<`, `>>`) na linguagem base. Go oferece o conjunto completo de operadores *bitwise* de baixo nível sobre inteiros, acrescentando o operador exclusivo `&^` (*AND NOT* / *bit clear*), que dispensa máscaras invertidas com `~`.
* **Decisão de projeto:** Wirth buscou elevar o nível de abstração de bandeiras (*flags*) e máscaras de hardware para notação matemática segura em compilação. Go manteve a familiaridade dos operadores *bitwise* de C para protocolos de rede e codificação binária, tornando a operação de limpar bits mais legível com `&^`.
* **Vantagem / Desvantagem / Trade-off:** Os conjuntos tipados de Modula-2 aumentam a **legibilidade** e a **confiabilidade** (o compilador verifica o intervalo dos elementos do conjunto), mas são limitados ao tamanho da palavra da máquina (no caso de `BITSET`) e menos flexíveis para manipulações arbitrárias de bytes. Os operadores *bitwise* de Go garantem máxima **eficiência** e flexibilidade em sistemas de baixo nível, ao custo de expressões menos autodescritivas.
