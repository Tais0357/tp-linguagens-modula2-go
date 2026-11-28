package main

import "fmt"

func main() {
	// 1. Comandos de selecao: if com init statement e switch sem fallthrough
	if media := (8 + 10) / 2; media >= 9 {
		fmt.Println("if: Excelente")
	} else if media >= 7 {
		fmt.Println("if: Aprovado")
	} else {
		fmt.Println("if: Reprovado")
	}

	nota := 8
	switch nota {
	case 9, 10:
		fmt.Println("switch: Conceito A")
	case 7, 8:
		fmt.Println("switch: Conceito B")
	default:
		fmt.Println("switch: Em recuperacao")
	}

	// 2. Repeticao unificada com for (classico, condicional e range)
	fmt.Print("for classico: ")
	for i := 1; i <= 5; i += 2 {
		fmt.Print(i, " ")
	}
	fmt.Println()

	k := 2
	fmt.Print("for condicional: ")
	for k > 0 {
		fmt.Print(k, " ")
		k--
	}
	fmt.Println()

	fmt.Print("for range: ")
	for _, v := range []int{1, 2} {
		fmt.Print(v, " ")
	}
	fmt.Println()

	// 3. Laco infinito com break e defer ao final da funcao
	defer fmt.Println("defer: executado ao sair de main")

	n := 1
	fmt.Print("for infinito: ")
	for {
		fmt.Print(n, " ")
		if n == 3 {
			break
		}
		n++
	}
	fmt.Println()
}
