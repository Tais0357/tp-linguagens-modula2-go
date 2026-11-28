MODULE Subprogramas;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

(* Procedimento proprio: chamado como comando *)
PROCEDURE Exibir(rotulo: ARRAY OF CHAR; v: INTEGER);
BEGIN
  WriteString(rotulo);
  WriteInt(v, 0);
  WriteLn;
END Exibir;

(* Procedimento-funcao: chamado dentro de expressoes *)
PROCEDURE Dobrar(n: INTEGER): INTEGER;
BEGIN
  RETURN n * 2;
END Dobrar;

(* Procedimento aninhado com acesso lexico ao escopo envolvente *)
PROCEDURE Calcular(base: INTEGER): INTEGER;
  PROCEDURE SomarAjuste(x: INTEGER): INTEGER;
  BEGIN
    RETURN base + x;
  END SomarAjuste;
BEGIN
  RETURN SomarAjuste(5);
END Calcular;

VAR
  resultado: INTEGER;

BEGIN
  resultado := Dobrar(7);
  Exibir("Dobrar(7) = ", resultado);
  Exibir("Calcular(10) = ", Calcular(10));
END Subprogramas.
