MODULE Ponteiros;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;
FROM Storage IMPORT ALLOCATE, DEALLOCATE;

TYPE
  PtrInt = POINTER TO INTEGER;

VAR
  p: PtrInt;

BEGIN
  NEW(p); (* Aloca na heap usando ALLOCATE *)
  p^ := 42;

  WriteString("Valor apontado por p: ");
  WriteInt(p^, 0);
  WriteLn;

  DISPOSE(p); (* Libera manualmente; acessar p^ apos isso e erro grave *)
  p := NIL;   (* Boa pratica para evitar dangling pointer *)
END Ponteiros.
