MODULE Parametros;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

(* Open array parameter: aceita arrays de qualquer tamanho e faixa de indice *)
PROCEDURE Somar(a: ARRAY OF INTEGER): INTEGER;
VAR
  i: CARDINAL;
  soma: INTEGER;
BEGIN
  soma := 0;
  FOR i := 0 TO HIGH(a) DO
    soma := soma + a[i];
  END;
  RETURN soma;
END Somar;

VAR
  v1: ARRAY [0..2] OF INTEGER;
  v2: ARRAY [1..4] OF INTEGER;

BEGIN
  v1[0] := 10; v1[1] := 20; v1[2] := 30;
  v2[1] := 5;  v2[2] := 15; v2[3] := 25; v2[4] := 35;

  (* Correspondencia estritamente posicional (sem nomeados ou valores default) *)
  WriteString("Somar(v1) = "); WriteInt(Somar(v1), 0); WriteLn;
  WriteString("Somar(v2) = "); WriteInt(Somar(v2), 0); WriteLn;
END Parametros.
