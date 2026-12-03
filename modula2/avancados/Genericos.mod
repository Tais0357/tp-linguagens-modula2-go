MODULE Genericos;

FROM InOut IMPORT WriteInt, Write, WriteString, WriteLn;

(* PIM nao tem parametros de tipo. As duas operacoes repetem o algoritmo,
   preservando a checagem estatica para cada tipo de elemento. *)
PROCEDURE TrocarInteiros(VAR a, b: INTEGER);
VAR temporario: INTEGER;
BEGIN
  temporario := a; a := b; b := temporario;
END TrocarInteiros;

PROCEDURE TrocarCaracteres(VAR a, b: CHAR);
VAR temporario: CHAR;
BEGIN
  temporario := a; a := b; b := temporario;
END TrocarCaracteres;

VAR
  x, y: INTEGER;
  a, b: CHAR;

BEGIN
  x := 10; y := 20;
  TrocarInteiros(x, y);
  WriteString("inteiros = "); WriteInt(x, 0);
  Write(' '); WriteInt(y, 0); WriteLn;

  a := 'A'; b := 'B';
  TrocarCaracteres(a, b);
  WriteString("caracteres = "); Write(a);
  Write(' '); Write(b); WriteLn;
END Genericos.
