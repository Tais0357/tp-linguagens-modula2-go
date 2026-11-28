package main

import "fmt"

const (
	Taxa = 2 // Constante sem tipo fixo (precisao arbitraria em compilacao)
	// Uso de iota para constantes sequenciais
	NivelBaixo = iota
	NivelMedio
	NivelAlto
)

var chamadas int // Tempo de vida estatico; inicializada automaticamente com 0 (zero value)

func contar() {
	var local int // Inicializada automaticamente com 0
	chamadas++
	local = chamadas * Taxa

	fmt.Printf("Chamada %d | Local = %d\n", chamadas, local)
}

func main() {
	contar()
	contar()
	fmt.Println("Niveis (iota):", NivelBaixo, NivelMedio, NivelAlto)
}
