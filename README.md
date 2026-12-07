# Estudo Comparativo de Linguagens de Programação: Modula-2 vs Go

Trabalho Prático desenvolvido para a disciplina **Linguagens de Programação** (Ciência da Computação — Universidade Federal de Viçosa, Campus Florestal), ministrada pelo Prof. Lucas Bragança da Silva.

---

## 1. Identificação

- **Integrantes:**
  - Taís Aparecida da Silva Ribeiro
  - Tatiana Geralda da Silva Ribeiro
  - Fabrício Henrique Viana Albino
  - Rafael Resende Soares
  - Geovana Beatriz de Oliveira
- **Linguagem Histórica:** Modula-2
- **Linguagem Contemporânea:** Go

---

## 2. Motivação

A escolha do par **Modula-2** e **Go** permite analisar uma linhagem direta na história das linguagens de programação. Criada por Niklaus Wirth no final dos anos 1970, Modula-2 consolidou princípios de simplicidade, compilação eficiente e modularização rigorosa. Três décadas depois, Go (2009) — projetada por Robert Griesemer (ex-aluno de Wirth), Rob Pike e Ken Thompson — resgatou essa filosofia de minimalismo e engenharia de software, mas adaptada aos desafios modernos de hardware _multicore_, redes e gerenciamento automático de memória.

---

## 3. Contexto Histórico

_(Resumo breve do Tópico 1 — o detalhamento completo está em [1. Contexto histórico](comparacoes/01-contexto-historico.md).)_

- **Modula-2 (1978):** Projetada por Niklaus Wirth na ETH Zürich como sucessora de Pascal e Modula, com foco em programação de sistemas e desenvolvimento modular de software.
- **Go (2009):** Desenvolvida no Google para atender à construção de sistemas distribuídos e infraestrutura de larga escala, priorizando compilação rápida, simplicidade e concorrência nativa.

---

## 4. Estrutura do Repositório

```text
tp-linguagens-modula2-go/
├── README.md                  # Documento principal e índice do trabalho
├── LICENSE                    # Licença MIT
├── Dockerfile                 # Ambiente reproduzível (Ubuntu 24.04 + gm2 + go)
├── docker-compose.yml         # Serviços para terminal, experimento e exemplos
├── scripts/                   # Scripts automatizados de execução no container
│   ├── run_experimento.sh     # Executa e mede o Experimento 1
│   ├── run_modulo4.sh         # Compila e executa os dez exemplos do Bloco 4
│   ├── run_modulo5.sh         # Valida os exemplos e restrições do Bloco 5
│   └── run_exemplos.sh        # Compila e executa os exemplos de Go e Modula-2
├── docs/
│   ├── referencias.md         # Referências bibliográficas e oficiais
│   ├── resultados-modulo4.txt # Saída registrada da execução do Bloco 4 no Docker
│   └── apresentacao.pdf       # Slides da apresentação final (a adicionar)
├── comparacoes/               # Análises comparativas dos 29 tópicos obrigatórios
│   └── experimentos/          # Experimentos comparativos reproduzíveis
├── exemplos/
│   └── compilacao-separada/   # Projetos de compilação separada (.def/.mod e pacotes Go)
├── modula2/                   # Códigos-fonte dos exemplos em Modula-2 (.mod)
└── go/                        # Códigos-fonte dos exemplos em Go (.go)
```

---

## 5. Ambiente e Reprodutibilidade

Para garantir que todos os exemplos e experimentos sejam executados pelo professor nas mesmas condições, o repositório disponibiliza um ambiente containerizado via **Docker** (`Dockerfile` e `docker-compose.yml`):

- **Sistema Operacional (Container):** Ubuntu 24.04 LTS (`Linux x86_64`, validado em Docker/WSL2)
- **Modula-2:** GNU Modula-2 (`gm2 (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`, dialeto padrão `-fpim`)
- **Go:** Go Toolchain (`go version go1.22.2 linux/amd64`)
- **Ferramentas auxiliares no container:** `time` (`/usr/bin/time -v`), `binutils` (`size`), `ldd`, `file`

