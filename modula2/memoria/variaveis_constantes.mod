MODULE VariaveisConstantes;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

CONST
  Taxa = 2; (* Constante avaliada em tempo de compilacao *)

VAR
  chamadas: INTEGER; (* Tempo de vida estatico: existe durante toda a execucao *)

PROCEDURE Contar;
VAR
  local: INTEGER; (* Tempo de vida na pilha: criada e destruida a cada chamada *)
BEGIN
  chamadas := chamadas + 1;
  local := chamadas * Taxa; (* Precisa ser inicializada explicitamente *)

  WriteString("Chamada "); WriteInt(chamadas, 0);
  WriteString(" | Local = "); WriteInt(local, 0);
  WriteLn;
END Contar;

BEGIN
  chamadas := 0; (* Inicializacao explicita recomendada *)
  Contar;
  Contar;
END VariaveisConstantes.
