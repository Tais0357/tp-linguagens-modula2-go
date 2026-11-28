MODULE PassagemParametros;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

(* Passagem por valor: recebe uma copia local *)
PROCEDURE IncrementarValor(x: INTEGER);
BEGIN
  x := x + 10;
END IncrementarValor;

(* Passagem por referencia (VAR): altera a variavel do chamador *)
PROCEDURE IncrementarRef(VAR x: INTEGER);
BEGIN
  x := x + 10;
END IncrementarRef;

VAR
  n: INTEGER;

BEGIN
  n := 5;
  IncrementarValor(n);
  WriteString("Apos IncrementarValor: "); WriteInt(n, 0); WriteLn;

  IncrementarRef(n);
  WriteString("Apos IncrementarRef: "); WriteInt(n, 0); WriteLn;
END PassagemParametros.
