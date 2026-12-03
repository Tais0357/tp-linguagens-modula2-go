MODULE Erros;

FROM InOut IMPORT WriteInt, WriteString, WriteLn;

TYPE Estado = (sucesso, divisaoPorZero);

PROCEDURE Dividir(a, b: INTEGER; VAR resultado: INTEGER): Estado;
BEGIN
  IF b = 0 THEN
    RETURN divisaoPorZero;
  END;
  resultado := a DIV b;
  RETURN sucesso;
END Dividir;

(* O estado tambem precisa ser propagado por cada camada intermediaria. *)
PROCEDURE Calcular(a, b: INTEGER; VAR resultado: INTEGER): Estado;
BEGIN
  RETURN Dividir(a, b, resultado);
END Calcular;

PROCEDURE Demonstrar(divisor: INTEGER);
VAR
  resultado: INTEGER;
  estado: Estado;
BEGIN
  estado := Calcular(12, divisor, resultado);
  IF estado = sucesso THEN
    WriteString("resultado = "); WriteInt(resultado, 0); WriteLn;
  ELSE
    (* Nao le resultado: ele so e valido quando o estado e sucesso. *)
    WriteString("erro = divisao por zero"); WriteLn;
  END;
END Demonstrar;

BEGIN
  Demonstrar(3);
  Demonstrar(0);
  WriteString("programa continua"); WriteLn;
END Erros.
