package main

import "fmt"

func main() {
	// 1. Expressoes aritmeticas: / (inteiros), % (resto) e / (ponto flutuante)
	a, b := 17, 5
	quoc := a / b
	resto := a % b
	divReal := 17.0 / 5.0

	fmt.Println("17 / 5 =", quoc)
	fmt.Println("17 % 5 =", resto)
	fmt.Printf("17.0 / 5.0 = %.2f\n", divReal)

	// 2. Relacionais e booleanas: 5 niveis de precedencia dispensam parenteses extras
	if a < 20 && b != 0 && a/b >= 3 {
		fmt.Println("Curto-circuito e precedencia validos")
	}

	// 3. Expressoes bitwise equivalentes a mascaras de bits
	s1 := 0b0110 // bits 1 e 2
	s2 := 0b1100 // bits 2 e 3
	uniao := s1 | s2
	inter := s1 & s2
	clear := s1 &^ s2 // bit clear: remove de s1 os bits presentes em s2

	if (inter&(1<<2)) != 0 && (uniao&(1<<1)) != 0 && (clear&(1<<2)) == 0 {
		fmt.Printf("Bitwise: uniao=%04b inter=%04b clear=%04b\n", uniao, inter, clear)
	}
}
