# 24. Modularização

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Unidade de organização** | Módulos agrupam declarações e operações. Uma biblioteca pode ter um módulo de definição e outro de implementação. | Pacotes agrupam declarações e operações de um ou mais arquivos. |
| **Importação** | `IMPORT MathLib0` permite chamadas qualificadas, como `MathLib0.sqrt`. `FROM InOut IMPORT` traz nomes específicos para o escopo. | `import "math"` declara uma dependência pelo caminho de importação. O seletor `math.Sqrt` identifica a operação utilizada. |
| **Ponto de entrada** | O bloco final do módulo de programa executa as chamadas do exemplo. | A execução do exemplo começa em `func main()` do pacote `main`. |

---

## Exemplo Comparativo de Código

Os exemplos dividem as responsabilidades entre o programa, a biblioteca matemática e a biblioteca de saída. O programa escolhe os valores, a biblioteca matemática calcula as raízes e a biblioteca de saída apresenta os resultados. Os valores são quadrados perfeitos para que a apresentação como inteiro preserve o resultado.

### Modula-2 (`modula2/escopo/Modularizacao.mod`)

```modula2
MODULE Modularizacao;

IMPORT MathLib0;
FROM InOut IMPORT WriteString, WriteInt, WriteLn;

PROCEDURE MostrarRaiz(numero: REAL);
BEGIN
  WriteString("Raiz de ");
  WriteInt(TRUNC(numero), 0);
  WriteString(": ");
  WriteInt(TRUNC(MathLib0.sqrt(numero)), 0);
  WriteLn;
END MostrarRaiz;

BEGIN
  MostrarRaiz(25.0);
  MostrarRaiz(81.0);
END Modularizacao.
```

### Go (`go/escopo/modularizacao.go`)

```go
package main

import (
	"fmt"
	"math"
)

func mostrarRaiz(numero float64) {
	fmt.Printf("Raiz de %d: %d\n", int(numero), int(math.Sqrt(numero)))
}

func main() {
	mostrarRaiz(25)
	mostrarRaiz(81)
}
```

**Saída esperada**

```text
Raiz de 25: 5
Raiz de 81: 9
```

Na raiz do repositório, abra o serviço `ambiente` com `docker compose run --rm ambiente`. No terminal do contêiner, execute:

```bash
gm2 -fpim -o /tmp/modularizacao modula2/escopo/Modularizacao.mod && /tmp/modularizacao
go run go/escopo/modularizacao.go
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Divisão de Responsabilidades e Reuso

* **Mecanismo.** Em Modula-2, `MathLib0` fornece o cálculo e `InOut` fornece a saída. Em Go, `math` fornece o cálculo e `fmt` formata e escreve a linha.
* **Decisão de projeto.** O programa reúne as chamadas em `MostrarRaiz` ou `mostrarRaiz`, reutilizada para dois valores. Cada biblioteca pode atender outros programas com a mesma interface.
* **Vantagem / Desvantagem / Trade-off.** Usar as operações existentes evita duplicar o cálculo e a formatação. O programa passa a depender das assinaturas e do comportamento publicados pelas bibliotecas.

### 2. Importações e Organização da Interface

* **Mecanismo.** Modula-2 admite importar o nome do módulo ou selecionar identificadores individuais. Go importa pelo caminho e, na forma usual, usa o nome do pacote para acessar as declarações exportadas.
* **Decisão de projeto.** As chamadas `MathLib0.sqrt` e `math.Sqrt` deixam a origem do cálculo visível. A importação seletiva de `InOut` explicita no início do programa os três procedimentos usados para apresentar o resultado.
* **Vantagem / Desvantagem / Trade-off.** Nomes qualificados identificam a dependência no ponto de uso. A importação seletiva reduz a repetição nas chamadas e exige consultar a declaração de importação para identificar a origem do nome.
* **Terminologia.** O pacote é a unidade importada em Go. Um módulo Go, identificado por um arquivo `go.mod`, agrupa pacotes para fins de versionamento e dependências.
