package main

import (
	"fmt"
	"runtime"
)

type No struct {
	valor int
	prox  *No
}

func criarLista() *No {
	// Alocacao transparente: escape analysis move os nos para a heap
	segundo := &No{valor: 20, prox: nil}
	primeiro := &No{valor: 10, prox: segundo}
	return primeiro
}

func main() {
	lista := criarLista()
	fmt.Printf("Lista: %d -> %d\n", lista.valor, lista.prox.valor)

	// Ao remover a referencia, a memoria fica elegivel para o Garbage Collector
	lista = nil
	runtime.GC() // Apenas para demonstracao; normalmente o runtime decide quando coletar
	fmt.Println("Memoria liberada automaticamente pelo GC.")
}
