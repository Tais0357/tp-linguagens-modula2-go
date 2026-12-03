package main

import "fmt"

// Os nomes sao diferentes: nao tem sobrecarga de funcoes do usuario
func somarInteiros(a, b int) int      { return a + b }
func somarReais(a, b float64) float64 { return a + b }

func main() {
	fmt.Println("soma inteira =", somarInteiros(2, 3))
	fmt.Printf("soma real = %.1f\n", somarReais(2.5, 3.5))
	fmt.Println("concatenacao =", "Modula-2 e "+"Go")
}
