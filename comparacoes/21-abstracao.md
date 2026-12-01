# 21. Abstração

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Abstração de dados** | O tipo `Retangulo` reúne as dimensões em um `RECORD`. Procedimentos recebem ou retornam valores desse tipo. | O tipo `retangulo` reúne as dimensões em uma `struct`. A função `novoRetangulo` cria o valor e os métodos usam um receptor desse tipo. |
| **Abstração de processos** | `MostrarMedidas` coordena as chamadas a `Area` e `Perimetro` e cuida da saída. | `mostrarMedidas` chama os métodos `area` e `perimetro` e cuida da saída. |
| **Fronteira de visibilidade** | Em uma biblioteca, um `DEFINITION MODULE` descreve a interface e um `IMPLEMENTATION MODULE` contém sua implementação. | Em uma biblioteca, os identificadores exportados compõem a interface do pacote. Campos com inicial minúscula ficam acessíveis somente no próprio pacote. |

---

## Exemplo Comparativo de Código

Os dois programas criam um retângulo de largura 5 e altura 3 e exibem suas medidas. Os exemplos assumem dimensões inteiras positivas e resultados que cabem no tipo inteiro.

### Modula-2 (`modula2/subprogramas/Abstracao.mod`)

```modula2
MODULE Abstracao;

FROM InOut IMPORT WriteString, WriteInt, WriteLn;

TYPE
  Retangulo = RECORD
    largura, altura: INTEGER;
  END;

PROCEDURE NovoRetangulo(largura, altura: INTEGER): Retangulo;
VAR
  r: Retangulo;
BEGIN
  r.largura := largura;
  r.altura := altura;
  RETURN r;
END NovoRetangulo;

PROCEDURE Area(r: Retangulo): INTEGER;
BEGIN
  RETURN r.largura * r.altura;
END Area;

PROCEDURE Perimetro(r: Retangulo): INTEGER;
BEGIN
  RETURN 2 * (r.largura + r.altura);
END Perimetro;

PROCEDURE MostrarMedidas(r: Retangulo);
BEGIN
  WriteString("Area: "); WriteInt(Area(r), 0); WriteLn;
  WriteString("Perimetro: "); WriteInt(Perimetro(r), 0); WriteLn;
END MostrarMedidas;

BEGIN
  MostrarMedidas(NovoRetangulo(5, 3));
END Abstracao.
```

### Go (`go/subprogramas/abstracao.go`)

```go
package main

import "fmt"

type retangulo struct {
	largura int
	altura  int
}

func novoRetangulo(largura, altura int) retangulo {
	return retangulo{largura: largura, altura: altura}
}

func (r retangulo) area() int {
	return r.largura * r.altura
}

func (r retangulo) perimetro() int {
	return 2 * (r.largura + r.altura)
}

func mostrarMedidas(r retangulo) {
	fmt.Println("Area:", r.area())
	fmt.Println("Perimetro:", r.perimetro())
}

func main() {
	mostrarMedidas(novoRetangulo(5, 3))
}
```

**Saída esperada**

```text
Area: 15
Perimetro: 16
```

Na raiz do repositório, abra o serviço `ambiente` com `docker compose run --rm ambiente`. No terminal do contêiner, execute os comandos abaixo.

```bash
gm2 -fpim -o /tmp/abstracao modula2/subprogramas/Abstracao.mod
/tmp/abstracao
go run go/subprogramas/abstracao.go
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Abstração de Dados com `RECORD` em Modula-2 e `struct` em Go

* **Mecanismo.** Em Modula-2, `Retangulo` reúne as dimensões em um `RECORD`. Em Go, `retangulo` reúne as dimensões em uma `struct`. Os exemplos criam o valor por meio de `NovoRetangulo` ou `novoRetangulo`.
* **Decisão de projeto.** Modula-2 associa os cálculos ao tipo pelo parâmetro `r: Retangulo`. Go usa um receptor `r retangulo`, o que permite chamar `r.area()` e `r.perimetro()`. Nos dois casos, os cálculos recebem o retângulo por valor.
* **Vantagem / Desvantagem / Trade-off.** Agrupar as dimensões simplifica as assinaturas e deixa explícito que elas descrevem o mesmo objeto. Nos exemplos, o cliente pertence ao mesmo módulo ou pacote e pode acessar os campos. Em uma biblioteca, uma interface de módulo em Modula-2 ou campos não exportados em Go permitem restringir esse acesso.

### 2. Abstração de Processos com Procedimento em Modula-2 e Função em Go

* **Mecanismo.** `MostrarMedidas`, em Modula-2, e `mostrarMedidas`, em Go, calculam e exibem área e perímetro a partir de uma única chamada. Aqui, processo significa uma tarefa expressa por um subprograma.
* **Decisão de projeto.** Os cálculos retornam números. A rotina de saída chama os dois cálculos e define como apresentar seus resultados.
* **Vantagem / Desvantagem / Trade-off.** O cliente pode pedir o relatório completo ou reutilizar os cálculos isoladamente. A divisão acrescenta uma rotina ao exemplo, mas permite alterar a saída sem mexer nas fórmulas.
