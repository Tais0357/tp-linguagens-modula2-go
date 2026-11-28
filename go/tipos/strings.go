package main

import (
	"fmt"
	"unicode/utf8"
)

func main() {
	saudacao := "Olá, "
	alvo := "Go"

	// saudacao[0] = 'o' // ERRO DE COMPILACAO: strings em Go sao imutaveis

	// Concatenacao nativa cria uma nova string
	mensagem := saudacao + alvo

	fmt.Println("Mensagem:", mensagem)
	fmt.Println("Tamanho em bytes:", len(mensagem))
	fmt.Println("Quantidade de caracteres (runes):", utf8.RuneCountInString(mensagem))
}
