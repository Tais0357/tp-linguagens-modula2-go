MODULE StringsDemo;

FROM InOut IMPORT WriteString, WriteCard, WriteLn;
FROM Strings IMPORT Concat, Length;

VAR
  saudacao: ARRAY [0..15] OF CHAR;
  alvo: ARRAY [0..15] OF CHAR;
  mensagem: ARRAY [0..31] OF CHAR;

BEGIN
  saudacao := "Ola, ";
  alvo := "Modula-2";

  (* Mutabilidade direta: altera um caractere no array *)
  saudacao[0] := 'o';

  Concat(saudacao, alvo, mensagem);

  WriteString("Mensagem: "); WriteString(mensagem); WriteLn;
  WriteString("Tamanho: "); WriteCard(Length(mensagem), 0); WriteLn;
END StringsDemo.
