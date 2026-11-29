# Experimento 1 — Custo de Abstração, Tamanho de Binário, *Escape Analysis* e Gerenciamento de Memória Sob Carga

## 1. Objetivo e Questão Investigada

Este experimento coloca em execução lado a lado duas implementações **semanticamente equivalentes** em **Modula-2** e **Go** para medir e observar, de forma reproduzível, como decisões de projeto de gerações distintas (1978 vs. 2009) afetam:

1. **Tamanho e composição dos binários compilados:** código nativo enxuto com *runtime* mínimo (`gm2`) versus executável autocontido com *Garbage Collector* e escalonador embutidos (`go`).
2. **Alocação em pilha vs. *heap*:** alocação rígida e explícita (`VAR` na pilha e `NEW`/`DISPOSE` na *heap*) versus decisão automática do compilador via *escape analysis* (`-gcflags="-m"`).
3. **Uso de memória sob carga dinâmica:** reaproveitamento determinístico imediato via `DISPOSE` versus coleta assíncrona em ciclos de *Garbage Collection* (`runtime.MemStats` e `Max RSS`).

---

## 2. Metodologia e Carga de Trabalho Equivalente

Ambos os programas executam exatamente a mesma carga determinística:

* **200 ciclos** (`Ciclos = 200`), cada um criando uma lista encadeada de **1.000 nós** (`TamLote = 1000`), totalizando **200.000 nós alocados dinamicamente na *heap***.
* Cada nó `No` armazena `valor = (rodada + i) mod 100` e um ponteiro `prox` para o próximo nó.
* Em cada rodada, o programa instancia localmente um registro `ResumoRodada` (`itens`, `somaParcial`) na **pilha**, percorre a lista acumulando os valores e devolve `somaParcial`.
* Como `1.000` é múltiplo exato de `100`, cada rodada soma `49.500`, produzindo sempre o mesmo **`Checksum final = 9900000`** nas duas linguagens — validando que ambas realizaram exatamente o mesmo processamento lógico.
* Ao final de cada rodada:
  * **Modula-2** (`comparacoes/experimentos/memoria_runtime/ExperimentoMemoria.mod`) percorre a lista liberando cada nó explicitamente com `DISPOSE(tmp)` e contabiliza `alocacoes` e `desalocacoes`.
  * **Go** (`comparacoes/experimentos/memoria_runtime/experimento_memoria.go`) deixa `cabeca` sair de escopo para que o *Garbage Collector* recupere a memória automaticamente, registrando `Mallocs`, `TotalAlloc`, `NumGC` e `HeapAlloc` via `runtime.MemStats`.

> **Destaque de *Escape Analysis* em Go:** Na função `processarRodada`, o endereço `&resumo` é passado para a função `acumular(&resumo, atual.valor)`. Mesmo havendo tomada de endereço com `&`, a *escape analysis* de Go consegue provar em tempo de compilação que a referência não sobrevive após o retorno de `acumular`, mantendo `ResumoRodada` na **pilha** (`does not escape`), enquanto `&No{...}` em `criarLote` retorna ao chamador e é movido para a ***heap*** (`escapes to heap`).

---

## 3. Como Executar (via Docker)

O repositório fornece um ambiente padronizado em Docker (`Ubuntu 24.04 LTS` com `gm2` e `golang-go`) para garantir **100% de reprodutibilidade**.

### Opção 1 — Usando Docker Compose (recomendado)
Na raiz do repositório, execute:

```bash
docker compose run --rm experimento
```

### Opção 2 — Usando Docker diretamente
```bash
docker build -t tp-lp-modula2-go .
docker run --rm tp-lp-modula2-go bash scripts/run_experimento.sh
```