> **Observação:** O Experimento 1 e os exemplos do Bloco 4 foram validados no container Ubuntu 24.04 (`gm2` 13.3.0 e Go 1.22.2). O Experimento 2 (Bloco 5) foi validado em Debian 13 com `gm2` 14.2.0 e Go 1.22.2.

---

## 6. Como Compilar e Executar

### Execução Padronizada via Docker

Com o **Docker** (ou Docker Desktop) em execução na máquina, rode na raiz do repositório:

```bash
# Executar o Experimento 1 (comparação de binário, escape analysis, tempo e memória)
docker compose run --rm experimento

# Compilar e executar os exemplos de Go e Modula-2
docker compose run --rm exemplos

# Abrir um shell interativo dentro do ambiente já configurado
docker compose run --rm ambiente
```

_(Alternativa sem Docker Compose: `docker build -t tp-lp-modula2-go .` e `docker run --rm tp-lp-modula2-go bash scripts/run_experimento.sh`.)_

#### Bloco 4 — Tópicos 21 a 25

```bash
docker compose build ambiente
docker compose run --rm -T ambiente bash scripts/run_modulo4.sh
```

O script informa as versões dos compiladores, compila e executa um exemplo por linguagem em cada tópico e encerra com código diferente de zero se algum comando falhar. No tópico 25, o script compila as unidades separadamente e gera os executáveis em um diretório temporário. Consulte a [saída registrada no Docker](docs/resultados-modulo4.txt).

#### Bloco 5 — Tópicos 26 a 29 (Experimento 2)

```bash
docker compose run --rm -T ambiente bash scripts/run_modulo5.sh
```

### Execução Direta (Linux / WSL com `gm2` e `go` instalados)

#### Modula-2

```bash
gm2 -fpim -o programa modula2/<pasta>/<Arquivo>.mod
./programa
```

> **Observação sobre `gm2`:** O GNU Modula-2 exige que o nome do arquivo `.mod` coincida exatamente (inclusive em maiúsculas/minúsculas) com o identificador declarado em `MODULE <Nome>;`. Caso algum arquivo antigo em `modula2/` esteja em minúsculas, o script `scripts/run_exemplos.sh` resolve isso automaticamente copiando-o para `/tmp/<Nome>.mod` antes de compilar.

#### Go

```bash
go run go/<pasta>/<arquivo>.go
```

> **Observação:** Como cada pasta em `go/` agrupa múltiplos exemplos independentes com sua própria função `main()`, execute sempre indicando o caminho do **arquivo** (ex.: `go run go/tipos/primitivos.go`), e não o diretório.

---

## 7. Análise dos Tópicos Obrigatórios

### Bloco 1 — Fundamentos

- [x] [1. Contexto histórico](comparacoes/01-contexto-historico.md)
- [x] [2. Paradigmas](comparacoes/02-paradigmas.md)
- [x] [3. Implementação](comparacoes/03-implementacao.md)
- [x] [4. Propriedades desejáveis](comparacoes/04-propriedades-desejaveis.md)
- [x] [5. Identificadores e amarrações](comparacoes/05-identificadores-amarracoes.md)
- [x] [6. Escopo](comparacoes/06-escopo.md)

### Bloco 2 — Dados e Memória

- [x] [7. Tipos primitivos](comparacoes/07-tipos-primitivos.md)
- [x] [8. Representação dos tipos](comparacoes/08-representacao-tipos.md)
- [x] [9. Tipos compostos](comparacoes/09-tipos-compostos.md)
- [x] [10. Strings](comparacoes/10-strings.md)
- [x] [11. Ponteiros e referências](comparacoes/11-ponteiros-referencias.md)
- [x] [12. Variáveis e constantes](comparacoes/12-variaveis-constantes.md)
- [x] [13. Gerenciamento de memória](comparacoes/13-gerenciamento-memoria.md)

