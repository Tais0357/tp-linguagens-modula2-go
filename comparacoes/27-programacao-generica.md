# 27. Programação genérica

## Visão geral comparativa

Programação genérica permite expressar um algoritmo ou estrutura com parâmetros de tipo, preservando relações entre os tipos das entradas, das operações e dos resultados.

| Aspecto | Modula-2 PIM | Go 1.22 |
| --- | --- | --- |
| Parâmetros de tipo em código do usuário | Não disponíveis no recorte | Disponíveis em funções e tipos |
| Alternativa com segurança estática | Procedimentos especializados para tipos concretos | Uma implementação parametrizada com restrições |
| Operações permitidas | Determinadas pelos tipos concretos declarados | Determinadas pela constraint do parâmetro de tipo |
| Inferência de argumentos de tipo | Não se aplica | Disponível em muitas chamadas de funções genéricas |
| Reutilização com arrays de tamanhos diferentes | Open arrays com tipo do elemento fixado | Slices ou tipos genéricos, conforme o problema |

**Delimitação histórica importante:** não é correto afirmar que toda a família Modula-2 desconhece generics. A **ISO/IEC 10514-2:1998** especificou uma extensão opcional para programação genérica. Ela é distinta do PIM usado aqui e da linguagem ISO base. Não foi utilizada nem testada neste trabalho [M2]. Go também não nasceu com generics: o recurso entrou em **Go 1.18, em 2022** [G2].

## Mesmo problema: trocar dois valores

| Modula-2 | Go |
| --- | --- |
| [Genericos.mod](../modula2/avancados/Genericos.mod) | [genericos.go](../go/avancados/genericos.go) |

Em PIM, são declarados `TrocarInteiros` e `TrocarCaracteres`. A sequência de operações é a mesma, mas o tipo da variável temporária e dos parâmetros é específico em cada procedimento:

```modula2
PROCEDURE TrocarInteiros(VAR a, b: INTEGER);
VAR temporario: INTEGER;
BEGIN
  temporario := a; a := b; b := temporario;
END TrocarInteiros;
```

Em Go, uma única função atende ambos os casos:

```go
func trocar[T any](a, b *T) {
    *a, *b = *b, *a
}

type Par[T any] struct {
    Primeiro, Segundo T
}
```

`T` representa um tipo, não um valor. `any` é um alias de `interface{}` e, como constraint, admite qualquer tipo. Isso não permite qualquer operação sobre `T`: a função utiliza apenas atribuição e acesso por ponteiro, válidos nesse contrato. Os dois parâmetros de `trocar` apontam para valores do mesmo `T`.

O programa instancia `Par[int]` e `Par[rune]`. A chamada com inteiros infere `T`; a chamada com caracteres escreve `trocar[rune]` explicitamente. Usamos apenas `A` e `B`: isso não significa que `CHAR` de Modula-2 e `rune` de Go tenham o mesmo repertório de valores.

Saída comum aos dois programas:

```text
inteiros = 20 10
caracteres = B A
```

## Restrições e segurança

O mesmo exemplo Go inclui uma função com uma restrição mais específica:

```go
type Ordenavel interface { ~int | ~float64 | ~string }

func maior[T Ordenavel](a, b T) T {
    if a > b { return a }
    return b
}
```

`|` une conjuntos de tipos. `~int` inclui tipos cujo tipo subjacente é `int`, como `type Nota int`. A restrição autoriza `>` porque a operação existe para todos os tipos admitidos. Essa constraint particular não representa todos os tipos ordenáveis de Go: por exemplo, não lista `int64`.

Resultados adicionais de Go:

```text
maior Nota = 9
maior real = 3.5
maior string = bia
```

O [caso inválido de constraint](experimentos/modulo5/casos/constraint.go.txt) tenta chamar `maior(true, false)`. Ele é rejeitado na compilação: `bool` não satisfaz a restrição. Isso contrasta com uma abordagem baseada em `any` como valor e asserções de tipo em execução. **Uma variável `any` e um parâmetro de tipo `T any` são mecanismos diferentes.**

Em Modula-2, o [caso de parâmetro incompatível](experimentos/modulo5/casos/TipoIncompativel.mod.txt) confirma que uma variável `CHAR` não pode ser passada como parâmetro `VAR INTEGER`. A ausência de generics não significa ausência de checagem de tipos.

Um parâmetro `ARRAY OF INTEGER` permite variar o tamanho do array; o elemento continua sendo `INTEGER`. Ele não substitui um parâmetro de tipo. Alternativas com endereços e bytes também exigem convenções adicionais e não oferecem automaticamente o contrato de `T`.

## Mecanismo → decisão → consequências

| Etapa | Modula-2 PIM | Go |
| --- | --- | --- |
| Mecanismo | Especializações escritas pelo programador | Tipos e funções parametrizados, com constraints |
| Decisão observada | Manter os tipos concretos nas declarações do algoritmo | Permitir abstrair o tipo sem abandonar a verificação estática |
| Vantagem | Assinaturas imediatas e fáceis de inspecionar; pouca sintaxe adicional | Menos duplicação e manutenção compartilhada entre tipos |
| Desvantagem | Uma correção no algoritmo precisa ser repetida nas especializações | Exige compreender inferência, instanciação e conjuntos de tipos |
| Trade-off | Simplicidade local em troca de repetição | Maior reusabilidade em troca de maior complexidade no sistema de tipos |

Go não define generics como um pré-processador textual. Também não se pode concluir, apenas pelo código, que cada instanciação produzirá uma cópia de código de máquina ou terá custo zero. Estratégias de compilação são questões da implementação.

## Execução e fontes

- **[M1]** GNU. [GM2 13.4: gramática de tipos e procedimentos](https://gcc.gnu.org/onlinedocs/gcc-13.4.0/gm2/EBNF.html).
- **[M2]** ISO. [ISO/IEC 10514-2:1998 — Generics Modula-2, resumo e relação com a linguagem base](https://www.iso.org/standard/20792.html). A consulta foi ao resumo público, não ao texto integral pago.
- **[G1]** Go. [Especificação: parâmetros de tipo](https://go.dev/ref/spec#Type_parameter_declarations) e [instanciações](https://go.dev/ref/spec#Instantiations).
- **[G2]** Griesemer; Taylor. [An Introduction to Generics](https://go.dev/blog/intro-generics), 2022.

