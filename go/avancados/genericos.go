package main

import "fmt"

// Uma implementacao atende tipos diferentes sem perder sua identidade
func trocar[T any](a, b *T) {
	*a, *b = *b, *a
}

// Parametros de tipo tambem podem aparecer em tipos compostos
type Par[T any] struct {
	Primeiro, Segundo T
}


type Ordenavel interface {
	~int | ~float64 | ~string
}

func maior[T Ordenavel](a, b T) T {
	if a > b {
		return a
	}
	return b
}

type Nota int

func main() {
	numeros := Par[int]{10, 20}
	trocar(&numeros.Primeiro, &numeros.Segundo)
	fmt.Println("inteiros =", numeros.Primeiro, numeros.Segundo)

	letras := Par[rune]{'A', 'B'}
	trocar[rune](&letras.Primeiro, &letras.Segundo)
	fmt.Printf("caracteres = %c %c\n", letras.Primeiro, letras.Segundo)
	fmt.Println("maior Nota =", maior(Nota(7), Nota(9)))
	fmt.Println("maior real =", maior(2.5, 3.5))
	fmt.Println("maior string =", maior("ana", "bia"))
}
