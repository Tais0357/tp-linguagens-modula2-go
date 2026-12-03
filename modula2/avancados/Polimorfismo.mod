MODULE Polimorfismo;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

TYPE
  CalculoArea = PROCEDURE(INTEGER, INTEGER): INTEGER;

PROCEDURE AreaQuadrado(lado, ignorado: INTEGER): INTEGER;
BEGIN
  RETURN lado * lado;
END AreaQuadrado;

PROCEDURE AreaRetangulo(largura, altura: INTEGER): INTEGER;
BEGIN
  RETURN largura * altura;
END AreaRetangulo;

(* A assinatura e fixa. O chamador escolhe o comportamento e os dados.
   Isto e despacho manual por procedimento, nao generics nem heranca. *)
PROCEDURE MostrarArea(calcular: CalculoArea; a, b: INTEGER);
BEGIN
  WriteString("area = ");
  WriteInt(calcular(a, b), 0);
  WriteLn;
END MostrarArea;

BEGIN
  MostrarArea(AreaQuadrado, 3, 0);
  MostrarArea(AreaRetangulo, 3, 4);
END Polimorfismo.
