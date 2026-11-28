MODULE Comandos;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

VAR
  nota, i, k, n: INTEGER;

BEGIN
  (* 1. Comandos de selecao: IF/ELSIF e CASE com subfaixas (sem fallthrough) *)
  nota := 8;
  IF nota >= 9 THEN
    WriteString("IF: Excelente");
  ELSIF nota >= 7 THEN
    WriteString("IF: Aprovado");
  ELSE
    WriteString("IF: Reprovado");
  END;
  WriteLn;

  CASE nota OF
    9..10: WriteString("CASE: Conceito A");
  | 7..8:  WriteString("CASE: Conceito B");
  ELSE
    WriteString("CASE: Em recuperacao");
  END;
  WriteLn;

  (* 2. Comandos de repeticao: FOR, WHILE e REPEAT *)
  WriteString("FOR: ");
  FOR i := 1 TO 5 BY 2 DO
    WriteInt(i, 0); WriteString(" ");
  END;
  WriteLn;

  k := 2;
  WriteString("WHILE: ");
  WHILE k > 0 DO
    WriteInt(k, 0); WriteString(" ");
    DEC(k);
  END;
  WriteLn;

  n := 1;
  WriteString("REPEAT: ");
  REPEAT
    WriteInt(n, 0); WriteString(" ");
    INC(n);
  UNTIL n > 2;
  WriteLn;

  (* 3. Laco infinito controlado por EXIT *)
  n := 1;
  WriteString("LOOP: ");
  LOOP
    WriteInt(n, 0); WriteString(" ");
    IF n = 3 THEN EXIT END;
    INC(n);
  END;
  WriteLn;
END Comandos.
