# 28. Sobrecarga

## Conceito e comparação

Sobrecarga permite associar um mesmo nome ou operador a operações diferentes, selecionadas segundo regras da linguagem. Distinguir **operações predefinidas** de **sobrecarga declarada pelo usuário** evita concluir incorretamente que a linguagem oferece um recurso geral apenas porque `+` funciona com inteiros e reais.

| Aspecto | Modula-2 PIM | Go 1.22 |
| --- | --- | --- |
| Mesmo nome de procedimento/função no mesmo escopo, diferenciando apenas parâmetros | Não | Não |
| Mesmo nome de método em tipos receptores diferentes | Não há métodos de receptor como os de Go | Sim; cada tipo tem seu conjunto de métodos |
| Dois métodos de mesmo nome no mesmo tipo, diferenciados pelos parâmetros | Não se aplica ao modelo PIM | Não |
| Definir o significado de `+` para um tipo do usuário | Não | Não |
| Operações predefinidas com tipos diferentes | Sim: por exemplo, `+` para números e união de conjuntos | Sim: por exemplo, `+` para números e concatenação de strings |
| Alternativa para funções do usuário | Nomes específicos para cada operação | Nomes específicos ou uma função genérica, quando a operação e a constraint permitirem |

O `Area()` de `Quadrado` e o `Area()` de `Retangulo`, no tópico 26, pertencem a tipos receptores diferentes. Isso não autoriza declarar `Area(int)` e `Area(float64)` para um único tipo. Também não cria herança ou sobrescrita de métodos de uma superclasse.

## Mesmo problema: somar números de dois tipos

| Modula-2 | Go |
| --- | --- |
| [Sobrecarga.mod](../modula2/avancados/Sobrecarga.mod) | [sobrecarga.go](../go/avancados/sobrecarga.go) |

Modula-2 utiliza nomes distintos:

```modula2
PROCEDURE SomarInteiros(a, b: INTEGER): INTEGER;
BEGIN RETURN a + b; END SomarInteiros;

PROCEDURE SomarReais(a, b: REAL): REAL;
BEGIN RETURN a + b; END SomarReais;
```

Go utiliza a mesma estratégia:

```go
func somarInteiros(a, b int) int { return a + b }
func somarReais(a, b float64) float64 { return a + b }
```

Saída comum:

```text
soma inteira = 5
soma real = 6.0
```

O programa Modula-2 verifica se a soma real é `6.0` e imprime esse texto somente se a comparação for verdadeira; em caso contrário imprime `FALHA`. Os valores `2.5`, `3.5` e `6.0` são exatamente representáveis em binário. A escolha evita confundir o experimento de sobrecarga com formatos de impressão de `REAL`.

Go acrescenta:

```text
concatenacao = Modula-2 e Go
```

A concatenação com `+` é predefinida em Go. PIM não oferece essa concatenação por `+`; pode-se usar rotinas de manipulação de caracteres/strings. Nenhum dos casos permite ao programador inventar um novo significado de `+`.

## Evidência por rejeição de compilação

O [caso Go](experimentos/modulo5/casos/sobrecarga.go.txt) tenta declarar duas funções `somar` no mesmo escopo: uma para inteiros e outra para reais. O compilador o rejeita por redeclaração. A tentativa equivalente em [Modula-2](experimentos/modulo5/casos/SemSobrecarga.mod.txt) expôs um erro interno do GM2 14.2, registrado no experimento. Um erro interno é um defeito da implementação, não uma evidência adequada da regra semântica. Por isso, essa tentativa não integra a contagem de rejeições verificadas; a descrição de PIM se apoia também nas regras de declarações da linguagem.

O [caso de operador Go](experimentos/modulo5/casos/operador.go.txt) tenta somar dois valores `Vetor`, um `struct`. É rejeitado: definir esse tipo não define a operação `+`. Uma função ou método `Somar` seria uma alternativa explícita.

Os arquivos inválidos têm extensão `.txt` para não serem tratados como exemplos executáveis pelo script geral. `run_modulo5.sh` copia os cinco casos automatizados para arquivos temporários com a extensão da linguagem e exige a rejeição pelo motivo esperado. O caso adicional `SemSobrecarga.mod.txt` fica separado, com a limitação do compilador documentada.

Uma função `somar[T ...]` seria **uma declaração genérica com instanciações**, não múltiplas funções que concorrem pela escolha de uma assinatura. Essa distinção conecta este tópico ao tópico 27.

## Mecanismo → decisão → consequências

| Etapa | Resultado da comparação |
| --- | --- |
| Mecanismo | Ambas restringem as operações definidas pelo usuário a nomes e contratos explicitamente declarados |
| Decisão | Em Go, a FAQ relaciona a ausência de sobrecarga à simplificação do despacho e à redução de confusões. Em PIM, a gramática e a rejeição observada delimitam o mecanismo; não atribuímos uma intenção histórica sem fonte |
| Vantagem | Facilita localizar a função chamada e reconhecer a operação durante a leitura; reduz regras de resolução por assinatura |
| Desvantagem | Exige nomes adicionais e pode tornar bibliotecas numéricas menos próximas da notação matemática |
| Trade-off | Previsibilidade e legibilidade das chamadas em troca de menor concisão para certas APIs e tipos matemáticos |

Este é um ponto em que a linguagem contemporânea conserva uma restrição também presente no recorte histórico. A comparação não pressupõe que uma linguagem mais recente precise oferecer mais formas de sobrecarga.

## Execução e fontes


- **[M1]** GNU. [GM2 13.4: gramática](https://gcc.gnu.org/onlinedocs/gcc-13.4.0/gm2/EBNF.html) e [procedimentos predefinidos](https://gcc.gnu.org/onlinedocs/gcc-13.4.0/gm2/Standard-procedures.html).
- **[G1]** Go. [FAQ: Why does Go not support overloading of methods and operators?](https://go.dev/doc/faq#overloading).
- **[G2]** Go. [Especificação: declarações](https://go.dev/ref/spec#Declarations_and_scope), [métodos](https://go.dev/ref/spec#Method_declarations) e [operadores](https://go.dev/ref/spec#Operators).

