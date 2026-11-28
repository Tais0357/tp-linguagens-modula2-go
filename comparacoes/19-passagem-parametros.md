# 19. Passagem de Parâmetros

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Mecanismo padrão** | **Passagem por valor** (modo *in*: copia o argumento para o parâmetro formal) | **Exclusivamente passagem por valor** (*pass-by-value* para absolutamente todos os tipos) |
| **Passagem por referência** | **Nativa e explícita** via palavra-chave `VAR` no parâmetro formal (modo *in-out*) | **Não existe** parâmetro por referência implícita; simula-se passando um **ponteiro por valor** (`*T` / `&x`) |
| **Descritores / referências compostas** | Arrays e `RECORD` passados sem `VAR` são copiados integralmente na pilha (custo proporcional ao tamanho) | `slice`, `map` e `channel` são passados por valor, mas copiam apenas seus **cabeçalhos/descritores** (*pass-by-reference-copy*), compartilhando os dados subjacentes |
| **Momento da avaliação** | **Avaliação estrita (*eager* / *call-by-value* / *call-by-reference*)**: argumentos são avaliados antes de entrar no procedimento | **Avaliação estrita (*eager*)**: todos os argumentos são avaliados da esquerda para a direita antes da chamada |
| **Avaliação preguiçosa (*lazy*)** | Não possui nativamente (pode ser simulada manualmente passando `PROCEDURE`) | Não possui nativamente (pode ser simulada passando `func() T`) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo contrastam a modificação direta via `VAR` em Modula-2 com a regra universal de passagem por valor em Go (incluindo ponteiros explícitos e cópia de descritor de *slice*).

### Modula-2 (`modula2/subprogramas/PassagemParametros.mod`)
```modula2
MODULE PassagemParametros;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

(* Passagem por valor: recebe uma copia local *)
PROCEDURE IncrementarValor(x: INTEGER);
BEGIN
  x := x + 10;
END IncrementarValor;

(* Passagem por referencia (VAR): altera a variavel do chamador *)
PROCEDURE IncrementarRef(VAR x: INTEGER);
BEGIN
  x := x + 10;
END IncrementarRef;

VAR
  n: INTEGER;

BEGIN
  n := 5;
  IncrementarValor(n);
  WriteString("Apos IncrementarValor: "); WriteInt(n, 0); WriteLn;

  IncrementarRef(n);
  WriteString("Apos IncrementarRef: "); WriteInt(n, 0); WriteLn;
END PassagemParametros.
```

### Go (`go/subprogramas/passagem_parametros.go`)
```go
package main

import "fmt"

// Tudo em Go e passado por valor (copia do argumento)
func incrementarValor(x int) {
	x += 10
}

// Passagem de ponteiro por valor: copia o endereco, permitindo alterar o alvo
func incrementarPonteiro(x *int) {
	*x += 10
}

// Copia do descritor do slice: mutacao de elementos reflete fora, mas append local nao
func alterarSlice(s []int) {
	s[0] = 99
	s = append(s, 100)
}

func main() {
	n := 5
	incrementarValor(n)
	fmt.Println("Apos incrementarValor:", n)

	incrementarPonteiro(&n)
	fmt.Println("Apos incrementarPonteiro:", n)

	lista := []int{1, 2, 3}
	alterarSlice(lista)
	fmt.Println("Apos alterarSlice:", lista)
}
```

**Saída esperada:**
* Em Modula-2: imprime `Apos IncrementarValor: 5` e `Apos IncrementarRef: 15`.
* Em Go: imprime `Apos incrementarValor: 5`, `Apos incrementarPonteiro: 15` e `Apos alterarSlice: [99 2 3]` (note que o `100` do `append` não aparece fora porque `s` era uma cópia do cabeçalho do *slice*).

---

## Análise Comparativa e Decisões de Projeto

### 1. Parâmetros `VAR` (Modula-2) vs. Ponteiros Explícitos no Chamador (Go)
* **Mecanismo:** Em Modula-2, declarar `VAR x: INTEGER` na assinatura faz com que o compilador passe automaticamente o endereço da variável real sem qualquer marcação sintática no ponto de chamada (`IncrementarRef(n)`). Em Go, toda passagem é por valor: para permitir que a função modifique `n`, o parâmetro deve ser `*int` e o chamador é obrigado a passar explicitamente o endereço com `&` (`incrementarPonteiro(&n)`).
* **Decisão de projeto:** Modula-2 herdou o mecanismo `VAR` de Pascal para oferecer eficiência (evitando copiar grandes `ARRAY` ou `RECORD` somente leitura) e permitir retorno de múltiplos resultados sem expor aritmética de ponteiros. Go adotou a filosofia de C: se uma função pode mutar seu argumento, isso deve ficar visível no ponto de chamada (`&n`), evitando surpresas para quem lê o código chamador.
* **Vantagem / Desvantagem / Trade-off:** Em Modula-2, a chamada é mais limpa sintaticamente, mas quem lê `Processar(dados)` não sabe sem consultar a definição se `dados` será modificado ou apenas lido (menor **legibilidade** local, especialmente quando `VAR` é usado só por desempenho — já que Modula-2 não tem `const VAR` no padrão PIM). Em Go, o `&` explícito melhora a **legibilidade** e a **confiabilidade** na chamada, mas exige cuidado extra com ponteiros `nil` e pode provocar escape para a *heap*.

### 2. Cópia de Estruturas Compostas e Descritores (*Slices*/*Maps*)
* **Mecanismo:** Em Modula-2, passar um `ARRAY` ou `RECORD` por valor gera uma cópia completa na pilha; usar `VAR` evita a cópia, mas abre risco de mutação acidental. Em Go, `array` e `struct` também são copiados por inteiro quando passados por valor, porém `slice`, `map` e `channel` contêm internamente ponteiros em um pequeno cabeçalho. Passar um `slice` copia apenas o cabeçalho (ponteiro + `len` + `cap`, 24 bytes em 64 bits): alterar `s[0]` muda o vetor subjacente do chamador, mas reatribuir `s = append(...)` altera apenas a cópia local do cabeçalho.
* **Decisão de projeto:** Go buscou unir passagem uniforme por valor com eficiência ao passar coleções grandes sem exigir `*[]int` na maioria das funções.
* **Vantagem / Desvantagem / Trade-off:** O modelo de Go entrega alta **eficiência** na passagem de coleções sem sintaxe de ponteiros, mas cria uma sutileza semântica clássica (mutações em elementos aparecem fora, mas `append` não), o que exige atenção do programador e pode reduzir a **confiabilidade** para iniciantes.

### 3. Momento de Avaliação: Avaliação Estrita em Ambas
* **Mecanismo:** Tanto Modula-2 quanto Go utilizam avaliação estrita (*eager*): todas as expressões usadas como argumentos reais são avaliadas completamente antes da transferência de controle para o subprograma. Nenhuma delas adota *call-by-name* ou avaliação *lazy* automática (como Haskell).
* **Decisão de projeto:** Em linguagens imperativas com estado mutável e efeitos colaterais, a avaliação *lazy* torna a ordem de execução dos efeitos imprevisível e complica a depuração e a análise de desempenho.
* **Vantagem / Desvantagem / Trade-off:** Maximiza a **previsibilidade** de tempo de execução e a **legibilidade** dos efeitos colaterais, ao custo de avaliar argumentos que talvez não sejam usados dentro de um desvio condicional do subprograma.
