package main

import "fmt"

func maxVal(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func main() {
	x := 10
	x++ // IncDecStmt: comando, nao expressao

	// Construcoes invalidas em Go (comandos nao produzem valores):
	// y := (x = 10)
	// y := x++
	// maior := a > b ? a : b
	// maior := if a > b { a } else { b }

	a, b := 15, 22
	var maior int
	if a > b {
		maior = a
	} else {
		maior = b
	}

	fmt.Println("x apos x++:", x)
	fmt.Println("maior via if:", maior)
	fmt.Println("maior via maxVal():", maxVal(a, b))
}