### Bloco 3 — Controle e Subprogramas

- [x] [14. Expressões](comparacoes/14-expressoes.md)
- [x] [15. Comandos](comparacoes/15-comandos.md)
- [x] [16. Expressões x comandos](comparacoes/16-expressoes-comandos.md)
- [x] [17. Subprogramas](comparacoes/17-subprogramas.md)
- [x] [18. Parâmetros](comparacoes/18-parametros.md)
- [x] [19. Passagem de parâmetros](comparacoes/19-passagem-parametros.md)
- [x] [20. Funções como valores](comparacoes/20-funcoes-como-valores.md)

### Bloco 4 — Abstração e Modularização

- [x] [21. Abstração](comparacoes/21-abstracao.md)
- [x] [22. TADs (Tipos Abstratos de Dados)](comparacoes/22-tads.md)
- [x] [23. Encapsulamento](comparacoes/23-encapsulamento.md)
- [x] [24. Modularização](comparacoes/24-modularizacao.md)
- [x] [25. Compilação separada](comparacoes/25-compilacao-separada.md)

### Bloco 5 — Recursos Avançados e Erros

- [x] [26. Polimorfismo](comparacoes/26-polimorfismo.md)
- [x] [27. Programação genérica](comparacoes/27-programacao-generica.md)
- [x] [28. Sobrecarga](comparacoes/28-sobrecarga.md)
- [x] [29. Tratamento de exceções e erros](comparacoes/29-tratamento-excecoes.md)

### Experimentos Comparativos

- [x] [Experimento 1 — Custo de Abstração, Tamanho de Binário, _Escape Analysis_ e Gerenciamento de Memória](comparacoes/experimentos/01-custo-abstracao-memoria-runtime.md)
- [x] [Experimento 2 — Polimorfismo, generics, sobrecarga e erros (módulo 5)](comparacoes/experimentos/02-recursos-avancados-erros.md)

---

## 8. Síntese Comparativa e Comparação Histórica

### 8.1. Síntese Comparativa Geral

Modula-2 e Go compartilham a valorização da simplicidade, da tipagem estática, da compilação nativa e da organização modular. Entretanto, foram concebidas em contextos diferentes: Modula-2 prioriza o controle explícito e a separação rigorosa entre interfaces e implementações, enquanto Go procura reduzir o trabalho manual no desenvolvimento e na manutenção de sistemas contemporâneos.

