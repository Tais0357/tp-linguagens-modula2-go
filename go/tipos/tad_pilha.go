package main

import "fmt"

type pilha struct {
	empilhar    func(int) bool
	desempilhar func() (int, bool)
}

func novaPilha() pilha {
	var dados [2]int
	tamanho := 0

	return pilha{
		empilhar: func(valor int) bool {
			if tamanho == len(dados) {
				return false
			}
			dados[tamanho] = valor
			tamanho++
			return true
		},
		desempilhar: func() (int, bool) {
			if tamanho == 0 {
				return 0, false
			}
			tamanho--
			return dados[tamanho], true
		},
	}
}

func main() {
	p := novaPilha()
	if p.empilhar(10) && p.empilhar(20) {
		if !p.empilhar(30) {
			fmt.Println("Pilha cheia")
		}
		for valor, ok := p.desempilhar(); ok; valor, ok = p.desempilhar() {
			fmt.Println("Removido:", valor)
		}
		fmt.Println("Pilha vazia")
	}
}