O script [scripts/run_experimento.sh](../../scripts/run_experimento.sh) automatiza todas as etapas:
1. Exibe as versões exatas do kernel, `gm2` e `go`.
2. Compila `ExperimentoMemoria.mod` com `gm2 -fpim -O2`.
3. Compila `experimento_memoria.go` com `go build -gcflags="-m"`, exibindo as decisões de *escape analysis*.
4. Compara tamanho em bytes (`stat` / `ls -lh`), seções ELF (`size`) e bibliotecas ligadas (`ldd`).
5. Executa os dois binários medindo tempo de usuário, tempo de sistema, tempo total e **pico de memória residente (`Maximum resident set size`)** via `/usr/bin/time -v`.

---

## 4. O Que Observar nos Resultados

| Dimensão Observada | Comportamento Esperado em Modula-2 | Comportamento Esperado em Go | Conceitos Relacionados |
| :--- | :--- | :--- | :--- |
| **Tamanho do binário e dependências (`ls -lh`, `size`, `ldd`)** | Binário muito pequeno (dezenas de KB), ligado dinamicamente à `libc` e `libm2pim` | Binário muito maior (acima de 1,5 MB), tipicamente estático, embutindo o *runtime* de Go (GC + escalonador) | [3. Implementação](../03-implementacao.md) |
| **Alocação pilha vs. *heap* (`-gcflags="-m"`)** | Decisão 100% explícita no código: `resumo` na pilha (`VAR`), `No` na *heap* (`NEW`) | Decisão do compilador: `&resumo` não escapa (pilha); `&No{...}` escapa para a *heap* (`escapes to heap`) | [5. Identificadores e amarrações](../05-identificadores-amarracoes.md), [11. Ponteiros e referências](../11-ponteiros-referencias.md) |
| **Recuperação de memória** | `200.000` chamadas `NEW` e `200.000` chamadas `DISPOSE` (`0` nós pendentes), reuso imediato e determinístico | `NumGC` indica quantos ciclos automáticos do GC ocorreram durante os 200 lotes; `HeapAlloc` cai drasticamente após `runtime.GC()` | [13. Gerenciamento de memória](../13-gerenciamento-memoria.md) |
| **Memória residente (`Max RSS`)** | Consumo mínimo e estável, sem reserva extra para coletor de lixo | *Max RSS* maior devido às estruturas internas do *runtime* e à folga do *heap* usada pelo GC (`GOGC`) | [4. Propriedades desejáveis](../04-propriedades-desejaveis.md) |

---

## 5. Resultados Reais Obtidos (Container Ubuntu 24.04 `x86_64`)

Execução realizada via `docker compose run --rm experimento` em `Linux 6.18.58.1-microsoft-standard-WSL2 x86_64` com **`gm2 (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`** (`-fpim -O2`) e **`go version go1.22.2 linux/amd64`**:

| Métrica Medida | Modula-2 (`gm2 13.3.0`) | Go (`go 1.22.2`) | Observação |
| :--- | :--- | :--- | :--- |
| **Tamanho do binário** | `17.384 bytes` (~17 KB) | `1.928.892 bytes` (~1,9 MB) | Binário de Go é **111,0× maior** por embutir o *runtime* completo |
| **Seções ELF (`size`)** | `text=5.000`, `data=808`, `bss=144` (`dec=5.952`) | `text=1.207.337`, `data=38.960`, `bss=406.896` (`dec=1.653.193`) | Código de máquina gerado em Go inclui GC, escalonador e metadados |
| **Dependências (`ldd`)** | Dinâmico (`libm2pim.so.18`, `libm2iso.so.18`, `libm2log.so.18`, `libc.so.6`, etc.) | `not a dynamic executable` (estático) | Executável Go autocontido dispensa bibliotecas de *runtime* no host |
| **Tamanho de `No`** | `16 bytes` (`TSIZE`) | `16 bytes` (`unsafe.Sizeof`) | Equivalente em 64 bits (alinhamento + ponteiro de 8 bytes) |
| **Tamanho de `ResumoRodada`** | `8 bytes` (`INTEGER`/`CARDINAL` de 32 bits no `gm2`) | `16 bytes` (`int` de 64 bits em `linux/amd64`) | Diferença direta da representação padrão de inteiros |
| **Alocações na *heap*** | `200.000` (`NEW`) | `200.000` (`Mallocs delta`, `3.200.000 bytes` / `3.125 KB` acumulados) | Exatamente 200.000 nós — `ResumoRodada` não gerou alocação na *heap* |
| **Recuperação de memória** | `200.000` `DISPOSE` (`0` nós pendentes) | `NumGC = 0` durante a carga; `HeapAlloc` caiu de `3.277.064` para `80.104 bytes` após `runtime.GC()` | Carga de ~3,2 MB ficou abaixo do limiar inicial padrão de coleta do GC, ficando retida até o disparo do coletor |
| **Checksum final** | `9900000` | `9900000` | Valida equivalência semântica exata entre as duas implementações |
| **Tempo (`User` / `Elapsed`)** | `0,01 s` / `0:00.01` | `0,01 s` / `0:00.00` | Desempenho equivalente para 200.000 nós em código nativo |
| **Pico de memória (`Max RSS`)** | **`4.528 KB`** | **`5.040 KB`** | Menor consumo residente em Modula-2 pelo reuso imediato e ausência de *runtime* com GC |

