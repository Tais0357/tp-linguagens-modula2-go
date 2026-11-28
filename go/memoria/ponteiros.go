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
