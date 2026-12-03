MODULE Sobrecarga;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

PROCEDURE SomarInteiros(a, b: INTEGER): INTEGER;
BEGIN
  RETURN a + b;
END SomarInteiros;

PROCEDURE SomarReais(a, b: REAL): REAL;
BEGIN
  RETURN a + b;
END SomarReais;

BEGIN
  WriteString("soma inteira = ");
  WriteInt(SomarInteiros(2, 3), 0); WriteLn;
  (* Comparamos com um resultado exatamente representavel em binario.
     Assim a demonstracao independe da formatacao de REAL da biblioteca. *)
  IF SomarReais(2.5, 3.5) = 6.0 THEN
    WriteString("soma real = 6.0");
  ELSE
    WriteString("FALHA na soma real");
  END;
  WriteLn;
END Sobrecarga.
