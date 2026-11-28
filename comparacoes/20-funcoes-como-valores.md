# 20. Funções como Valores

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Tipo função** | Sim: tipos `PROCEDURE` fortemente tipados (ex.: `TYPE Op = PROCEDURE(INTEGER): INTEGER;`) | Sim: tipos `func` fortemente tipados (ex.: `type Op func(int) int`) |
| **Funções de primeira classe** | **Parcial:** procedimentos podem ser armazenados em variáveis e passados como parâmetros, mas **não podem ser procedimentos aninhados** nem locais | **Completa:** funções podem ser atribuídas a variáveis, passadas como argumentos, retornadas de outras funções e armazenadas em estruturas |
| **Funções anônimas (*lambdas*)** | **Não suporta** | **Sim** (*function literals*: `func(x int) int { ... }`) |
| ***Closures* (fechamentos léxicos)** | **Não suporta** (variáveis de tipo `PROCEDURE` são apenas ponteiros de código, sem ambiente capturado) | **Sim** (capturam variáveis do escopo léxico envolvente por referência, com tempo de vida estendido pela *escape analysis* + GC) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo mostram o uso de tipos funcionais e funções de ordem superior (`Aplicar` / `aplicar`) nas duas linguagens, evidenciando a restrição a procedimentos de módulo em Modula-2 versus funções anônimas e *closures* em Go.

### Modula-2 (`modula2/subprogramas/FuncoesComoValores.mod`)
```modula2
MODULE FuncoesComoValores;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

TYPE
  Operacao = PROCEDURE(INTEGER): INTEGER;

(* Apenas procedimentos de nivel de modulo podem ser atribuidos a Operacao *)
PROCEDURE Dobro(x: INTEGER): INTEGER;
BEGIN
  RETURN x * 2;
END Dobro;

PROCEDURE Triplo(x: INTEGER): INTEGER;
BEGIN
  RETURN x * 3;
END Triplo;

PROCEDURE Aplicar(op: Operacao; x: INTEGER): INTEGER;
BEGIN
  RETURN op(x);
END Aplicar;

VAR
  fn: Operacao;

BEGIN
  (* Modula-2 nao possui funcoes anonimas nem closures *)
  fn := Dobro;
  WriteString("Aplicar(Dobro, 5) = "); WriteInt(Aplicar(fn, 5), 0); WriteLn;

  fn := Triplo;
  WriteString("Aplicar(Triplo, 5) = "); WriteInt(Aplicar(fn, 5), 0); WriteLn;
END FuncoesComoValores.
```

### Go (`go/subprogramas/funcoes_como_valores.go`)
```go
package main

import "fmt"

type Operacao func(int) int

func aplicar(op Operacao, x int) int {
	return op(x)
}

// Closure: a funcao anonima captura a variavel 'fator' do escopo envolvente
func criarMultiplicador(fator int) Operacao {
	return func(x int) int {
		return x * fator
	}
}

func main() {
	// Funcao anonima atribuida a uma variavel
	quadrado := func(x int) int {
		return x * x
	}
	fmt.Println("aplicar(quadrado, 5) =", aplicar(quadrado, 5))

	dobro := criarMultiplicador(2)
	triplo := criarMultiplicador(3)
	fmt.Println("aplicar(dobro, 5) =", aplicar(dobro, 5))
	fmt.Println("aplicar(triplo, 5) =", aplicar(triplo, 5))
}
```

**Saída esperada:**
* Em Modula-2: imprime `Aplicar(Dobro, 5) = 10` e `Aplicar(Triplo, 5) = 15`.
* Em Go: imprime `aplicar(quadrado, 5) = 25`, `aplicar(dobro, 5) = 10` e `aplicar(triplo, 5) = 15`.

---

## Análise Comparativa e Decisões de Projeto

### 1. Ponteiros de Procedimento Sem Estado (Modula-2) vs. *Closures* (Go)
* **Mecanismo:** Modula-2 possui variáveis de tipo `PROCEDURE`, o que já representava um avanço notável sobre Pascal padrão para implementar *callbacks* e tabelas de despacho (*dispatch tables*). Contudo, a linguagem proíbe expressamente atribuir procedimentos aninhados (ou locais) a uma variável `PROCEDURE` e não suporta funções anônimas. Go permite criar funções anônimas em qualquer lugar e retornar *closures* que capturam e compartilham variáveis do escopo externo (`fator` em `criarMultiplicador`).
* **Decisão de projeto:** Em Modula-2, como não há *Garbage Collector*, permitir que um procedimento aninhado fosse retornado como valor criaria o **problema da funarg ascendente** (*upward funarg problem*): a função retornada tentaria acessar variáveis na pilha de um procedimento já encerrado (*dangling reference*). Restringir `PROCEDURE` ao nível de módulo garante que cada valor de função seja apenas um ponteiro simples de código. Go, por contar com *escape analysis* e *Garbage Collector*, move automaticamente a variável `fator` capturada para a *heap* enquanto a *closure* estiver acessível.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 garante zero alocação na *heap*, previsibilidade total e compilador simples (**eficiência** e determinismo), mas exige declarar procedimentos separados e passar estado explicitamente por parâmetros extras (menor **redigibilidade** e **reusabilidade**). Go entrega altíssima expressividade para *callbacks*, *middlewares*, *goroutines* anônimas (`go func() { ... }()`) e fábricas de funções, ao custo de alocações implícitas na *heap* e maior pressão sobre o *Garbage Collector*.

### 2. Segurança de Tipos em Valores Funcionais
* **Mecanismo:** Diferentemente de ponteiros genéricos ou conversões inseguras em C antigo, tanto Modula-2 (`PROCEDURE(INTEGER): INTEGER`) quanto Go (`func(int) int`) tratam a assinatura completa (tipos dos parâmetros e do retorno) como parte da checagem estática de tipos. Em Modula-2, há ainda restrição adicional contra atribuir procedimentos padrão (como `INC` ou `ABS`) a variáveis `PROCEDURE`.
* **Decisão de projeto:** Ambas mantêm tipagem estática forte mesmo para funções de ordem superior, garantindo que chamadas indiretas sejam tão seguras quanto chamadas diretas.
* **Vantagem / Desvantagem / Trade-off:** Aumenta a **confiabilidade** ao impedir incompatibilidades de assinatura em tempo de execução, mantendo boa **legibilidade** ao explicitar o contrato esperado nos tipos funcionais.
