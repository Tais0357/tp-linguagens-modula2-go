# Experimento 2 — Polimorfismo, generics, sobrecarga e erros

## Pergunta e método

Como Modula-2 PIM e Go permitem reutilizar operações com segurança de tipos e comunicar falhas? O experimento verifica comportamentos e restrições por compilação e execução. Não mede velocidade, consumo de memória nem tamanho de executáveis.

Foram escritos quatro pares de programas pequenos, cinco casos inválidos automatizados e uma tentativa adicional que revelou um defeito do compilador GM2. Os programas válidos precisam produzir as saídas previstas; os cinco casos automatizados precisam ser rejeitados pelo motivo esperado. O script encerra com código diferente de zero diante de uma falha inesperada. Os diagnósticos são conferidos por categoria, sem exigir números de linha ou mensagens inteiramente idênticas entre versões.

## Ambiente efetivamente utilizado nesta validação

| Item | Valor |
| --- | --- |
| Data | 01/12/2026 |
| Sistema | Debian GNU/Linux 13, Linux x86_64 |
| Go | `go version go1.22.2 linux/amd64` |
| GNU Modula-2 | `x86_64-linux-gnu-gm2-14 (Debian 14.2.0-19) 14.2.0` |
| Dialeto dos exemplos Modula-2 | PIM, opção `-fpim` |
| Bibliotecas | Biblioteca padrão Go; bibliotecas fornecidas pelo GNU Modula-2, incluindo `InOut` |
| Dependências dos scripts | Bash e utilitários usuais de Linux (`mktemp`, `grep`, `diff`, `cp`, `head`, `cat`) |

**Diferença em relação ao ambiente anterior do grupo:** o Dockerfile original usa Ubuntu 24.04, e o README registra uma execução anterior com GM2 13.3 e Go 1.22.2. Os testes deste módulo foram realizados diretamente no ambiente acima, com **GM2 14.2**, não dentro desse container. Não apresentamos o Docker original como reexecutado ou validado nesta etapa. Os exemplos não utilizam recursos posteriores ao Go 1.22 nem extensões Modula-2 que substituam os mecanismos PIM apresentados.

As ferramentas foram disponibilizadas localmente para a validação. O GM2 recebeu ajustes de caminhos para localizar seus próprios compilador e bibliotecas nessa instalação local; o dialeto permaneceu `-fpim`. Não é necessário reproduzir esses caminhos ao utilizar uma instalação normal das ferramentas. O script admite `GO_BIN` e `GM2_BIN` para selecionar os executáveis.


## Verificações

| Caso | Resultado exigido | O que demonstra |
| --- | --- | --- |
| Polimorfismo, nas duas linguagens | Áreas 9 e 12 | Callback com assinatura fixa em PIM; tipos distintos satisfazendo a interface Go |
| Troca de valores, nas duas linguagens | Inteiros `20 10`; caracteres `B A` | Especializações PIM versus uma função Go com parâmetro de tipo |
| Constraint Go | Maior nota 9, maior real 3.5, maior string `bia` | Tipo definido com subjacente `int`, mais instâncias `float64` e `string` |
| Soma, nas duas linguagens | Soma inteira 5 e soma real 6.0 | Funções explicitamente nomeadas; operadores numéricos predefinidos |
| Falhas esperadas, nas duas linguagens | Resultado 4, identificação do divisor zero e continuação | Validação do argumento e tratamento por retorno explícito |
| Encadeamento de erro Go | `errors.Is = true` | O erro original continua identificável após `%w` |
| Panic Go | Limpeza, recuperação, continuação do chamador | Ordem LIFO de `defer` e posição da retomada |
| Duas funções de mesmo nome em Go | Rejeição com `redeclared` | Ausência de sobrecarga por assinatura |
| Duas funções de mesmo nome em PIM, tentativa adicional | GM2 14.2 apresentou erro interno | Limitação da implementação, fora da contagem de verificações semânticas |
| `bool` na constraint de ordenação | Rejeição com `does not satisfy` | Restrição verificada na compilação |
| Tipo Go sem `Area()` | Rejeição com `does not implement` | Contrato de interface verificado na compilação |
| Soma de dois structs Go | Rejeição de operação inválida | Tipo definido pelo usuário não adquire `+` automaticamente |
| `CHAR` como parâmetro `VAR INTEGER` | Rejeição por incompatibilidade | Segurança estática do procedimento especializado PIM |

O [registro integral da execução](../../docs/resultados-modulo5.txt) contém versões, saídas e diagnósticos dos cinco casos automatizados. Os fontes inválidos ficam em [modulo5/casos](modulo5/casos), com sufixo `.txt`, para não interferirem na execução geral dos exemplos. O script usa cópias temporárias e as remove ao terminar.

### Limitação encontrada no GM2 14.2

O fonte `SemSobrecarga.mod.txt`, ao declarar dois procedimentos `Somar` de assinaturas diferentes, provocou `internal compiler error: ProcedureSym kind has not yet been declared` no GNU Modula-2 14.2. O [diagnóstico registrado](../../docs/diagnostico-gm2-redeclaracao.txt) é separado do resultado principal. Essa falha não foi contabilizada como rejeição semântica correta e não indica suporte a sobrecarga. O comportamento pode diferir em outras versões. Os quatro exemplos Modula-2 válidos compilaram e executaram normalmente.


## Interpretação e comparação histórica

| Diferença | Consequência e trade-off |
| --- | --- |
| Procedimentos com assinatura fixa × interfaces de métodos | PIM permite escolher manualmente um comportamento; Go permite que representações diferentes atendam ao mesmo contrato. O primeiro exige conexões explícitas; o segundo exige compreender conjuntos de métodos e valores de interface |
| Especializações PIM × parâmetros de tipo Go | PIM mantém cada assinatura concreta e repete o algoritmo. Go concentra a implementação e verifica constraints, acrescentando conceitos de instanciação e inferência |
| Protocolo de estados × convenção `error` com encadeamento | Ambos tornam a falha visível no fluxo normal. Go oferece uma convenção compartilhada e bibliotecas para preservar causas; PIM permite um protocolo pequeno e específico, que precisa ser organizado pela aplicação |

A ausência de sobrecarga pelo usuário é uma convergência. As duas linguagens podem privilegiar chamadas explícitas mesmo pertencendo a momentos históricos distintos.

Para um sistema com poucos tipos e poucos estados de falha, procedimentos especializados e enumerações podem ser suficientes e fáceis de inspecionar. Para bibliotecas reutilizáveis e muitas representações, interfaces e generics evitam trabalho repetido. Uma nova linguagem poderia preservar contratos claros, checagem estática e operações previsíveis, oferecendo abstrações de tipos e uma convenção consistente para erros. Essa é uma avaliação dos exemplos, não uma prova de superioridade universal.

## Limites e referências

Os testes exercitam entradas escolhidas e categorias específicas de erro. Não provam a ausência de defeitos em qualquer programa nem a inexistência de mecanismos em outros dialetos. A ausência de generics PIM e as diferenças ISO são fundamentadas também na documentação.

As referências primárias e a análise detalhada estão nos tópicos [26](../26-polimorfismo.md), [27](../27-programacao-generica.md), [28](../28-sobrecarga.md) e [29](../29-tratamento-excecoes.md), e em [docs/referencias.md](../../docs/referencias.md).
