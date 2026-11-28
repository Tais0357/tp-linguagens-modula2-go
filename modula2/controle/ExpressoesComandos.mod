MODULE ExpressoesComandos;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

VAR
  x, a, b, maior: INTEGER;

PROCEDURE Max(p, q: INTEGER): INTEGER;
BEGIN
  IF p > q THEN
    RETURN p;
  ELSE
    RETURN q;
  END;
END Max;

BEGIN
  x := 10;
  INC(x);

  (* Construcoes invalidas em Modula-2 (comandos nao produzem valores):
     y := (x := 10);
     y := INC(x);
     maior := IF a > b THEN a ELSE b END;
  *)

  a := 15;
  b := 22;
  IF a > b THEN
    maior := a;
  ELSE
    maior := b;
  END;

  WriteString("x apos INC(x): "); WriteInt(x, 0); WriteLn;
  WriteString("maior via IF: "); WriteInt(maior, 0); WriteLn;
  WriteString("maior via Max(): "); WriteInt(Max(a, b), 0); WriteLn;
END ExpressoesComandos.
