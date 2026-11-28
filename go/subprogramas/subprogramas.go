package main

import "fmt"

type Retangulo struct {
	largura, altura int
}

// Metodo com receiver associado a struct
func (r Retangulo) Area() int {
	return r.largura * r.altura
}

// Funcao unificada com multiplos valores de retorno
func dividir(a, b int) (int, int) {
	return a / b, a % b
}

func main() {
	defer fmt.Println("Finalizando execucao (defer)")

	q, r := dividir(17, 5)
	fmt.Printf("17 / 5 = %d, resto = %d\n", q, r)

	ret := Retangulo{largura: 4, altura: 6}
	fmt.Println("Area do retangulo:", ret.Area())
}
