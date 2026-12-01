package main

import "fmt"

func novaConta() (sacar func(int) bool, consultarSaldo func() int) {
	saldo := 100

	sacar = func(valor int) bool {
		if valor <= 0 || valor > saldo {
			return false
		}
		saldo -= valor
		return true
	}

	consultarSaldo = func() int {
		return saldo
	}

	return sacar, consultarSaldo
}

func main() {
	sacar, consultarSaldo := novaConta()

	fmt.Println("Saldo inicial:", consultarSaldo())
	if sacar(30) {
		fmt.Println("Saque de 30 aceito")
	}
	if !sacar(80) {
		fmt.Println("Saque de 80 recusado")
	}
	if !sacar(-10) {
		fmt.Println("Saque de -10 recusado")
	}
	fmt.Println("Saldo final:", consultarSaldo())
}
