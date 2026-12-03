# 29. Tratamento de exceções e erros

## Delimitação: linguagem, dialeto e biblioteca

O título do enunciado não significa que toda linguagem deva oferecer `try/catch`. Também é preciso investigar as alternativas para sinalizar, propagar e tratar falhas.

| Aspecto | Modula-2 PIM | Go 1.22 |
| --- | --- | --- |
| Tratamento estruturado com `try/catch` | Não integra o PIM | Não existe com essa sintaxe |
| Falhas esperadas | Convenção com estado de retorno e parâmetros `VAR`, entre outras alternativas | Convenção de retorno `(resultado, error)` e teste de `err` |
| Propagação no exemplo | Cada camada retorna o estado recebido | Cada camada retorna o erro; pode adicionar contexto |
| Representação usada | Enumeração definida pela aplicação | Interface predefinida `error`, com método `Error() string` |
| Desvio excepcional da execução | Depende do dialeto e dos recursos da implementação; não é fornecido pelo nosso protocolo de estados | `panic` e `recover`, com chamadas adiadas por `defer` |
| Limpeza de recursos | Deve ser organizada explicitamente no fluxo do exemplo PIM | `defer` executa ações na saída da função, inclusive durante o desenrolamento de um panic |

**PIM não representa toda a família Modula-2.** A linguagem ISO inclui tratamento com blocos `EXCEPT` e o módulo `EXCEPTIONS`. A documentação GNU apresenta esse mecanismo e recursos de verificação do runtime. Isso é diferente de concluir que o PIM original tenha esse recurso ou que selecionar `-fpim` elimine todas as extensões GNU. Nosso exemplo principal utiliza somente retorno explícito de estados e não depende dessas extensões [M1, M2, M3].

O suporte de um compilador a exceções e suas opções de checagem também não define o comportamento de todas as implementações. A GNU documenta diferenças de tratamento de falhas de hardware e recomenda verificações de software para portabilidade. Não executamos uma divisão real por zero para inferir uma regra universal de Modula-2 [M2].

## Mesmo problema: divisão válida e divisor zero

| Modula-2 | Go |
| --- | --- |
| [Erros.mod](../modula2/avancados/Erros.mod) | [erros.go](../go/avancados/erros.go) |

Em Modula-2:

```modula2
TYPE Estado = (sucesso, divisaoPorZero);

PROCEDURE Dividir(a, b: INTEGER; VAR resultado: INTEGER): Estado;
BEGIN
  IF b = 0 THEN RETURN divisaoPorZero; END;
  resultado := a DIV b;
  RETURN sucesso;
END Dividir;
```

O estado informa se `resultado` pode ser lido. O procedimento intermediário `Calcular` propaga o estado, e o chamador só usa o resultado quando recebe `sucesso`.

Saída:

```text
resultado = 4
erro = divisao por zero
programa continua
```

Em Go:

```go
func dividir(a, b int) (int, error) {
    if b == 0 { return 0, errDivisaoPorZero }
    return a / b, nil
}
```

O retorno `nil` indica sucesso nessa convenção. Na falha, o zero retornado não representa um resultado válido da operação. `calcular` acrescenta contexto com `fmt.Errorf("calcular: %w", err)`. O `%w` preserva o encadeamento; `errors.Is` reconhece o erro original sem comparar textos. `errors.New`, `errors.Is` e `fmt.Errorf` são recursos da biblioteca padrão, não novas palavras-chave [G3].

Primeira parte da saída Go:

```text
resultado = 4
erro = calcular: divisao por zero
errors.Is = true
programa continua
```

Usamos dividendos positivos e divisão inteira em ambos os exemplos. Assim, diferenças de divisão de valores negativos entre dialetos não interferem nesta comparação.

## `panic`, `defer` e `recover`

O programa Go também contém uma demonstração separada de falha excepcional. Não utiliza `panic` para substituir o tratamento normal do divisor zero.

```go
func demonstrarPanic() {
    defer func() {
        if falha := recover(); falha != nil {
            fmt.Println("recover =", falha)
        }
    }()
    defer fmt.Println("defer = limpeza")
    panic("falha demonstrativa")
}
```

Saída adicional:

```text
defer = limpeza
recover = falha demonstrativa
chamador continua apos recover
```

As funções adiadas executam em ordem inversa ao registro: primeiro a limpeza, depois a função que chama `recover`. Ao recuperar o panic, `demonstrarPanic` termina e seu chamador prossegue após a chamada. **Não há retorno ao ponto em que `panic` ocorreu.** `recover` precisa ser chamado diretamente por uma função adiada, na mesma goroutine do panic. Um `recover` no chamador não captura um panic de outra goroutine [G1, G2].

`error` é um valor e não provoca desenrolamento automático da pilha. Já `panic` interrompe o fluxo normal, executando os `defer` durante a propagação; sem recuperação, termina o programa. O compilador não exige que todo `error` retornado seja tratado. É possível descartá-lo, portanto a convenção melhora o contrato, mas ainda depende de disciplina.

## Mecanismo → decisão → consequências

| Etapa | Modula-2 PIM | Go |
| --- | --- | --- |
| Mecanismo | Estado enumerado e resultado por `VAR` | Múltiplos retornos, `error` e bibliotecas; mecanismo separado de panic/recover |
| Decisão observada | Organizar a falha no fluxo comum com um protocolo da aplicação | Padronizar erros como valores e reservar um caminho separado para falhas excepcionais |
| Vantagem | Fluxo local visível; enumeração restringe os estados previstos | Convenção compartilhada pelas bibliotecas; contexto encadeado; limpeza com `defer` |
| Desvantagem | Cada API precisa definir e propagar seu protocolo; o resultado pode ser lido indevidamente | Testes repetitivos de `err`; erros podem ser ignorados; recuperação indiscriminada pode esconder defeitos |
| Trade-off | Controle explícito com maior trabalho de padronização | Melhor interoperabilidade dos erros com maior quantidade de código de verificação |

O enum de PIM é adequado para poucas falhas conhecidas. O modelo Go favorece bibliotecas que precisam acrescentar contexto e reconhecer causas ao atravessar camadas. A diferença não é “Modula-2 falha e Go trata”: ambos os programas detectam o divisor zero e continuam.

## Execução e fontes



- **[M1]** GNU. [GM2 13.4: dialetos suportados](https://gcc.gnu.org/onlinedocs/gcc-13.4.0/gm2/Dialect.html).
- **[M2]** GNU. [GM2 13.4: implementação de exceções](https://gcc.gnu.org/onlinedocs/gcc-13.4.0/gm2/Exceptions.html).
- **[M3]** GNU. [Exemplo de tratamento de exceções no dialeto ISO](https://gcc.gnu.org/onlinedocs/gm2/Exception-handling.html) e [módulo EXCEPTIONS, série GCC 13](https://gcc.gnu.org/onlinedocs/gcc-13.5.0/gm2/gm2-libs-iso_002fEXCEPTIONS.html). Consultados para distinguir os dialetos; não são exemplos ISO executados neste módulo.
- **[G1]** Go. [Especificação: tratamento de panics](https://go.dev/ref/spec#Handling_panics) e [defer](https://go.dev/ref/spec#Defer_statements).
- **[G2]** Gerrand. [Defer, Panic, and Recover](https://go.dev/blog/defer-panic-and-recover), 2010; [FAQ: exceções](https://go.dev/doc/faq#exceptions).
- **[G3]** Go. [Pacote errors](https://pkg.go.dev/errors) e [fmt.Errorf](https://pkg.go.dev/fmt#Errorf).

