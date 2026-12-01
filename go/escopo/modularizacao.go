package main

import (
	"fmt"
	"math"
)

func mostrarRaiz(numero float64) {
	fmt.Printf("Raiz de %d: %d\n", int(numero), int(math.Sqrt(numero)))
}

func main() {
	mostrarRaiz(25)
	mostrarRaiz(81)
}
