# 11. Ponteiros e Referências

## Visão Geral Comparativa

| Aspecto | Modula-2 | Go |
| :--- | :--- | :--- |
| **Ponteiros tipados** | Sim (`POINTER TO Tipo`), desreferenciados com `^` | Sim (`*Tipo`), desreferenciados com `*` e obtidos com `&` |
| **Valor nulo** | `NIL` | `nil` |
| **Aritmética de ponteiros** | Proibida em ponteiros comuns (permitida apenas via tipo de baixo nível `SYSTEM.ADDRESS`) | Proibida na linguagem segura (permitida apenas via pacote `unsafe.Pointer` / `uintptr`) |
| **Ponteiros para variáveis locais** | Não é permitido obter endereço de variáveis comuns diretamente (exige `SYSTEM.ADR`, com risco de *dangling pointer*) | Permitido (`&x`); o compilador usa *escape analysis* para mover a variável para a *heap* com segurança |
| **Referências (como C++)** | Não possui tipo referência; simula passagem por referência com parâmetros `VAR` | Não possui tipo referência explícito; porém `slice`, `map` e `channel` funcionam internamente como descritores/referências |
| **Desalocação** | Manual (`DISPOSE` / `DEALLOCATE`), sujeita a *dangling pointers* e *double free* | Automática via *Garbage Collector* (elimina *use-after-free* e *double free*) |

---

## Exemplo Comparativo de Código

Os exemplos abaixo demonstram alocação e manipulação de ponteiros em ambas as linguagens, destacando o risco manual em Modula-2 versus a segurança automática em Go.

### Modula-2 (`modula2/memoria/ponteiros.mod`)
```modula2
MODULE Ponteiros;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;
FROM Storage IMPORT ALLOCATE, DEALLOCATE;

TYPE
  PtrInt = POINTER TO INTEGER;

VAR
  p: PtrInt;

BEGIN
  NEW(p); (* Aloca na heap usando ALLOCATE *)
  p^ := 42;

  WriteString("Valor apontado por p: ");
  WriteInt(p^, 0);
  WriteLn;

  DISPOSE(p); (* Libera manualmente; acessar p^ apos isso e erro grave *)
  p := NIL;   (* Boa pratica para evitar dangling pointer *)
END Ponteiros.
```

### Go (`go/memoria/ponteiros.go`)
```go
package main

import "fmt"

// Em Go, retornar o ponteiro de uma variavel local e totalmente seguro:
// o compilador move 'valor' para a heap via escape analysis.
func criarNumero() *int {
	valor := 42
	return &valor
}

func main() {
	p := criarNumero()
	fmt.Println("Valor apontado por p:", *p)

	*p = 100
	fmt.Println("Valor modificado via ponteiro:", *p)

	// Nao ha free/DISPOSE: o Garbage Collector libera a memoria quando nao houver mais referencias.
}
```

---

## Análise Comparativa e Decisões de Projeto

### 1. Restrição à Aritmética de Ponteiros (Segurança Compartilhada)
* **Mecanismo:** Tanto Modula-2 quanto Go oferecem ponteiros fortemente tipados, mas **proíbem aritmética de ponteiros** no código comum (não é possível fazer `p++` como em C). Quando o acesso bruto a endereços é indispensável, ambas exigem importação explícita de módulos de baixo nível (`SYSTEM` em Modula-2; `unsafe` em Go).
* **Decisão de projeto:** A aritmética de ponteiros livre é uma das maiores fontes de vulnerabilidades de memória (*buffer overflows* e corrupção de memória). Ambas escolheram isolar operações inseguras para facilitar auditorias e proteger o código cotidiano.
* **Vantagem / Desvantagem / Trade-off:** Aumenta significativamente a **confiabilidade** e a **segurança** em comparação com C, ao custo de menor flexibilidade em manipulação direta de buffers de baixo nível (que exige recorrer a `SYSTEM` ou `unsafe`).

### 2. Tempo de Vida e Segurança de Memória (*Dangling Pointers*)
* **Mecanismo:** Em Modula-2, ponteiros apontam normalmente para memória alocada na *heap* com `NEW` e liberada manualmente com `DISPOSE`. Se o programador liberar a memória e continuar usando o ponteiro (ou usar `SYSTEM.ADR` em uma variável local que sai de escopo), ocorre um *dangling pointer* (ponteiro pendente), gerando comportamento indefinido. Em Go, o operador `&` pode apontar para qualquer variável — inclusive locais — porque a *escape analysis* garante que o dado sobreviva na *heap* enquanto houver referências, e o *Garbage Collector* impede liberações prematuras.
* **Decisão de projeto:** Modula-2 priorizou controle total sobre a memória e ausência de *Garbage Collector* para sistemas embarcados e operacionais. Go priorizou segurança de memória em servidores concorrentes, eliminando falhas de *use-after-free* e *double free* por construção.
* **Vantagem / Desvantagem / Trade-off:** Modula-2 entrega **eficiência** previsível e baixo uso de RAM, mas transfere todo o risco de corrupção de memória para o programador. Go maximiza a **confiabilidade** e a **produtividade**, ao custo de manter um *Garbage Collector* em tempo de execução.

### 3. Desreferenciação de Ponteiros Nulos (`NIL` / `nil`)
* **Mecanismo:** Ambas possuem um valor nulo (`NIL` em Modula-2, `nil` em Go) para indicar que um ponteiro não aponta para nenhum endereço válido. Tentar desreferenciar um ponteiro nulo não é impedido pelo sistema de tipos em compilação e causa falha em tempo de execução (*runtime trap* / *segmentation fault* em Modula-2; `panic` em Go).
* **Decisão de projeto:** Manter ponteiros anuláveis simplifica estruturas recursivas (como o fim de uma lista encadeada ou árvore) e evita a complexidade de sistemas de tipos com *Option*/*Result* obrigatórios.
* **Vantagem / Desvantagem / Trade-off:** Ganha-se em **simplicidade** e **facilidade de aprendizado**, mas perde-se em **confiabilidade** estática, exigindo verificações manuais (`IF p # NIL` / `if p != nil`) antes do uso.
