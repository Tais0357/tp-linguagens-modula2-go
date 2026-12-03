# 26. Polimorfismo

## Recorte e conceito

Polimorfismo permite utilizar uma operação ou abstração em situações que envolvem tipos diferentes. É necessário distinguir **polimorfismo paramétrico**, **uso de interfaces** e **sobrecarga**. Passar um procedimento como argumento é abstração de comportamento; isso, isoladamente, não torna uma função genérica quanto aos tipos dos dados.

O recorte histórico é **Modula-2 PIM**, compilado com `gm2 -fpim`. Em Go, os exemplos utilizam recursos disponíveis em **Go 1.22.2**. As consequências abaixo são nossa análise dos mecanismos, não citações de intenções dos projetistas.

## Visão geral comparativa

| Mecanismo | Modula-2 PIM | Go 1.22 |
| --- | --- | --- |
| Interface de métodos satisfeita por tipos diferentes | Não possui esse mecanismo nativo | Interfaces básicas, satisfeitas implicitamente pelo conjunto de métodos |
| Parâmetros de tipo definidos pelo programador | Não possui no recorte PIM | Funções e tipos genéricos, desde Go 1.18 |
| Hierarquia de classes | Não possui | Não possui herança de classes; interfaces e composição atendem outras formas de reutilização |
| Abstração de comportamento | Tipos `PROCEDURE` e passagem de procedimentos | Valores `func`, métodos e interfaces |
| Operações predefinidas aplicáveis a tipos diferentes | Por exemplo, operadores numéricos e `ABS` | Por exemplo, operadores numéricos e `len` |

Interfaces em Go permitem programação polimórfica sem uma relação declarada de herança. A satisfação de uma interface básica é estrutural: os métodos necessários, com as assinaturas correspondentes, devem existir. Não há palavra-chave `implements`. Isso não implica subtipagem geral nem conversão automática entre assinaturas de métodos [G1, G2].

## Mesmo problema: calcular áreas

Os programas calculam a área de um quadrado de lado 3 e de um retângulo 3 por 4.

| Modula-2 | Go |
| --- | --- |
| [Polimorfismo.mod](../modula2/avancados/Polimorfismo.mod) | [polimorfismo.go](../go/avancados/polimorfismo.go) |

Em Modula-2, o núcleo é:

```modula2
TYPE CalculoArea = PROCEDURE(INTEGER, INTEGER): INTEGER;

PROCEDURE MostrarArea(calcular: CalculoArea; a, b: INTEGER);
BEGIN
  WriteString("area = "); WriteInt(calcular(a, b), 0); WriteLn;
END MostrarArea;
```

O chamador passa `AreaQuadrado` ou `AreaRetangulo`. A assinatura dos dados permanece fixa em `INTEGER`: trata-se de uma alternativa por despacho manual, não de generics nem de uma interface de objetos. O segundo argumento do quadrado não é usado, mostrando a adaptação necessária para compartilhar essa assinatura.

Em Go, cada representação tem seus próprios campos e implementa `Area() int`:

```go
type Figura interface { Area() int }

func mostrarArea(f Figura) {
    fmt.Println("area =", f.Area())
}
```

`Quadrado` contém apenas `Lado`; `Retangulo` contém `Largura` e `Altura`. `mostrarArea` aceita os dois tipos sem conhecê-los individualmente. As atribuições `var _ Figura = Quadrado{}` e `var _ Figura = Retangulo{}` verificam o contrato durante a compilação.

Saída dos dois programas:

area = 9
area = 12


O [caso inválido de interface](experimentos/modulo5/casos/interface.go.txt) tenta passar `struct{}{}`, sem método `Area`. O compilador Go o rejeita. A verificação do contrato ocorre estaticamente, mesmo quando uma chamada por interface pode selecionar o método em execução.

## Mecanismo → decisão → consequências

| Etapa | Modula-2 PIM | Go |
| --- | --- | --- |
| Mecanismo | Procedimento recebido como valor, com assinatura fixa | Parâmetro de interface e métodos de tipos concretos |
| Decisão observada | Reutilizar comportamento por procedimentos explicitamente conectados | Definir o comportamento requerido sem listar os tipos que o oferecem |
| Vantagem | Assinatura simples; dependências explícitas; boa adequação a callbacks pequenos | Maior reusabilidade e modificabilidade: acrescentar uma figura não exige alterar `mostrarArea` |
| Desvantagem | O programador conecta manualmente a operação aos dados; a assinatura comum pode exigir adaptações | Exige compreender conjuntos de métodos e valores de interface; uma interface grande aumenta o acoplamento |
| Trade-off | Menos mecanismos de tipos, mais trabalho de organização | Contratos flexíveis e checados, com um modelo de abstração mais amplo |

Não se conclui que a chamada Modula-2 seja sempre mais rápida. Ambos os exemplos podem envolver chamadas indiretas, e otimizações podem eliminá-las. Não medimos desempenho neste experimento.

## Comparação histórica

O procedimento parametrizado é suficiente para trocar um cálculo pequeno mantendo dados homogêneos. Interfaces são mais adequadas quando representações diferentes precisam oferecer um contrato comum. A escolha histórica continua útil em callbacks e sistemas pequenos; o mecanismo de Go reduz a necessidade de conectar manualmente cada representação à operação.

## Execução e fontes

Execute `bash scripts/run_modulo5.sh` na raiz. Os resultados e as versões efetivamente testadas estão no [Experimento 2](experimentos/02-recursos-avancados-erros.md).

- **[M1]** GNU. [GM2 13.4: gramática, especialmente `ProcedureType` e declarações](https://gcc.gnu.org/onlinedocs/gcc-13.4.0/gm2/EBNF.html).
- **[G1]** Go. [Especificação: interfaces e conjuntos de métodos](https://go.dev/ref/spec#Interface_types).
- **[G2]** Go. [FAQ: sistema de tipos e implementação implícita de interfaces](https://go.dev/doc/faq#implements_interface).
- **[G3]** Griesemer; Taylor. [An Introduction to Generics](https://go.dev/blog/intro-generics), 2022.