| Aspecto | Modula-2 (PIM) | Go | Consequência / Trade-off |
| :--- | :--- | :--- | :--- |
| **Paradigma e implementação** | Imperativa, procedural e modular; compilação nativa | Imperativa, procedural, com métodos, interfaces e concorrência; compilação nativa | Ambas favorecem programas estruturados; Go incorpora mais mecanismos para sistemas modernos. |
| **Tipagem, identificadores e escopo** | Tipagem estática, declarações explícitas e escopo léxico | Tipagem estática, inferência local de tipos e escopo léxico | Declarações explícitas favorecem a leitura dos contratos; a inferência reduz a repetição. |
| **Tipos e estruturas de dados** | Tipos primitivos, enumerações, arrays, conjuntos e registros | Tipos primitivos, arrays, slices, mapas e structs | Go oferece estruturas dinâmicas integradas; Modula-2 permite descrever representações de forma mais explícita. |
| **Strings** | Arrays de caracteres, com convenções e operações de biblioteca | Tipo `string` imutável, composto por bytes, com suporte ao processamento de UTF-8 | Go facilita o processamento de texto; arrays dão maior controle sobre a representação e a mutabilidade. |
| **Ponteiros e memória** | Ponteiros e gerenciamento explícito com `NEW` e `DISPOSE` nos exemplos | Ponteiros, análise de escape e _garbage collector_ (GC) | Controle da liberação em Modula-2 versus redução da responsabilidade manual em Go. |
| **Expressões e controle** | `IF`, `CASE`, `FOR`, `WHILE`, `REPEAT` e `LOOP` | `if`, `switch` e `for`; atribuição e incremento são comandos | As duas linguagens valorizam fluxo estruturado e oferecem construções distintas para expressá-lo. |
| **Subprogramas e parâmetros** | `PROCEDURE`, passagem por valor ou por referência com `VAR`; tipos procedimento | Funções, múltiplos retornos, passagem por valor e uso de ponteiros; funções como valores e _closures_ | Modula-2 explicita parâmetros modificáveis; Go amplia as formas de composição e retorno. |
| **Abstração e TADs** | Tipos, procedimentos, módulos e tipos opacos | Structs, métodos, interfaces e funções | Ambas permitem ocultar representações; Go também facilita a abstração por comportamento. |
| **Encapsulamento e modularização** | Módulos de definição e implementação; exportação explícita | Pacotes com identificadores exportados pela inicial maiúscula | Modula-2 torna o contrato separado explícito; Go reduz a duplicação de declarações. |
| **Compilação separada** | Unidades de definição e implementação compiladas conforme a ferramenta | Pacotes compilados e dependências gerenciadas pelo `go build` | Separação explícita das unidades versus automação do processo de construção. |
| **Polimorfismo e programação genérica** | Procedimentos com assinaturas fixas e especializações no dialeto PIM estudado | Interfaces implicitamente satisfeitas e parâmetros de tipo com restrições | Contratos concretos são simples, mas podem exigir duplicação; Go amplia a reutilização com maior complexidade de tipos. |
| **Sobrecarga** | Não oferece sobrecarga de procedimentos por assinatura em PIM | Não oferece sobrecarga de funções por assinatura | Ambas evitam ambiguidades na resolução de chamadas. |
| **Tratamento de erros** | Códigos de estado e parâmetros de saída nos exemplos PIM | Retorno de `error`; encadeamento de erros; `defer`, `panic` e `recover` | Protocolos próprios permitem controle específico; uma convenção comum facilita integração e tratamento de falhas. |

> _A comparação considera o dialeto PIM utilizado nos exemplos de Modula-2 e a versão Go 1.22.2. Recursos de outros dialetos ou extensões não devem ser confundidos com os mecanismos efetivamente estudados._

### 8.2. Diferenças Históricas e Decisões de Projeto

#### 1. Gerenciamento de memória: controle explícito versus automatização
Em Modula-2, o programador controla a alocação e a liberação de memória dinâmica por meio de `NEW` e `DISPOSE`. Essa decisão é interessante em sistemas nos quais conhecer o momento da liberação é importante, mas exige cuidado para evitar vazamentos, liberações repetidas e acessos inválidos.

Em Go, o compilador auxilia na escolha entre pilha e _heap_ por meio da análise de escape, e o GC recupera objetos que deixaram de ser alcançáveis. A responsabilidade pela liberação passa, em grande parte, do programador para o _runtime_. Essa abordagem favorece a segurança e a produtividade, embora tenha custos de memória e processamento e não elimine todos os tipos de vazamento.

No **Experimento 1**, ambas as implementações processaram 200.000 nós e produziram o checksum `9.900.000`. Modula-2 registrou 200.000 liberações explícitas, sem nós pendentes. Em Go, não houve ciclo automático do GC durante a carga; após uma coleta forçada, o `HeapAlloc` passou de `3.277.064` para `80.104` bytes. O pico de memória residente registrado foi de `4.528 KB` em Modula-2 e `5.040 KB` em Go.

* **Trade-off:** maior controle sobre o momento da liberação e menor dependência da coleta automática versus redução de erros de gerenciamento manual, com custos e tempos de recuperação administrados pelo _runtime_.

