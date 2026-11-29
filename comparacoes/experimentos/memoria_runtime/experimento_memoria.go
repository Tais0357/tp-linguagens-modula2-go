package main

import (
	"fmt"
	"runtime"
	"unsafe"
)

const (
	ciclos  = 200
	tamLote = 1000
)

type No struct {
	valor int
	prox  *No
}

type ResumoRodada struct {
	itens       int
	somaParcial int
}

// Recebe ponteiro local: a escape analysis prova que ResumoRodada nao escapa da pilha
func acumular(res *ResumoRodada, v int) {
	res.itens++
	res.somaParcial += v
}

//go:noinline
func criarLote(rodada int) *No {
	var cabeca *No
	for i := 1; i <= tamLote; i++ {
		// Escapa para a heap porque a referencia e retornada ao chamador
		cabeca = &No{
			valor: (rodada + i) % 100,
			prox:  cabeca,
		}
	}
	return cabeca
}

//go:noinline
func processarRodada(rodada int) int {
	var resumo ResumoRodada // Fica na pilha mesmo passando &resumo para acumular()
	cabeca := criarLote(rodada)
	for atual := cabeca; atual != nil; atual = atual.prox {
		acumular(&resumo, atual.valor)
	}
	return resumo.somaParcial
}

func main() {
	runtime.GC()
	var mAntes, mDepois, mPosGC runtime.MemStats
	runtime.ReadMemStats(&mAntes)

	checksum := 0
	for r := 1; r <= ciclos; r++ {
		checksum += processarRodada(r)
	}

	runtime.ReadMemStats(&mDepois)
	runtime.GC()
	runtime.ReadMemStats(&mPosGC)

	mallocsDelta := mDepois.Mallocs - mAntes.Mallocs
	totalAllocDelta := mDepois.TotalAlloc - mAntes.TotalAlloc
	numGCDelta := mDepois.NumGC - mAntes.NumGC

	fmt.Println("=== Experimento 1: Go (Escape Analysis + GC) ===")
	fmt.Println("unsafe.Sizeof(No) em bytes:", unsafe.Sizeof(No{}))
	fmt.Println("unsafe.Sizeof(ResumoRodada) em bytes:", unsafe.Sizeof(ResumoRodada{}))
	fmt.Println("Alocacoes na heap (Mallocs delta):", mallocsDelta)
	fmt.Printf("Total alocado acumulado: %d bytes (%.2f KB)\n", totalAllocDelta, float64(totalAllocDelta)/1024.0)
	fmt.Println("Ciclos automaticos de GC durante a carga (NumGC):", numGCDelta)
	fmt.Printf("HeapAlloc logo apos a carga: %d bytes\n", mDepois.HeapAlloc)
	fmt.Printf("HeapAlloc apos runtime.GC(): %d bytes\n", mPosGC.HeapAlloc)
	fmt.Println("Checksum final:", checksum)
}
