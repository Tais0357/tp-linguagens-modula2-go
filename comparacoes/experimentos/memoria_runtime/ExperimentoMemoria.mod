MODULE ExperimentoMemoria;

FROM InOut IMPORT WriteInt, WriteCard, WriteString, WriteLn;
FROM Storage IMPORT ALLOCATE, DEALLOCATE;
FROM SYSTEM IMPORT TSIZE;

CONST
  Ciclos = 200;
  TamLote = 1000;

TYPE
  PtrNo = POINTER TO No;
  No = RECORD
    valor: INTEGER;
    prox: PtrNo;
  END;

  ResumoRodada = RECORD
    itens: CARDINAL;
    somaParcial: INTEGER;
  END;

VAR
  alocacoes, desalocacoes: CARDINAL;
  r, checksum: INTEGER;

PROCEDURE CriarLote(rodada: INTEGER): PtrNo;
VAR
  i: INTEGER;
  cabeca, novo: PtrNo;
BEGIN
  cabeca := NIL;
  FOR i := 1 TO TamLote DO
    NEW(novo);
    novo^.valor := (rodada + i) MOD 100;
    novo^.prox := cabeca;
    cabeca := novo;
    INC(alocacoes);
  END;
  RETURN cabeca;
END CriarLote;

PROCEDURE Acumular(VAR res: ResumoRodada; v: INTEGER);
BEGIN
  INC(res.itens);
  res.somaParcial := res.somaParcial + v;
END Acumular;

PROCEDURE ProcessarRodada(rodada: INTEGER): INTEGER;
VAR
  cabeca, atual, tmp: PtrNo;
  resumo: ResumoRodada; (* Alocado deterministicamente na pilha *)
BEGIN
  resumo.itens := 0;
  resumo.somaParcial := 0;

  cabeca := CriarLote(rodada);
  atual := cabeca;
  WHILE atual # NIL DO
    Acumular(resumo, atual^.valor);
    atual := atual^.prox;
  END;

  (* Desalocacao manual obrigatoria na heap *)
  atual := cabeca;
  WHILE atual # NIL DO
    tmp := atual;
    atual := atual^.prox;
    DISPOSE(tmp);
    INC(desalocacoes);
  END;

  RETURN resumo.somaParcial;
END ProcessarRodada;

BEGIN
  alocacoes := 0;
  desalocacoes := 0;
  checksum := 0;

  FOR r := 1 TO Ciclos DO
    checksum := checksum + ProcessarRodada(r);
  END;

  WriteString("=== Experimento 1: Modula-2 (Storage Manual) ==="); WriteLn;
  WriteString("TSIZE(No) em bytes: "); WriteCard(TSIZE(No), 0); WriteLn;
  WriteString("TSIZE(ResumoRodada) em bytes: "); WriteCard(TSIZE(ResumoRodada), 0); WriteLn;
  WriteString("Total de alocacoes (NEW): "); WriteCard(alocacoes, 0); WriteLn;
  WriteString("Total de desalocacoes (DISPOSE): "); WriteCard(desalocacoes, 0); WriteLn;
  WriteString("Nos pendentes na heap: "); WriteCard(alocacoes - desalocacoes, 0); WriteLn;
  WriteString("Checksum final: "); WriteInt(checksum, 0); WriteLn;
END ExperimentoMemoria.