#### 2. Modularização, encapsulamento e compilação separada
Modula-2 apresenta uma separação explícita entre o módulo de definição (`.def`), que descreve os elementos públicos, e o módulo de implementação (`.mod`), que contém a lógica interna. Essa divisão torna os contratos visíveis e favorece a manutenção independente da implementação.

Go mantém a organização modular, mas utiliza pacotes e uma regra de visibilidade baseada na inicial dos identificadores. O comando `go build` administra as dependências e a compilação dos pacotes. O arquivo `go.mod` identifica o módulo Go e suas dependências, não substituindo o contrato público de um pacote.

Os resultados do **Bloco 4** demonstraram a equivalência funcional dos exemplos: a pilha apresentou a mesma ordem LIFO, a conta bancária rejeitou saques inválidos e o exemplo de compilação separada produziu o dobro de 21 (`42`) em ambas as linguagens.

* **Trade-off:** contratos separados e explícitos favorecem a leitura e a estabilidade das interfaces; pacotes e ferramentas automatizadas simplificam o desenvolvimento e reduzem a repetição, mas o contrato público fica distribuído nas declarações exportadas.

#### 3. Polimorfismo e reutilização de código
Modula-2 PIM permite reutilizar operações por meio de procedimentos com assinaturas definidas e de tipos procedimento. Quando um algoritmo precisa lidar com tipos diferentes, pode ser necessário implementar versões especializadas.

Go permite que tipos distintos satisfaçam uma interface implicitamente e utiliza parâmetros de tipo para implementar algoritmos genéricos com restrições verificadas pelo compilador. Esses mecanismos favorecem a reutilização e o desacoplamento sem exigir uma hierarquia de classes.

No **Experimento 2**, ambas as linguagens calcularam áreas iguais a `9` e `12`, e realizaram a troca de inteiros (`20` e `10`) e caracteres (`B` e `A`). Em Modula-2 foram utilizados procedimentos especializados para a troca, enquanto Go utilizou uma função genérica. Os testes de incompatibilidade de tipos evidenciaram a verificação estática dos contratos.

* **Trade-off:** assinaturas concretas e especializações mantêm os tipos explícitos e os mecanismos simples, mas podem repetir código; interfaces e _generics_ ampliam a reutilização, exigindo a compreensão de conjuntos de métodos, restrições e instanciação.

#### 4. Tratamento de erros e previsibilidade do fluxo
Nos exemplos de Modula-2 PIM, as falhas são comunicadas por estados e parâmetros de saída, cabendo ao programador definir e respeitar o protocolo adotado. Essa estratégia pode ser simples e adequada a aplicações com poucos tipos de falha.

Go adota a convenção de retornar um valor do tipo `error`, permitindo tratar falhas esperadas no fluxo normal e preservar suas causas por meio de encadeamento. A linguagem também possui `defer`, `panic` e `recover`, utilizados para limpeza de recursos e situações excepcionais, sem que `panic` seja necessário para falhas comuns.

O **Experimento 2** verificou tanto o tratamento de erros esperados quanto a ordem de execução das funções adiadas (`defer`) e a recuperação de `panic` em Go.

* **Trade-off:** protocolos personalizados oferecem controle e simplicidade local; uma convenção compartilhada de erros facilita a integração entre componentes, embora exija verificações explícitas e disciplina para não ignorar falhas.

### 8.3. Interpretação dos Experimentos e Limites da Comparação

O **Experimento 1** também registrou executáveis de `17.384` bytes em Modula-2 e `1.928.892` bytes em Go. O primeiro possuía dependências dinâmicas, enquanto o segundo era estático e incorporava o _runtime_; portanto, a diferença não representa isoladamente o custo das linguagens. O tempo de CPU de usuário registrado foi de `0,01 s` para ambas, insuficiente para estabelecer superioridade de desempenho.

