MODULE Modularizacao;

IMPORT MathLib0;
FROM InOut IMPORT WriteString, WriteInt, WriteLn;

PROCEDURE MostrarRaiz(numero: REAL);
BEGIN
  WriteString("Raiz de ");
  WriteInt(TRUNC(numero), 0);
  WriteString(": ");
  WriteInt(TRUNC(MathLib0.sqrt(numero)), 0);
  WriteLn;
END MostrarRaiz;

BEGIN
  MostrarRaiz(25.0);
  MostrarRaiz(81.0);
END Modularizacao.
