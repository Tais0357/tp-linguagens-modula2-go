# 23. Encapsulamento

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Fronteira no exemplo** | Módulo local com lista explícita de exportação. | Escopo lexical de uma função que retorna duas *closures*. |
| **Interface do cliente** | `EXPORT Sacar, ConsultarSaldo` torna os procedimentos disponíveis ao bloco que contém o módulo. | `novaConta` devolve as funções de saque e consulta. |
| **Estado interno** | `saldo` está declarado dentro de `Conta` e fica fora da lista de exportação. | `saldo` está declarado em `novaConta` e é compartilhado pelas duas funções retornadas. |
| **Fronteira para bibliotecas** | Um módulo de definição declara a interface e o módulo de implementação contém os detalhes internos. | Um pacote expõe identificadores exportados. Campos com inicial minúscula ficam restritos ao pacote. |

---

## Exemplo Comparativo de Código

Encapsulamento controla como o código cliente acessa e altera o estado. A conta começa com saldo 100. A consulta retorna o saldo como inteiro, e o saque só altera o estado quando o valor é positivo e cabe no saldo disponível.

### Modula-2 (`modula2/escopo/Encapsulamento.mod`)

```modula2
MODULE Encapsulamento;

FROM InOut IMPORT WriteString, WriteInt, WriteLn;

MODULE Conta;
EXPORT Sacar, ConsultarSaldo;

VAR saldo: INTEGER;

PROCEDURE Sacar(valor: INTEGER): BOOLEAN;
BEGIN
  IF (valor <= 0) OR (valor > saldo) THEN
    RETURN FALSE;
  END;
  saldo := saldo - valor;
  RETURN TRUE;
END Sacar;

PROCEDURE ConsultarSaldo(): INTEGER;
BEGIN
  RETURN saldo;
END ConsultarSaldo;

BEGIN
  saldo := 100;
END Conta;

BEGIN
  WriteString("Saldo inicial: "); WriteInt(ConsultarSaldo(), 0); WriteLn;
  IF Sacar(30) THEN
    WriteString("Saque de 30 aceito"); WriteLn;
  END;
  IF NOT Sacar(80) THEN
    WriteString("Saque de 80 recusado"); WriteLn;
  END;
  IF NOT Sacar(-10) THEN
    WriteString("Saque de -10 recusado"); WriteLn;
  END;
  WriteString("Saldo final: "); WriteInt(ConsultarSaldo(), 0); WriteLn;
END Encapsulamento.
```

### Go (`go/escopo/encapsulamento.go`)

```go
package main

import "fmt"

func novaConta() (sacar func(int) bool, consultarSaldo func() int) {
	saldo := 100

	sacar = func(valor int) bool {
		if valor <= 0 || valor > saldo {
			return false
		}
		saldo -= valor
		return true
	}

	consultarSaldo = func() int {
		return saldo
	}

	return sacar, consultarSaldo
}

func main() {
	sacar, consultarSaldo := novaConta()

	fmt.Println("Saldo inicial:", consultarSaldo())
	if sacar(30) {
		fmt.Println("Saque de 30 aceito")
	}
	if !sacar(80) {
		fmt.Println("Saque de 80 recusado")
	}
	if !sacar(-10) {
		fmt.Println("Saque de -10 recusado")
	}
	fmt.Println("Saldo final:", consultarSaldo())
}
```

**Saída esperada**

```text
Saldo inicial: 100
Saque de 30 aceito
Saque de 80 recusado
Saque de -10 recusado
Saldo final: 70
```

Na raiz do repositório, abra o serviço `ambiente` com `docker compose run --rm ambiente`. No terminal do contêiner, execute os dois exemplos.

```bash
gm2 -fpim -o /tmp/encapsulamento modula2/escopo/Encapsulamento.mod && /tmp/encapsulamento
go run go/escopo/encapsulamento.go
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Controle de Acesso ao Estado

* **Mecanismo.** Em Modula-2, a lista `EXPORT` torna acessíveis somente os procedimentos da conta. Em Go, as funções retornadas capturam `saldo`, que permanece fora do escopo de `main`.
* **Decisão de projeto.** O cliente recebe uma operação de consulta e uma operação de saque. A consulta devolve uma cópia do saldo. A operação de saque verifica o valor antes de subtraí-lo.
* **Vantagem / Desvantagem / Trade-off.** A fronteira impede que o cliente altere o saldo diretamente. Em contrapartida, cada nova forma de movimentar a conta precisa de uma operação que preserve suas regras.

### 2. Fronteiras e Instâncias

* **Mecanismo.** O módulo local mantém um saldo para o exemplo em Modula-2. Em Go, cada chamada a `novaConta` cria um saldo independente e devolve duas funções ligadas a ele.
* **Decisão de projeto.** Os dois exemplos usam uma única conta para executar a mesma sequência de operações. O módulo local e o escopo lexical permitem demonstrar a fronteira de acesso em um arquivo executável por linguagem.
* **Vantagem / Desvantagem / Trade-off.** O módulo local explicita as exportações e dispensa uma função de criação para esse caso. A função de criação em Go permite contas independentes, mas exige que o cliente guarde as operações retornadas. Em uma biblioteca Go com métodos, campos com inicial minúscula protegem o estado de outros pacotes. O escopo lexical usado aqui também restringe o acesso pelas demais funções do próprio pacote.