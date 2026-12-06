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
├── README.md              # Documento principal e índice do trabalho
├── LICENSE                # Licença MIT
├── Dockerfile             # Ambiente reproduzível (Ubuntu 24.04 + gm2 + go)
├── docker-compose.yml     # Serviços para terminal, experimento e exemplos
├── scripts/               # Scripts automatizados de execução no container
│   ├── run_experimento.sh # Executa e mede o Experimento 1
│   ├── run_modulo4.sh     # Compila e executa os dez exemplos do Bloco 4
│   ├── run_modulo5.sh     # Valida os exemplos e restrições do módulo 5
│   └── run_exemplos.sh    # Compila e executa os exemplos de Go e Modula-2
├── docs/
│   ├── referencias.md     # Referências bibliográficas e oficiais
│   └── apresentacao.pdf   # Slides da apresentação final (a adicionar)
├── comparacoes/           # Análises comparativas dos 29 tópicos obrigatórios
│   └── experimentos/      # Experimentos comparativos reproduzíveis
├── modula2/               # Códigos-fonte dos exemplos em Modula-2 (.mod)
└── go/                    # Códigos-fonte dos exemplos em Go (.go)
```

---

## 5. Ambiente e Reprodutibilidade

Para garantir que todos os exemplos e experimentos sejam executados pelo professor nas mesmas condições, o repositório disponibiliza um ambiente containerizado via **Docker** (`Dockerfile` e `docker-compose.yml`):

- **Sistema Operacional (Container):** Ubuntu 24.04 LTS (`Linux x86_64`, validado em Docker/WSL2)
- **Modula-2:** GNU Modula-2 (`gm2 (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`, dialeto padrão `-fpim`)
- **Go:** Go Toolchain (`go version go1.22.2 linux/amd64`)
- **Ferramentas auxiliares no container:** `time` (`/usr/bin/time -v`), `binutils` (`size`), `ldd`, `file`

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

#### Bloco 4 — tópicos 21 a 25

```bash
docker compose build ambiente
docker compose run --rm -T ambiente bash scripts/run_modulo4.sh
```

O script ele vai informa as versões dos compiladores, compila e executa um exemplo por linguagem em cada tópico e encerra com código diferente de zero se algum comando falhar. No tópico 25, o script compila as unidades e gera os executáveis em um diretório temporário. Consulte a [saída registrada no Docker](docs/resultados-modulo4.txt).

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

_(Em construção — serão consolidadas aqui a tabela comparativa geral e a análise aprofundada de pelo menos três diferenças históricas e seus trade-offs.)_

---

## 9. Conclusão

_(Em construção — responderá às três questões obrigatórias:)_

1. **Quais decisões de projeto de Modula-2 ainda são interessantes atualmente?**
2. **Quais problemas ou limitações são tratados de maneira diferente em Go?**
3. **Em uma nova linguagem para domínio semelhante, quais características de cada uma preservaríamos e por quê?**

---

## 10. Referências

A lista completa de especificações, livros e documentações oficiais utilizadas está disponível em [docs/referencias.md](docs/referencias.md).

---

## 11. Uso de Inteligência Artificial

Neste trabalho, foram utilizadas ferramentas de Inteligência Artificial generativa (como Gemini e ChatGPT) para apoio na organização do repositório, estruturação inicial das comparações, utilização correta do Docker, revisão de escrita e elaboração preliminar de exemplos. Todas as afirmações técnicas e códigos foram revisados e verificados pelo grupo em fontes oficiais e documentações das linguagens.
