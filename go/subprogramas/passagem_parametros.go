package main

import "fmt"

// Tudo em Go e passado por valor (copia do argumento)
func incrementarValor(x int) {
	x += 10
}

// Passagem de ponteiro por valor: copia o endereco, permitindo alterar o alvo
func incrementarPonteiro(x *int) {
	*x += 10
}

// Copia do descritor do slice: mutacao de elementos reflete fora, mas append local nao
func alterarSlice(s []int) {
	s[0] = 99
	s = append(s, 100)
}

func main() {
	n := 5
	incrementarValor(n)
	fmt.Println("Apos incrementarValor:", n)

	incrementarPonteiro(&n)
	fmt.Println("Apos incrementarPonteiro:", n)

	lista := []int{1, 2, 3}
	alterarSlice(lista)
	fmt.Println("Apos alterarSlice:", lista)
}
