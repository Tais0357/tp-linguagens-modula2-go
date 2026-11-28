MODULE Gerenciamento;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;
FROM Storage IMPORT ALLOCATE, DEALLOCATE;

TYPE
  PtrNo = POINTER TO No;
  No = RECORD
    valor: INTEGER;
    prox: PtrNo;
  END;

VAR
  primeiro, segundo: PtrNo;

BEGIN
  (* Alocacao manual na heap *)
  NEW(primeiro);
  NEW(segundo);

  primeiro^.valor := 10;
  primeiro^.prox := segundo;
  segundo^.valor := 20;
  segundo^.prox := NIL;

  WriteString("Lista: ");
  WriteInt(primeiro^.valor, 0);
  WriteString(" -> ");
  WriteInt(primeiro^.prox^.valor, 0);
  WriteLn;

  (* Desalocacao manual obrigatoria para evitar memory leak *)
  DISPOSE(segundo);
  DISPOSE(primeiro);
END Gerenciamento.
