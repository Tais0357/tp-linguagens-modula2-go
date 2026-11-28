MODULE FuncoesComoValores;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

TYPE
  Operacao = PROCEDURE(INTEGER): INTEGER;

(* Apenas procedimentos de nivel de modulo podem ser atribuidos a Operacao *)
PROCEDURE Dobro(x: INTEGER): INTEGER;
BEGIN
  RETURN x * 2;
END Dobro;

PROCEDURE Triplo(x: INTEGER): INTEGER;
BEGIN
  RETURN x * 3;
END Triplo;

PROCEDURE Aplicar(op: Operacao; x: INTEGER): INTEGER;
BEGIN
  RETURN op(x);
END Aplicar;

VAR
  fn: Operacao;

BEGIN
  (* Modula-2 nao possui funcoes anonimas nem closures *)
  fn := Dobro;
  WriteString("Aplicar(Dobro, 5) = "); WriteInt(Aplicar(fn, 5), 0); WriteLn;

  fn := Triplo;
  WriteString("Aplicar(Triplo, 5) = "); WriteInt(Aplicar(fn, 5), 0); WriteLn;
END FuncoesComoValores.
