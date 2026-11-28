package main

import "fmt"

// Parametro variadico: recebe zero ou mais argumentos empacotados em um slice
func somar(valores ...int) int {
	total := 0
	for _, v := range valores {
		total += v
	}
	return total
}

func main() {
	// Correspondencia estritamente posicional (sem nomeados ou valores default)
	fmt.Println("somar(10, 20, 30) =", somar(10, 20, 30))

	nums := []int{5, 15, 25, 35}
	fmt.Println("somar(nums...) =", somar(nums...))
}
