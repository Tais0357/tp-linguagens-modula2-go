# 25. Compilação Separada

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Unidade de compilação** | O GNU Modula-2 compila os módulos de implementação e de programa em arquivos objeto separados. | O compilador compila os arquivos de um pacote em conjunto. Cada pacote é uma unidade de compilação. |
| **Interface da dependência** | O arquivo de definição `.def` declara os nomes e as assinaturas disponíveis ao cliente. | O compilador lê informações de exportação do pacote compilado, derivadas das declarações do código-fonte. |
| **Ligação** | O comando `gm2` liga os objetos para gerar o executável. | O comando `go build` coordena a compilação dos pacotes e a ligação do executável. |

---

## Exemplo Comparativo de Código

O executável pede o dobro de 21 a uma unidade de biblioteca. Em Modula-2, a biblioteca tem um arquivo de definição e outro de implementação. Em Go, a biblioteca e o programa principal ficam em pacotes distintos do mesmo módulo. Os arquivos estão em `exemplos/compilacao-separada` porque o serviço `exemplos` percorre `go/` e `modula2/` tratando cada fonte como um programa independente.

### Modula-2 (`exemplos/compilacao-separada/modula2`)

**Aritmetica.def**

```modula2
DEFINITION MODULE Aritmetica;

PROCEDURE Dobro(valor: INTEGER): INTEGER;

END Aritmetica.
```

**Aritmetica.mod**

```modula2
IMPLEMENTATION MODULE Aritmetica;

PROCEDURE Dobro(valor: INTEGER): INTEGER;
BEGIN
  RETURN valor * 2;
END Dobro;

END Aritmetica.
```

**CompilacaoSeparada.mod**

```modula2
MODULE CompilacaoSeparada;

FROM Aritmetica IMPORT Dobro;
FROM InOut IMPORT WriteString, WriteInt, WriteLn;

BEGIN
  WriteString("Dobro de 21: "); WriteInt(Dobro(21), 0); WriteLn;
END CompilacaoSeparada.
```

### Go (`exemplos/compilacao-separada/go`)

**go.mod**

```go
module exemplo.local/compilacao-separada

go 1.22
```

**aritmetica/dobro.go**

```go
package aritmetica

func Dobro(valor int) int {
	return valor * 2
}
```

**main.go**

```go
package main

import (
	"fmt"

	"exemplo.local/compilacao-separada/aritmetica"
)

func main() {
	fmt.Println("Dobro de 21:", aritmetica.Dobro(21))
}
```

**Saída esperada**

```text
Dobro de 21: 42
```

Na raiz do repositório, abra o serviço `ambiente` com `docker compose run --rm ambiente`. No terminal do contêiner, execute:

```bash
artefatos=$(mktemp -d)
(
  cd exemplos/compilacao-separada/modula2
  gm2 -fpim -c Aritmetica.mod -o "$artefatos/Aritmetica.o" &&
  gm2 -fpim -c -fscaffold-main CompilacaoSeparada.mod -o "$artefatos/CompilacaoSeparada.o" &&
  gm2 -fpim "$artefatos/CompilacaoSeparada.o" "$artefatos/Aritmetica.o" -o "$artefatos/exemplo-modula2" &&
  "$artefatos/exemplo-modula2"
)
(
  cd exemplos/compilacao-separada/go
  go build -o "$artefatos/aritmetica.a" ./aritmetica &&
  go build -o "$artefatos/exemplo-go" . &&
  "$artefatos/exemplo-go"
)
```

O primeiro `go build` grava uma cópia do pacote compilado para inspeção. O segundo resolve a dependência pelo caminho de importação e pode reutilizar o resultado do cache de compilação do Go.

---

## Análise Comparativa e Decisões de Projeto

### 1. Interface e Unidade de Compilação

* **Mecanismo.** O cliente Modula-2 encontra a assinatura de `Dobro` no arquivo `Aritmetica.def`. O cliente Go importa o pacote `aritmetica` e tem a chamada verificada a partir dos dados de exportação do pacote compilado.
* **Decisão de projeto.** Modula-2 mantém uma definição explícita para a biblioteca. Go deriva a interface a partir de identificadores exportados, como `Dobro`.
* **Vantagem / Desvantagem / Trade-off.** A definição explícita permite ler o contrato em um arquivo dedicado e exige manter as assinaturas consistentes. Go mantém a assinatura junto da implementação e usa a regra de exportação para definir a interface visível.

### 2. Compilação, Ligação e Reuso

* **Mecanismo.** No GNU Modula-2, `-c` gera cada objeto. A opção `-fscaffold-main` gera o ponto de entrada e o código de inicialização do módulo de programa. Em Go, `go build` compila as dependências necessárias antes de ligar o executável.
* **Decisão de projeto.** Os comandos de Modula-2 explicitam quais objetos entram na ligação. Os comandos de Go identificam pela importação os pacotes que precisam participar da construção.
* **Vantagem / Desvantagem / Trade-off.** Se apenas o corpo de `Dobro` mudar e a definição continuar igual, Modula-2 permite recompilar o objeto da biblioteca e repetir a ligação com o objeto do cliente. Go automatiza o controle das dependências e a reutilização do cache, com menos etapas manuais.