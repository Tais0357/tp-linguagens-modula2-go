# 9. Tipos Compostos

## Visão Geral Comparativa

| Categoria | Modula-2 | Go |
| :--- | :--- | :--- |
| **Produto cartesiano** | `RECORD ... END` (campos nomeados de tipos heterogêneos) | `struct { ... }` (campos nomeados de tipos heterogêneos, com suporte a *embedding* e *tags*) |
| **União** | `RECORD` variante (`CASE ... OF`) — união discriminada ou não discriminada compartilhando memória | Não possui `union` nativo; simula uniões seguras por meio de **interfaces** e *type switches* |
| **Mapeamento (vetores e dicionários)** | `ARRAY [indice] OF Tipo` (tamanho fixo; índice pode ser qualquer tipo ordinal, como subfaixas ou `CHAR`). Não há `map` nativo | `array` (tamanho fixo, índice sempre `0..n-1`), **`slice`** (vetor dinâmico nativo) e **`map[K]V`** (tabela hash nativa) |
| **Conjuntos (*sets*)** | Tipo nativo `SET OF TipoOrdinal` (e `BITSET`), implementado como mapa de bits | Não possui tipo `set` nativo (costuma-se simular com `map[T]struct{}`) |
| **Tipos recursivos** | Suportados indiretamente via ponteiros (`POINTER TO No`) | Suportados indiretamente via ponteiros (`*No`) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo demonstram **produto cartesiano** (`RECORD` vs `struct`) e **mapeamento** (`ARRAY` com índice personalizado `[1..3]` em Modula-2 vs `slice` e `map` em Go).

### Modula-2 (`modula2/tipos/compostos.mod`)
```modula2
MODULE Compostos;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

TYPE
  Ponto = RECORD
    x, y: INTEGER;
  END;
  Vetor = ARRAY [1..3] OF INTEGER; (* Indice comeca em 1 *)

VAR
  p: Ponto;
  v: Vetor;
  i, soma: INTEGER;

BEGIN
  p.x := 10;
  p.y := 20;

  v[1] := 5;
  v[2] := 15;
  v[3] := 25;

  soma := 0;
  FOR i := 1 TO 3 DO
    soma := soma + v[i];
  END;

  WriteString("Ponto: (");
  WriteInt(p.x, 0);
  WriteString(", ");
  WriteInt(p.y, 0);
  WriteString(")");
  WriteLn;

  WriteString("Soma do array: ");
  WriteInt(soma, 0);
  WriteLn;
END Compostos.
```

### Go (`go/tipos/compostos.go`)
```go
package main

import "fmt"

type Ponto struct {
	x, y int
}

func main() {
	// Produto cartesiano (struct)
	p := Ponto{x: 10, y: 20}

	// Mapeamento: slice (dinamico) e map (chave-valor)
	v := []int{5, 15, 25}
	notas := map[string]int{"Modula-2": 10, "Go": 10}

	soma := 0
	for _, val := range v {
		soma += val
	}

	fmt.Printf("Ponto: (%d, %d)\n", p.x, p.y)
	fmt.Println("Soma do slice:", soma)
	fmt.Println("Mapa de notas:", notas)
}
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Mapeamento: `ARRAY` com Índices Flexíveis vs. `slice` e `map` Dinâmicos
* **Mecanismo:** Em Modula-2, o principal tipo de mapeamento é o `ARRAY`, cujo tamanho é fixo em tempo de compilação (exceto *open arrays* em parâmetros), mas que permite usar qualquer tipo ordinal como índice (ex.: `ARRAY ['a'..'z'] OF CARDINAL` ou `ARRAY [1..3] OF INTEGER`). Go restringe arrays a índices inteiros a partir de `0`, mas fornece nativamente `slice` (visão redimensionável sobre um array) e `map` (tabela hash dinâmica).
* **Decisão de projeto:** Modula-2 priorizou alocação estática e previsível na pilha, sem depender de um *runtime* para redimensionar estruturas. Go incorporou estruturas dinâmicas de uso diário diretamente na linguagem para aumentar a produtividade em aplicações modernas de rede e processamento de dados.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 oferece **eficiência** previsível e ótima expressividade para faixas fixas (evitando erros de índice deslocado), mas obriga o programador a implementar manualmente listas dinâmicas e tabelas hash. Go entrega altíssima **redigibilidade** e **reusabilidade** com `slice` e `map`, ao custo de alocações dinâmicas gerenciadas pelo *Garbage Collector*.

### 2. Uniões: `RECORD` Variante vs. Interfaces
* **Mecanismo:** Modula-2 herdou de Pascal os *variant records* (`CASE tag OF ...`), que permitem armazenar diferentes conjuntos de campos no mesmo espaço de memória. Go não possui uniões de memória; quando um valor precisa assumir múltiplas formas, utiliza-se uma interface combinada com *type switch*.
* **Decisão de projeto:** Nos anos 1970/80, economizar bytes em registros era essencial em sistemas com pouca RAM. Em Go, a segurança de memória e a prevenção de interpretações inválidas de bits tiveram prioridade sobre o reaproveitamento manual de memória.
* **Vantagem / Desvantagem / Trade-off:** Os *variant records* de Modula-2 oferecem **eficiência de memória**, mas comprometem a **confiabilidade** (já que a maioria das implementações não verifica em tempo de execução se o campo acessado corresponde à *tag* atual). As interfaces de Go garantem **segurança de tipos** em tempo de execução, ao custo de maior consumo de memória e indireção por ponteiros.

### 3. Produto Cartesiano (`RECORD` vs. `struct`) e Tipos Recursivos
* **Mecanismo:** Ambas representam produtos cartesianos de forma muito semelhante (`RECORD` e `struct`), com acesso por ponto (`p.x`), e ambas exigem o uso de ponteiros para definir tipos recursivos (como nós de árvores e listas encadeadas), já que um tipo não pode conter diretamente uma cópia de si mesmo sem gerar tamanho infinito.
* **Decisão de projeto:** Go estende o conceito de `struct` permitindo associar métodos ao tipo e compor estruturas por *embedding* (substituindo herança), enquanto Modula-2 mantém o `RECORD` estritamente como agregador de dados, separando dados de procedimentos.
* **Vantagem / Desvantagem / Trade-off:** A separação de Modula-2 reforça a simplicidade procedural; a composição de Go amplia a **reusabilidade** e **modificabilidade** sem introduzir a complexidade de hierarquias de classes.
