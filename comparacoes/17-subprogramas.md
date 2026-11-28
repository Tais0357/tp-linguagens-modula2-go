# 17. Subprogramas

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Unidade sintática** | Tudo usa `PROCEDURE`, mas distingue **procedimento próprio** (sem retorno, usado como comando) de **procedimento-função** (com `: Tipo`, usado em expressões) | Unifica tudo em `func` (com zero, um ou múltiplos valores de retorno) |
| **Quantidade de valores de retorno** | No máximo **1** valor escalar/ponteiro em procedimentos-função (múltiplas saídas exigem parâmetros `VAR`) | **0, 1 ou múltiplos retornos nativos** (ex.: `(resultado, error)`) |
| **Retornos nomeados** | Não suporta | Suporta (ex.: `func div(a, b int) (q, r int)`), permitindo `return` nu (*naked return*) |
| **Subprogramas aninhados** | **Sim** (procedimentos dentro de procedimentos, com acesso léxico às variáveis envolventes) | **Não** para funções nomeadas; apenas funções anônimas (*closures*) declaradas dentro de funções |
| **Métodos associados a tipos** | Não possui (dados em `RECORD` e `PROCEDURE` são separados) | **Sim**, por meio de *receivers* (`func (r Tipo) Metodo()`), sem precisar de classes |
| **Execução adiada na saída** | Não possui | Comando `defer` (executa ao retornar da função, em ordem LIFO) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo ilustram a distinção entre procedimento, função e procedimento aninhado em Modula-2 em contraste com funções com múltiplos retornos, métodos com *receiver* e `defer` em Go.

### Modula-2 (`modula2/subprogramas/Subprogramas.mod`)
```modula2
MODULE Subprogramas;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

(* Procedimento proprio: chamado como comando *)
PROCEDURE Exibir(rotulo: ARRAY OF CHAR; v: INTEGER);
BEGIN
  WriteString(rotulo);
  WriteInt(v, 0);
  WriteLn;
END Exibir;

(* Procedimento-funcao: chamado dentro de expressoes *)
PROCEDURE Dobrar(n: INTEGER): INTEGER;
BEGIN
  RETURN n * 2;
END Dobrar;

(* Procedimento aninhado com acesso lexico ao escopo envolvente *)
PROCEDURE Calcular(base: INTEGER): INTEGER;
  PROCEDURE SomarAjuste(x: INTEGER): INTEGER;
  BEGIN
    RETURN base + x;
  END SomarAjuste;
BEGIN
  RETURN SomarAjuste(5);
END Calcular;

VAR
  resultado: INTEGER;

BEGIN
  resultado := Dobrar(7);
  Exibir("Dobrar(7) = ", resultado);
  Exibir("Calcular(10) = ", Calcular(10));
END Subprogramas.
```

### Go (`go/subprogramas/subprogramas.go`)
```go
package main

import "fmt"

type Retangulo struct {
	largura, altura int
}

// Metodo com receiver associado a struct
func (r Retangulo) Area() int {
	return r.largura * r.altura
}

// Funcao unificada com multiplos valores de retorno
func dividir(a, b int) (int, int) {
	return a / b, a % b
}

func main() {
	defer fmt.Println("Finalizando execucao (defer)")

	q, r := dividir(17, 5)
	fmt.Printf("17 / 5 = %d, resto = %d\n", q, r)

	ret := Retangulo{largura: 4, altura: 6}
	fmt.Println("Area do retangulo:", ret.Area())
}
```

**Saída esperada:**
* Em Modula-2: imprime `Dobrar(7) = 14` e `Calcular(10) = 15`.
* Em Go: imprime `17 / 5 = 3, resto = 2`, `Area do retangulo: 24` e, ao final de `main`, `Finalizando execucao (defer)`.

---

## Análise Comparativa e Decisões de Projeto

### 1. Retorno Único + Parâmetros `VAR` vs. Múltiplos Retornos Nativos
* **Mecanismo:** Em Modula-2, um procedimento-função retorna apenas um único valor (e em muitos compiladores históricos apenas tipos escalares ou ponteiros, não registros ou arrays inteiros); para devolver dois resultados, é obrigatório usar parâmetros `VAR` de saída em um procedimento próprio. Go permite retornar quantos valores forem necessários diretamente na assinatura `func f() (T1, T2)`.
* **Decisão de projeto:** Na época de Modula-2, limitar retornos a um único registrador simplificava a convenção de chamada (*ABI*) e a geração de código. Em 2009, Go adotou múltiplos retornos para evitar o uso de ponteiros de saída apenas para devolver resultado e erro simultaneamente — tornando o padrão `(valor, err)` idiomático sem precisar de exceções.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 mantém a convenção de chamada simples e direta, mas mistura entradas e saídas na lista de parâmetros (reduzindo a **legibilidade** quando há vários parâmetros `VAR`). Os múltiplos retornos de Go melhoram a **legibilidade** e a **ortogonalidade** ao separar claramente entradas (parâmetros) de saídas (retornos).

### 2. Procedimentos Aninhados vs. Métodos com *Receiver*
* **Mecanismo:** Modula-2 permite aninhar procedimentos nomeados dentro de outros procedimentos (`SomarAjuste` dentro de `Calcular`), facilitando a decomposição local com acesso direto às variáveis do procedimento pai (via *static link* na pilha). Go não permite funções nomeadas aninhadas (apenas anônimas), mas compensa permitindo anexar métodos diretamente a qualquer tipo definido no pacote por meio de um *receiver* (`func (r Retangulo) Area() int`).
* **Decisão de projeto:** Modula-2 preservou a estrutura em blocos de Algol/Pascal para modularizar subrotinas auxiliares privadas a um único algoritmo. Go priorizou a organização de comportamento em torno de tipos de dados (composição e satisfação de interfaces), mantendo todas as funções nomeadas no nível de pacote para simplificar a leitura e evitar aninhamento profundo.
* **Vantagem / Desvantagem / Trade-off:** Procedimentos aninhados de Modula-2 oferecem encapsulamento fino de auxiliares sem poluir o escopo do módulo, mas não podem ser usados como valores de função (`PROCEDURE`). Os métodos com *receiver* de Go elevam a **reusabilidade** e a **modificabilidade** ao acoplar comportamento a tipos sem introduzir herança de classes.

### 3. Limpeza de Recursos: Manual vs. `defer`
* **Mecanismo:** Modula-2 executa o corpo de um `PROCEDURE` estritamente de cima para baixo até `RETURN` ou `END`. Go inclui o comando `defer`, que empilha chamadas para serem executadas automaticamente quando a função envolvente retornar (inclusive em caso de `panic`).
* **Decisão de projeto:** Em sistemas de I/O e concorrência (como abrir arquivos ou travar *mutexes*), a distância entre a aquisição e a liberação de um recurso é uma fonte clássica de vazamentos. `defer` permite escrever a liberação imediatamente após a aquisição.
* **Vantagem / Desvantagem / Trade-off:** Go ganha muito em **confiabilidade** e **legibilidade** na gestão de recursos, pagando um custo mínimo de agendamento em tempo de execução em comparação com o fluxo totalmente estático de Modula-2.
