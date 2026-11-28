# 10. Strings

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Tipo nativo** | Não existe tipo `STRING` primitivo; strings são `ARRAY [0..n] OF CHAR` | Tipo nativo `string` (estrutura interna com ponteiro para bytes + tamanho em bytes) |
| **Delimitação de tamanho** | Tamanho máximo fixo em compilação; terminada pelo caractere nulo `0C` quando menor que o array | Tamanho dinâmico armazenado explicitamente no cabeçalho da string (sem caractere terminador nulo) |
| **Codificação** | ASCII (1 byte por `CHAR`) | Sequência de bytes arbitrários, tratada por convenção e pela linguagem como **UTF-8** |
| **Mutabilidade** | **Mutável** (é possível alterar caracteres diretamente via `s[i] := 'X'`) | **Imutável** (não é possível alterar `s[i]`; modificações geram uma nova string ou exigem conversão para `[]byte`/`[]rune`) |
| **Operações nativas** | Muito limitadas na linguagem; operações como concatenação e tamanho ficam em módulos de biblioteca (`Strings`) | Operadores nativos (`+`, `==`, `<`), `len(s)` (em bytes), fatiamento (`s[a:b]`) e pacotes padrão ricos (`strings`, `unicode/utf8`) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo demonstram criação, concatenação, medição de tamanho e a diferença de mutabilidade entre as duas linguagens.

### Modula-2 (`modula2/tipos/strings.mod`)
```modula2
MODULE StringsDemo;

FROM InOut IMPORT WriteString, WriteCard, WriteLn;
FROM Strings IMPORT Concat, Length;

VAR
  saudacao: ARRAY [0..15] OF CHAR;
  alvo: ARRAY [0..15] OF CHAR;
  mensagem: ARRAY [0..31] OF CHAR;

BEGIN
  saudacao := "Ola, ";
  alvo := "Modula-2";

  (* Mutabilidade direta: altera um caractere no array *)
  saudacao[0] := 'o';

  Concat(saudacao, alvo, mensagem);

  WriteString("Mensagem: "); WriteString(mensagem); WriteLn;
  WriteString("Tamanho: "); WriteCard(Length(mensagem), 0); WriteLn;
END StringsDemo.
```

### Go (`go/tipos/strings.go`)
```go
package main

import (
	"fmt"
	"unicode/utf8"
)

func main() {
	saudacao := "Olá, "
	alvo := "Go"

	// saudacao[0] = 'o' // ERRO DE COMPILACAO: strings em Go sao imutaveis

	// Concatenacao nativa cria uma nova string
	mensagem := saudacao + alvo

	fmt.Println("Mensagem:", mensagem)
	fmt.Println("Tamanho em bytes:", len(mensagem))
	fmt.Println("Quantidade de caracteres (runes):", utf8.RuneCountInString(mensagem))
}
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Representação e Mutabilidade: `ARRAY OF CHAR` Mutável vs. `string` Imutável
* **Mecanismo:** Em Modula-2, uma string é apenas um vetor comum de caracteres (`ARRAY [0..n] OF CHAR`), alocada estaticamente e livremente mutável. Se o texto for menor que a capacidade do vetor, o fim é marcado por `0C` (semelhante ao `\0` de C). Em Go, `string` é um tipo de primeira classe **imutável**, representado por um cabeçalho leve (ponteiro + comprimento) que aponta para um buffer de bytes gerenciado pelo *runtime*.
* **Decisão de projeto:** Wirth manteve a linguagem minimalista evitando criar um tipo especial de texto com alocação dinâmica; reutilizar `ARRAY OF CHAR` simplificava o compilador e evitava custos de *runtime*. Os criadores de Go tornaram strings imutáveis para permitir compartilhamento seguro de memória (inclusive em *slices* de strings e entre *goroutines* concorrentes) sem risco de condições de corrida (*data races*).
* **Vantagem / Desvantagem / Trade-off:** Modula-2 permite edição *in-place* com altíssima **eficiência de memória** e sem alocações extras, mas sofre com risco de truncamento (se a concatenação exceder o tamanho fixo do array) e menor **confiabilidade**. Go oferece altíssima **confiabilidade** e segurança em concorrência, mas concatenações repetidas em laços podem gerar muitas alocações temporárias (exigindo `strings.Builder` para manter a **eficiência**).

### 2. Codificação: ASCII Fixo vs. UTF-8 Nativo
* **Mecanismo:** Modula-2 assume 1 caractere = 1 byte (`CHAR`), refletindo o padrão ASCII de sua época. Go adota UTF-8 nativamente: `len(s)` retorna a quantidade de **bytes**, enquanto o número real de caracteres Unicode (*runes*) precisa ser obtido com `utf8.RuneCountInString` ou iterando com `for _, r := range s`.
* **Decisão de projeto:** No final dos anos 1970, sistemas operacionais e terminais operavam quase exclusivamente em ASCII. Em 2009, Ken Thompson e Rob Pike (os próprios criadores do UTF-8 nos anos 1990) embutiram UTF-8 no coração de Go para lidar com texto internacional na web moderna.
* **Vantagem / Desvantagem / Trade-off:** Em Modula-2, acessar o $i$-ésimo caractere é sempre $O(1)$ e trivial, mas não há suporte nativo a acentos ou emojis. Em Go, ganha-se suporte global e **portabilidade** de texto, mas perde-se a equivalência direta entre índice de byte e posição de caractere (o que exige atenção extra do programador).

### 3. Operações e Ergonomia
* **Mecanismo:** Modula-2 delega quase toda manipulação de texto a procedimentos de biblioteca (`Strings.Concat`, `Strings.Assign`, `Strings.Length`), sem operadores próprios para concatenação. Go oferece `+`, comparações lexicográficas (`==`, `<`), fatiamento (`s[0:3]`) e uma biblioteca padrão extensa (`strings`).
* **Decisão de projeto:** Modula-2 manteve o núcleo da linguagem enxuto; Go priorizou ergonomia para manipulação intensa de texto (HTTP, JSON, logs).
* **Vantagem / Desvantagem / Trade-off:** Go entrega **redigibilidade** e **legibilidade** muito superiores no processamento de texto, enquanto Modula-2 mantém a especificação da linguagem menor e mais simples de implementar.
