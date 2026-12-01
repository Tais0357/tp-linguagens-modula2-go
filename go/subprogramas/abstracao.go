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
