package main

import "fmt"

type Operacao func(int) int

func aplicar(op Operacao, x int) int {
	return op(x)
}

// Closure: a funcao anonima captura a variavel 'fator' do escopo envolvente
func criarMultiplicador(fator int) Operacao {
	return func(x int) int {
		return x * fator
	}
}

func main() {
	// Funcao anonima atribuida a uma variavel
	quadrado := func(x int) int {
		return x * x
	}
	fmt.Println("aplicar(quadrado, 5) =", aplicar(quadrado, 5))

	dobro := criarMultiplicador(2)
	triplo := criarMultiplicador(3)
	fmt.Println("aplicar(dobro, 5) =", aplicar(dobro, 5))
	fmt.Println("aplicar(triplo, 5) =", aplicar(triplo, 5))
}
