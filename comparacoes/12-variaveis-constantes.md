# 12. Variáveis e Constantes

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Declaração de variáveis** | Seção obrigatória `VAR` antes do `BEGIN`, sempre com tipo explícito (`x: INTEGER;`) | `var x int`, `var x = 10` ou declaração curta `x := 10` (dentro de funções) |
| **Inicialização padrão** | **Não garantida** (variáveis locais podem conter lixo de memória até receberem atribuição) | **Garantida** (*zero value*: `0` para números, `""` para strings, `false` para `bool`, `nil` para ponteiros/slices/maps) |
| **Mutabilidade** | Todas as variáveis (`VAR`) são mutáveis; não há modificador `readonly` ou `final` para variáveis em tempo de execução | Todas as variáveis (`var` / `:=`) são mutáveis; também não há modificador `final`/`readonly` para variáveis comuns |
| **Constantes (`CONST` / `const`)** | Apenas constantes de **tempo de compilação** (valores primitivos, strings e expressões constantes) | Apenas constantes de **tempo de compilação** (booleanos, strings e números de precisão arbitrária); possui gerador `iota` |
| **Tempo de vida (*lifetime*)** | Estático (variáveis de módulo), pilha-dinâmico (variáveis locais de `PROCEDURE`) ou *heap* manual (`NEW`/`DISPOSE`) | Estático (nível de pacote) ou automático (pilha ou *heap* decidida por *escape analysis* e liberada pelo GC) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo mostram declaração de constantes, inicialização de variáveis e o tempo de vida de variáveis de módulo/pacote versus variáveis locais.

### Modula-2 (`modula2/memoria/variaveis_constantes.mod`)
```modula2
MODULE VariaveisConstantes;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

CONST
  Taxa = 2; (* Constante avaliada em tempo de compilacao *)

VAR
  chamadas: INTEGER; (* Tempo de vida estatico: existe durante toda a execucao *)

PROCEDURE Contar;
VAR
  local: INTEGER; (* Tempo de vida na pilha: criada e destruida a cada chamada *)
BEGIN
  chamadas := chamadas + 1;
  local := chamadas * Taxa; (* Precisa ser inicializada explicitamente *)

  WriteString("Chamada "); WriteInt(chamadas, 0);
  WriteString(" | Local = "); WriteInt(local, 0);
  WriteLn;
END Contar;

BEGIN
  chamadas := 0; (* Inicializacao explicita recomendada *)
  Contar;
  Contar;
END VariaveisConstantes.
```

### Go (`go/memoria/variaveis_constantes.go`)
```go
package main

import "fmt"

const (
	Taxa = 2 // Constante sem tipo fixo (precisao arbitraria em compilacao)
	// Uso de iota para constantes sequenciais
	NivelBaixo = iota
	NivelMedio
	NivelAlto
)

var chamadas int // Tempo de vida estatico; inicializada automaticamente com 0 (zero value)

func contar() {
	var local int // Inicializada automaticamente com 0
	chamadas++
	local = chamadas * Taxa

	fmt.Printf("Chamada %d | Local = %d\n", chamadas, local)
}

func main() {
	contar()
	contar()
	fmt.Println("Niveis (iota):", NivelBaixo, NivelMedio, NivelAlto)
}
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Inicialização Padrão: Lixo de Memória vs. *Zero Values*
* **Mecanismo:** Em Modula-2, declarar uma variável em `VAR` apenas reserva espaço na memória, sem garantia de inicialização — ler uma variável local antes de atribuir um valor produz comportamento indefinido. Em Go, **toda** variável não inicializada explicitamente recebe automaticamente o *zero value* do seu tipo (`0`, `false`, `""`, `nil`).
* **Decisão de projeto:** Nos anos 1970/80, zerar memória automaticamente na entrada de cada procedimento tinha custo mensurável em CPUs lentas; Wirth deixou a inicialização sob responsabilidade do programador. Os criadores de Go decidiram eliminar completamente a classe de bugs de "leitura de variável não inicializada", projetando inclusive os tipos da biblioteca padrão para que seus *zero values* sejam úteis (ex.: `sync.Mutex` e `bytes.Buffer`).
* **Vantagem / Desvantagem / Trade-off:** Modula-2 evita o custo mínimo de zerar memória que será sobrescrita logo em seguida (leve ganho de **eficiência**), mas perde em **confiabilidade**. Go maximiza a **confiabilidade** e a **legibilidade** (dispensa construtores triviais), aceitando um custo mínimo de inicialização que o compilador frequentemente otimiza quando detecta sobrescrita imediata.

### 2. Constantes de Tempo de Compilação e Ausência de Variáveis Imutáveis
* **Mecanismo:** Curiosamente, tanto Modula-2 quanto Go restringem `CONST`/`const` a valores conhecidos em **tempo de compilação** e **não oferecem** uma palavra-chave para variáveis imutáveis em tempo de execução (como `const` de JavaScript, `final` de Java ou `let` imutável de Rust). O diferencial de Go são as **constantes sem tipo (*untyped constants*)** com aritmética de precisão arbitrária em compilação e o identificador `iota` para enumerações.
* **Decisão de projeto:** Ambas priorizaram manter o modelo de variáveis simples, evitando a proliferação de qualificadores de tipo (como `const` em C++, que complica assinaturas e ponteiros).
* **Vantagem / Desvantagem / Trade-off:** Ganha-se em **simplicidade** e **facilidade de aprendizado** do sistema de tipos. Em contrapartida, perde-se a proteção do compilador contra alterações acidentais em valores calculados em tempo de execução (como configurações carregadas na inicialização), reduzindo parcialmente a **confiabilidade** em bases de código grandes.

### 3. Tempo de Vida (*Lifetime*) das Variáveis
* **Mecanismo:** Em Modula-2, o tempo de vida é rigidamente acoplado ao escopo sintático: variáveis de módulo vivem por toda a execução do programa e variáveis locais de `PROCEDURE` vivem apenas enquanto o procedimento está ativo na pilha. Em Go, variáveis de pacote também têm tempo de vida estático, mas variáveis locais podem sobreviver ao retorno da função se forem referenciadas por ponteiros ou *closures* (movidas automaticamente para a *heap*).
* **Decisão de projeto:** Modula-2 priorizou alocação determinística em pilha; Go priorizou segurança de memória e expressividade de ponteiros e *closures*.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 oferece previsibilidade total de memória, enquanto Go oferece maior **segurança** e **flexibilidade** ao custo de delegar o encerramento do tempo de vida ao *Garbage Collector*.
