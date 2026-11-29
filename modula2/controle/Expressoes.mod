MODULE Expressoes;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;
FROM RealInOut IMPORT WriteReal;

VAR
  a, b, quoc, resto: INTEGER;
  divReal: REAL;
  s1, s2, uniao, inter: BITSET;

BEGIN
  (* 1. Expressoes aritmeticas: DIV/MOD (inteiros) vs / (reais) *)
  a := 17;
  b := 5;
  quoc := a DIV b;
  resto := a MOD b;
  divReal := 17.0 / 5.0;

  WriteString("17 DIV 5 = "); WriteInt(quoc, 0); WriteLn;
  WriteString("17 MOD 5 = "); WriteInt(resto, 0); WriteLn;
  WriteString("17.0 / 5.0 = "); WriteReal(divReal, 8); WriteLn;

  (* 2. Relacionais e booleanas: 4 niveis de precedencia exigem parenteses *)
  (* Sem parenteses, a < b AND b < 20 falha pois AND tem precedencia maior que < *)
  IF (a < 20) AND (b # 0) AND (a DIV b >= 3) THEN
    WriteString("Curto-circuito e precedencia validos"); WriteLn;
  END;

  (* 3. Expressoes de conjunto (BITSET): uniao '+' e intersecao '*' *)
  s1 := {1, 2};
  s2 := {2, 3};
  uniao := s1 + s2;
  inter := s1 * s2;

  IF (2 IN inter) AND (1 IN uniao) AND (NOT (4 IN uniao)) THEN
    WriteString("Pertinencia em BITSET: 2 esta na intersecao"); WriteLn;
  END;
END Expressoes.
