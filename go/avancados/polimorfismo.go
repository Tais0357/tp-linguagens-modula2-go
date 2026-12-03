package main

import "fmt"

type Figura interface {
	Area() int
}

type Quadrado struct{ Lado int }

func (q Quadrado) Area() int { return q.Lado * q.Lado }

type Retangulo struct{ Largura, Altura int }

func (r Retangulo) Area() int { return r.Largura * r.Altura }

// O compilador verifica a satisfacao implicita da interface
var _ Figura = Quadrado{}
var _ Figura = Retangulo{}

func mostrarArea(f Figura) {
	fmt.Println("area =", f.Area())
}

func main() {
	mostrarArea(Quadrado{Lado: 3})
	mostrarArea(Retangulo{Largura: 3, Altura: 4})
}
