package main

import (
	"errors"
	"fmt"
)

var errDivisaoPorZero = errors.New("divisao por zero")

func dividir(a, b int) (int, error) {
	if b == 0 {
		return 0, errDivisaoPorZero
	}
	return a / b, nil
}

func calcular(a, b int) (int, error) {
	resultado, err := dividir(a, b)
	if err != nil {
		return 0, fmt.Errorf("calcular: %w", err)
	}
	return resultado, nil
}

func demonstrarPanic() {
	defer func() {
		if falha := recover(); falha != nil {
			fmt.Println("recover =", falha)
		}
	}()
	// Registrado depois, executa antes do recover: ordem LIFO
	defer fmt.Println("defer = limpeza")
	panic("falha demonstrativa")
}

func main() {
	for _, divisor := range []int{3, 0} {
		resultado, err := calcular(12, divisor)
		if err != nil {
			fmt.Println("erro =", err)
			fmt.Println("errors.Is =", errors.Is(err, errDivisaoPorZero))
			continue
		}
		fmt.Println("resultado =", resultado)
	}
	fmt.Println("programa continua")
	demonstrarPanic()
	fmt.Println("chamador continua apos recover")
}
