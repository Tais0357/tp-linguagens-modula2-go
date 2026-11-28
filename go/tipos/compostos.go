package main

import "fmt"

type Ponto struct {
	x, y int
}

func main() {
	// Produto cartesiano (struct)
	p := Ponto{x: 10, y: 20}

	// Mapeamento: slice (dinamico) e map (chave-valor)
	v := []int{5, 15, 25}
	notas := map[string]int{"Modula-2": 10, "Go": 10}

	soma := 0
	for _, val := range v {
		soma += val
	}

	fmt.Printf("Ponto: (%d, %d)\n", p.x, p.y)
	fmt.Println("Soma do slice:", soma)
	fmt.Println("Mapa de notas:", notas)
}
