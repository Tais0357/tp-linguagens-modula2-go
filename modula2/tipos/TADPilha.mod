MODULE TADPilha;

FROM InOut IMPORT WriteString, WriteInt, WriteLn;

MODULE Pilha;
EXPORT Empilhar, Desempilhar;

CONST Capacidade = 2;
VAR
  dados: ARRAY [0..Capacidade-1] OF INTEGER;
  tamanho: INTEGER;

PROCEDURE Empilhar(valor: INTEGER): BOOLEAN;
BEGIN
  IF tamanho = Capacidade THEN
    RETURN FALSE;
  END;
  dados[tamanho] := valor;
  INC(tamanho);
  RETURN TRUE;
END Empilhar;

PROCEDURE Desempilhar(VAR valor: INTEGER): BOOLEAN;
BEGIN
  IF tamanho = 0 THEN
    RETURN FALSE;
  END;
  DEC(tamanho);
  valor := dados[tamanho];
  RETURN TRUE;
END Desempilhar;

BEGIN
  tamanho := 0;
END Pilha;

VAR valor: INTEGER;

BEGIN
  IF Empilhar(10) AND Empilhar(20) THEN
    IF NOT Empilhar(30) THEN
      WriteString("Pilha cheia"); WriteLn;
    END;
    WHILE Desempilhar(valor) DO
      WriteString("Removido: "); WriteInt(valor, 0); WriteLn;
    END;
    WriteString("Pilha vazia"); WriteLn;
  END;
END TADPilha.