O Experimento 1 e os exemplos do Bloco 4 foram validados em Ubuntu 24.04 via Docker, com `gm2` 13.3.0 e Go 1.22.2. O Experimento 2 foi validado em Debian 13, com `gm2` 14.2.0 e Go 1.22.2, e avaliou comportamentos e restrições de compilação, não desempenho. Uma tentativa adicional de redeclaração em Modula-2 provocou erro interno do `gm2` 14.2, registrado separadamente; esse diagnóstico não constitui evidência de suporte à sobrecarga nem uma rejeição semântica válida.

Em conjunto, os resultados mostram que decisões de projeto diferentes podem levar à mesma solução funcional, com custos e responsabilidades distintos. A escolha depende do domínio da aplicação, das ferramentas e dos requisitos de segurança, manutenção, previsibilidade e desempenho.

---

## 9. Conclusão

### 9.1. Quais decisões de projeto de Modula-2 ainda são interessantes atualmente?
A tipagem estática, o escopo bem definido, a simplicidade das construções e a modularização com separação entre definição e implementação continuam relevantes. Esses mecanismos favorecem a compreensão dos programas, permitem estabelecer contratos claros e reduzem o acoplamento entre componentes. O controle explícito de memória também é interessante em aplicações de sistemas e ambientes com recursos restritos, especialmente quando o momento da liberação é relevante, desde que os riscos do gerenciamento manual sejam considerados.

### 9.2. Quais problemas ou limitações são tratados de maneira diferente em Go?
Go preserva parte dessa filosofia de simplicidade, mas automatiza tarefas que exigem maior intervenção do programador em Modula-2 PIM. O gerenciamento automático de memória e a análise de escape reduzem a responsabilidade manual sobre o tempo de vida dos objetos. A organização por pacotes e as ferramentas de compilação simplificam a construção de projetos. Interfaces e _generics_ ampliam a reutilização, e o retorno de erros estabelece uma convenção comum entre componentes.

Essas facilidades trazem seus próprios compromissos, como a dependência do _runtime_, os custos da coleta de lixo e a necessidade de compreender mecanismos de abstração adicionais. Assim, a evolução histórica não torna a abordagem anterior necessariamente inadequada.

### 9.3. Em uma nova linguagem para domínio semelhante, quais características de cada uma preservaríamos e por quê?
Para uma nova linguagem destinada à programação de sistemas e infraestrutura, preservaríamos de **Modula-2** a tipagem estática, os contratos explícitos entre módulos, o encapsulamento e a simplicidade das construções. Também consideraríamos mecanismos seguros de controle de recursos para situações que exigem maior previsibilidade.

De **Go**, preservaríamos a automação da compilação e das dependências, as interfaces, a programação genérica com restrições de tipos, o gerenciamento automático de memória para aplicações gerais e o tratamento explícito de erros. Esses mecanismos favorecem produtividade, segurança e manutenção sem abandonar a organização modular. A combinação buscaria equilibrar controle e previsibilidade com reutilização e facilidade de desenvolvimento.

A principal conclusão do estudo é que não existe uma linguagem universalmente superior. Modula-2 e Go expressam prioridades de projeto de épocas e contextos distintos; seus mecanismos devem ser avaliados em função das necessidades da aplicação e dos trade-offs comprovados pelos exemplos e experimentos, e não apenas pela idade das linguagens.

---

## 10. Referências

A lista completa de especificações, livros e documentações oficiais utilizadas está disponível em [docs/referencias.md](docs/referencias.md).

---

## 11. Uso de Inteligência Artificial

Neste trabalho, foram utilizadas ferramentas de Inteligência Artificial generativa (como Gemini e ChatGPT) para apoio na organização do repositório, estruturação inicial das comparações, utilização correta do Docker, revisão de escrita e elaboração preliminar de exemplos. Todas as afirmações técnicas e códigos foram revisados e verificados pelo grupo em fontes oficiais e documentações das linguagens.
