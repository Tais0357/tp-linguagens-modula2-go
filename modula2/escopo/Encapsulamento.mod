MODULE Encapsulamento;

FROM InOut IMPORT WriteString, WriteInt, WriteLn;

MODULE Conta;
EXPORT Sacar, ConsultarSaldo;

VAR saldo: INTEGER;

PROCEDURE Sacar(valor: INTEGER): BOOLEAN;
BEGIN
  IF (valor <= 0) OR (valor > saldo) THEN
    RETURN FALSE;
  END;
  saldo := saldo - valor;
  RETURN TRUE;
END Sacar;

PROCEDURE ConsultarSaldo(): INTEGER;
BEGIN
  RETURN saldo;
END ConsultarSaldo;

BEGIN
  saldo := 100;
END Conta;

BEGIN
  WriteString("Saldo inicial: "); WriteInt(ConsultarSaldo(), 0); WriteLn;
  IF Sacar(30) THEN
    WriteString("Saque de 30 aceito"); WriteLn;
  END;
  IF NOT Sacar(80) THEN
    WriteString("Saque de 80 recusado"); WriteLn;
  END;
  IF NOT Sacar(-10) THEN
    WriteString("Saque de -10 recusado"); WriteLn;
  END;
  WriteString("Saldo final: "); WriteInt(ConsultarSaldo(), 0); WriteLn;
END Encapsulamento.
