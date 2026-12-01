# 22. TADs (Tipos Abstratos de Dados)

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Contrato do TAD** | O módulo local `Pilha` exporta `Empilhar` e `Desempilhar`. | O tipo `pilha` reúne as funções `empilhar` e `desempilhar`. |
| **Representação** | O vetor e o contador são internos ao módulo. | O vetor e o contador são locais à função `novaPilha` e compartilhados pelas funções que ela retorna. |
| **Remoção** | Retorna um `BOOLEAN` e escreve o item em um parâmetro `VAR` quando há sucesso. | Retorna o item e um `bool` na mesma chamada. |
| **Instâncias** | O módulo local do exemplo mantém uma única pilha. | Cada chamada a `novaPilha` cria uma pilha independente. |

---

## Exemplo Comparativo de Código

Um **Tipo Abstrato de Dados (TAD)** é definido pelas operações que oferece e pelo comportamento dessas operações. Aqui, a pilha guarda até dois inteiros e segue a regra LIFO (*last in, first out*). O último item inserido é o primeiro a sair. Inserir em uma pilha cheia ou remover de uma pilha vazia devolve falso e preserva o estado.

### Modula-2 (`modula2/tipos/TADPilha.mod`)

```modula2
MODULE TADPilha;

FROM InOut IMPORT WriteString, WriteInt, WriteLn;

MODULE Pilha;
EXPORT Empilhar, Desempilhar;

CONST Capacidade = 2;
VAR
  dados: ARRAY [0..Capacidade-1] OF INTEGER;
  tamanho: INTEGER;

PROCEDURE Empilhar(valor: INTEGER): BOOLEAN;
BEGIN
  IF tamanho = Capacidade THEN
    RETURN FALSE;
  END;
  dados[tamanho] := valor;
  INC(tamanho);
  RETURN TRUE;
END Empilhar;

PROCEDURE Desempilhar(VAR valor: INTEGER): BOOLEAN;
BEGIN
  IF tamanho = 0 THEN
    RETURN FALSE;
  END;
  DEC(tamanho);
  valor := dados[tamanho];
  RETURN TRUE;
END Desempilhar;

BEGIN
  tamanho := 0;
END Pilha;

VAR valor: INTEGER;

BEGIN
  IF Empilhar(10) AND Empilhar(20) THEN
    IF NOT Empilhar(30) THEN
      WriteString("Pilha cheia"); WriteLn;
    END;
    WHILE Desempilhar(valor) DO
      WriteString("Removido: "); WriteInt(valor, 0); WriteLn;
    END;
    WriteString("Pilha vazia"); WriteLn;
  END;
END TADPilha.
```

### Go (`go/tipos/tad_pilha.go`)

```go
package main

import "fmt"

type pilha struct {
	empilhar    func(int) bool
	desempilhar func() (int, bool)
}

func novaPilha() pilha {
	var dados [2]int
	tamanho := 0

	return pilha{
		empilhar: func(valor int) bool {
			if tamanho == len(dados) {
				return false
			}
			dados[tamanho] = valor
			tamanho++
			return true
		},
		desempilhar: func() (int, bool) {
			if tamanho == 0 {
				return 0, false
			}
			tamanho--
			return dados[tamanho], true
		},
	}
}

func main() {
	p := novaPilha()
	if p.empilhar(10) && p.empilhar(20) {
		if !p.empilhar(30) {
			fmt.Println("Pilha cheia")
		}
		for valor, ok := p.desempilhar(); ok; valor, ok = p.desempilhar() {
			fmt.Println("Removido:", valor)
		}
		fmt.Println("Pilha vazia")
	}
}
```

**Saída esperada**

```text
Pilha cheia
Removido: 20
Removido: 10
Pilha vazia
```

Na raiz do repositório, abra o serviço `ambiente` com `docker compose run --rm ambiente`. No terminal do contêiner, execute:

```bash
gm2 -fpim -o /tmp/tad-pilha modula2/tipos/TADPilha.mod && /tmp/tad-pilha
go run go/tipos/tad_pilha.go
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Contrato e Representação da Pilha

* **Mecanismo.** O cliente só precisa conhecer as operações e a regra LIFO. Em Modula-2, `EXPORT` dá acesso às operações no módulo que contém a declaração. Em Go, as duas funções retornadas por `novaPilha` são *closures* que compartilham o vetor e o contador.
* **Decisão de projeto.** Os exemplos usam um vetor de capacidade fixa e mantêm o contador entre zero e dois. A inserção verifica o limite antes de escrever e a remoção verifica se há elementos antes de acessar o topo.
* **Vantagem / Desvantagem / Trade-off.** O armazenamento fixo simplifica os cálculos e permite inserção e remoção em tempo constante. O limite exige que o cliente trate a tentativa de inserir com a pilha cheia.

### 2. Resultado da Operação e Estado da Pilha

* **Mecanismo.** Em Modula-2, `Desempilhar` escreve no parâmetro `VAR` após verificar que existe um item. Em Go, o chamador recebe um par `(valor, ok)`.
* **Decisão de projeto.** O indicador booleano informa se há um item válido. Isso permite armazenar qualquer inteiro, inclusive zero, sem reservar um valor para sinalizar a pilha vazia.
* **Vantagem / Desvantagem / Trade-off.** O parâmetro `VAR` reaproveita uma variável do chamador e conserva seu valor em caso de falha. O retorno múltiplo de Go entrega o item junto do indicador na mesma expressão. Nos dois casos, o chamador precisa verificar o indicador antes de usar o item.