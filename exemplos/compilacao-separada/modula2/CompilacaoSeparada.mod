MODULE CompilacaoSeparada;

FROM Aritmetica IMPORT Dobro;
FROM InOut IMPORT WriteString, WriteInt, WriteLn;

BEGIN
  WriteString("Dobro de 21: "); WriteInt(Dobro(21), 0); WriteLn;
END CompilacaoSeparada.
