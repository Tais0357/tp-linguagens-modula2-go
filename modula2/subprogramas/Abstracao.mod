MODULE Abstracao;

FROM InOut IMPORT WriteString, WriteInt, WriteLn;

TYPE
  Retangulo = RECORD
    largura, altura: INTEGER;
  END;

PROCEDURE NovoRetangulo(largura, altura: INTEGER): Retangulo;
VAR
  r: Retangulo;
BEGIN
  r.largura := largura;
  r.altura := altura;
  RETURN r;
END NovoRetangulo;

PROCEDURE Area(r: Retangulo): INTEGER;
BEGIN
  RETURN r.largura * r.altura;
END Area;

PROCEDURE Perimetro(r: Retangulo): INTEGER;
BEGIN
  RETURN 2 * (r.largura + r.altura);
END Perimetro;

PROCEDURE MostrarMedidas(r: Retangulo);
BEGIN
  WriteString("Area: "); WriteInt(Area(r), 0); WriteLn;
  WriteString("Perimetro: "); WriteInt(Perimetro(r), 0); WriteLn;
END MostrarMedidas;

BEGIN
  MostrarMedidas(NovoRetangulo(5, 3));
END Abstracao.
