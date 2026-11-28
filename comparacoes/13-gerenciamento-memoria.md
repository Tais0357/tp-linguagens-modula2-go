# 13. Gerenciamento de Memória

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Estratégia principal** | Gerenciamento **manual** na *heap* (`NEW`/`DISPOSE` via módulo `Storage`) + alocação estática e em pilha | Gerenciamento **automático** via *Garbage Collector* (GC) concorrente + *escape analysis* |
| **Controle de pilha vs. *heap*** | Explícito pelo programador (variáveis locais vão para a pilha; `NEW` aloca na *heap*) | Decidido automaticamente pelo compilador (*escape analysis* mantém na pilha o que não escapa e move para a *heap* o que escapa) |
| **Coletor de lixo (GC)** | Não possui (nem na linguagem nem no *runtime* padrão) | Sim — GC *mark-and-sweep* tricolor, concorrente e de baixa latência |
| **Ownership / Borrow Checker** | Não possui | Não possui |
| **Riscos típicos** | Vazamentos de memória (*memory leaks*), *dangling pointers* (*use-after-free*) e *double free* | Vazamentos lógicos (manter referências desnecessárias em *slices*/*maps* ou *goroutines* presas) e pausas/sobrecarga de CPU do GC |
| **Previsibilidade de latência** | Alta (sem pausas imprevisíveis de coleta) | Moderada/Alta (pausas de GC muito curtas — sub-milissegundo —, mas não determinísticas como em tempo real estrito) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo alocam dinamicamente uma pequena lista encadeada de dois nós, demonstrando a obrigação de liberação manual em Modula-2 versus a coleta automática em Go.

### Modula-2 (`modula2/memoria/gerenciamento.mod`)
```modula2
MODULE Gerenciamento;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;
FROM Storage IMPORT ALLOCATE, DEALLOCATE;

TYPE
  PtrNo = POINTER TO No;
  No = RECORD
    valor: INTEGER;
    prox: PtrNo;
  END;

VAR
  primeiro, segundo: PtrNo;

BEGIN
  (* Alocacao manual na heap *)
  NEW(primeiro);
  NEW(segundo);

  primeiro^.valor := 10;
  primeiro^.prox := segundo;
  segundo^.valor := 20;
  segundo^.prox := NIL;

  WriteString("Lista: ");
  WriteInt(primeiro^.valor, 0);
  WriteString(" -> ");
  WriteInt(primeiro^.prox^.valor, 0);
  WriteLn;

  (* Desalocacao manual obrigatoria para evitar memory leak *)
  DISPOSE(segundo);
  DISPOSE(primeiro);
END Gerenciamento.
```

### Go (`go/memoria/gerenciamento.go`)
```go
package main

import (
	"fmt"
	"runtime"
)

type No struct {
	valor int
	prox  *No
}

func criarLista() *No {
	// Alocacao transparente: escape analysis move os nos para a heap
	segundo := &No{valor: 20, prox: nil}
	primeiro := &No{valor: 10, prox: segundo}
	return primeiro
}

func main() {
	lista := criarLista()
	fmt.Printf("Lista: %d -> %d\n", lista.valor, lista.prox.valor)

	// Ao remover a referencia, a memoria fica elegivel para o Garbage Collector
	lista = nil
	runtime.GC() // Apenas para demonstracao; normalmente o runtime decide quando coletar
	fmt.Println("Memoria liberada automaticamente pelo GC.")
}
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Transferência de Responsabilidade: Programador vs. *Runtime*
* **Mecanismo:** Em Modula-2, o gerenciamento dinâmico sequer faz parte do núcleo fixo da linguagem: `NEW` e `DISPOSE` são traduzidos pelo compilador em chamadas aos procedimentos `ALLOCATE` e `DEALLOCATE` importados do módulo `Storage` (o programador pode até fornecer seu próprio alocador customizado). Em Go, a alocação é transparente e a liberação é inteiramente responsabilidade do *Garbage Collector* embutido no *runtime*.
* **Decisão de projeto:** Em 1978, máquinas com dezenas ou centenas de kilobytes de RAM não podiam arcar com a sobrecarga de memória e CPU de um coletor de lixo, além de Modula-2 mirar sistemas operacionais e embarcados. Em 2009, os criadores de Go consideraram que o gerenciamento manual em sistemas concorrentes de larga escala era a maior fonte de bugs críticos e gargalo de produtividade, optando por um GC projetado especificamente para baixa latência em servidores.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 entrega **eficiência de memória**, controle absoluto (inclusive permitindo alocadores próprios) e determinismo de tempo de execução, mas transfere todo o ônus de segurança ao programador (menor **confiabilidade** e **produtividade**). Go elimina *use-after-free* e *double free*, elevando drasticamente a **confiabilidade** e a **modificabilidade**, ao custo de maior consumo de RAM e sobrecarga de CPU para o GC.

### 2. Pilha vs. *Heap* e *Escape Analysis*
* **Mecanismo:** Em Modula-2, a divisão entre pilha e *heap* é rígida e explícita: variáveis locais sempre vivem na pilha e morrem ao fim do procedimento; qualquer dado que precise sobreviver além da chamada precisa ser alocado manualmente com `NEW`. Em Go, o compilador executa *escape analysis* em tempo de compilação: se um valor não escapa do escopo da função, ele fica na pilha (custo quase zero); se um ponteiro para ele é retornado ou capturado por uma *closure*, ele é movido automaticamente para a *heap*.
* **Decisão de projeto:** Go buscou combinar a segurança de linguagens com GC à eficiência de linguagens compiladas com tipos por valor (`struct` alocável na pilha), reduzindo a pressão sobre o coletor de lixo sem exigir anotações complexas do programador.
* **Vantagem / Desvantagem / Trade-off:** Em Modula-2, o programador sempre sabe exatamente onde cada byte está alocado (alta **previsibilidade**). Em Go, ganha-se em **simplicidade** e **segurança**, mas pequenas mudanças no código (como passar um valor para uma interface) podem fazer uma variável escapar inesperadamente para a *heap*, exigindo ferramentas de análise (`go build -gcflags="-m"`) quando se busca otimização extrema.

### 3. Adequação a Domínios Específicos
* **Análise histórica:** A solução de Modula-2 não é simplesmente "ultrapassada": em sistemas embarcados com memória restrita, drivers de kernel ou sistemas de tempo real rígido, a ausência de GC e a possibilidade de substituir o módulo `Storage` por um alocador de blocos fixos oferecem vantagens reais que o *runtime* padrão de Go não consegue replicar (tanto que existe o compilador alternativo `TinyGo` para microcontroladores). Por outro lado, para servidores web, APIs e sistemas distribuídos concorrentes, o modelo de Go reduz drasticamente o tempo de desenvolvimento e falhas de segurança.
