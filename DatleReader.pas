
unit DatleReader;

{
DatleReader enthält den dateibezogenen Teil von datle.
Die Funktion war in Unit1 und verwendete dort globale Daten aus dem Client, dadurch konnte der FPCUnit-Test-Runner sie nicht direkt aufrufen. DatleAusDatei bekommt Dateiname und SChiffsdaten jetzt als Parameter, so können die tests das Dateiformat prüfen ohne das Lazarus-Form zu starten. Verhaöten ist demnach gleich wie vorheriger Code, inkl. ungewöhnliche ereignisse die in testDatle als Charakterisierung festgehalten werden.
}

{$mode objfpc}{$H+}

interface

type
  TSchiffDaten = record
    Nr: LongInt;
    Captain: string[40];
    Typ: string[10];
    Guthaben: LongInt;
    Legal: Integer;
    LadLegal: string[10];
    Illegal: Integer;
    LadIlleg: string[10];
  end;

function DatleAusDatei(const Dateiname: string;
  var Schiff: TSchiffDaten): Byte;

implementation

function DatleAusDatei(const Dateiname: string;
  var Schiff: TSchiffDaten): Byte;
var
  Datei: Text;
  Ueberschrift: string;
  Ergebnis: Byte;
begin
  Ergebnis := 1;
  Assign(Datei, Dateiname);
  {$I-}
  Reset(Datei);
  {$I+}
  if IOResult <> 0 then
    Exit($ff);

  try
    ReadLn(Datei, Ueberschrift);
    if Ueberschrift = 'Captain' then
      ReadLn(Datei, Schiff.Captain)
    else
      Ergebnis := $ff;

    ReadLn(Datei, Ueberschrift);
    if Ueberschrift = 'Raumschiff' then
      ReadLn(Datei, Schiff.Typ)
    else
      Ergebnis := $ff;

    ReadLn(Datei, Ueberschrift);
    if Ueberschrift = 'Guthaben' then
      ReadLn(Datei, Schiff.Guthaben)
    else
      Ergebnis := $ff;

    ReadLn(Datei, Ueberschrift);
    if Ueberschrift = 'Legaler Auftrag' then
      ReadLn(Datei, Schiff.Legal)
    else
      Ergebnis := $ff;

    ReadLn(Datei, Ueberschrift);
    if Ueberschrift = 'Geladen?' then
      ReadLn(Datei, Schiff.LadLegal)
    else
      Ergebnis := $ff;

    ReadLn(Datei, Ueberschrift);
    if Ueberschrift = 'Illegaler Auftrag' then
      ReadLn(Datei, Schiff.Illegal)
    else
      Ergebnis := $ff;

    ReadLn(Datei, Ueberschrift);
    if Ueberschrift = 'Geladen?' then
      ReadLn(Datei, Schiff.LadIlleg)
    else
      Ergebnis := $ff;

    Result := Ergebnis;
  finally
    Close(Datei);
  end;
end;

end.
