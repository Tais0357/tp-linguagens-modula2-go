MODULE Compostos;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

TYPE
  Ponto = RECORD
    x, y: INTEGER;
  END;
  Vetor = ARRAY [1..3] OF INTEGER; (* Indice comeca em 1 *)

VAR
  p: Ponto;
  v: Vetor;
  i, soma: INTEGER;

BEGIN
  p.x := 10;
  p.y := 20;

  v[1] := 5;
  v[2] := 15;
  v[3] := 25;

  soma := 0;
  FOR i := 1 TO 3 DO
    soma := soma + v[i];
  END;

  WriteString("Ponto: (");
  WriteInt(p.x, 0);
  WriteString(", ");
  WriteInt(p.y, 0);
  WriteString(")");
  WriteLn;

  WriteString("Soma do array: ");
  WriteInt(soma, 0);
  WriteLn;
END Compostos.