**Diagnóstico real da *Escape Analysis* (`go build -gcflags="-m"`):**
```text
experimento_memoria.go:25:15: res does not escape
experimento_memoria.go:35:12: &No{...} escapes to heap
```
O compilador Go confirmou que, mesmo tomando `&resumo` e passando o ponteiro para `acumular`, `ResumoRodada` não escapou da pilha (`res does not escape`), enquanto cada `&No{...}` criado em `criarLote` escapou para a *heap* (`&No{...} escapes to heap`).

---

## 6. Análise Comparativa e *Trade-offs*

### 1. Custo de Binário e *Runtime* Embutido
* **Mecanismo:** `gm2` gera código de máquina direto com uma camada mínima de biblioteca padrão (`Storage` delega para `malloc`/`free` da `libc`), enquanto `go build` empacota no executável todo o *runtime* da linguagem (coletor tricolor concorrente, escalonador M:N de *goroutines* e metadados de reflexão/tipos).
* **Decisão de projeto:** Em 1978, sistemas como o Lilith possuíam memória severamente restrita e não comportavam um *runtime* residente por processo. Em 2009, Go priorizou implantação simples em servidores e contêineres (um único binário independente da máquina hospedeira) e concorrência de alta escala.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 vence com folga em **eficiência** de espaço em disco, tempo de partida e pegada mínima de memória (*footprint*), sendo superior em sistemas embarcados restritos. Go sacrifica alguns megabytes no binário e na RAM base em troca de altíssima **portabilidade** de distribuição e segurança automática.

### 2. Controle Determinístico (`Storage`) vs. Segurança Automática (*Escape Analysis* + GC)
* **Mecanismo:** Em Modula-2, omitir o laço de `DISPOSE` em `ProcessarRodada` provoca instantaneamente um vazamento de `200.000` nós; invertendo a ordem ou acessando um ponteiro após `DISPOSE`, ocorre erro grave de memória. Em Go, o programador apenas cria `&No{...}`: o compilador garante segurança de tempo de vida via *escape analysis* e o GC recicla os lotes descartados em segundo plano.
* **Decisão de projeto:** Modula-2 confia na disciplina do programador para manter previsibilidade absoluta sem pausas de coleta. Go transfere esse ônus para o compilador e o *runtime* para eliminar por completo classes críticas de vulnerabilidades (*use-after-free*, *double free*) em sistemas concorrentes.
* **Vantagem / Desvantagem / Trade-off:** A abordagem histórica de Modula-2 não é inferior — ela oferece determinismo e controle direto sobre o alocador que o GC padrão de Go não entrega em tempo real estrito. Já a combinação de *escape analysis* + GC de Go eleva drasticamente a **confiabilidade** e a **produtividade** ao custo de menor previsibilidade fina de latência e maior uso de RAM para o ciclo de coleta.
