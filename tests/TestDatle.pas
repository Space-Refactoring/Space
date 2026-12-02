unit TestDatle;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry, DatleReader;

type
  TTestDatle = class(TTestCase)
  private
    FDateiname: string;
    FSchiff: TSchiffDaten;
    FErgebnis: Byte;
    procedure WriteLines(const Lines: array of string);
    procedure WriteStandardFile;
    procedure WriteFileWithBadHeader(BadHeaderLine: Integer;
      const BadHeader: string);
    procedure WriteStandardFileWithValues(BadHeaderLine: Integer;
      const BadHeader: string; const CaptainValue: string;
      const GuthabenValue: string);
    procedure ReadDatle;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestGueltigeDateiLiestAlleFelder;
    procedure TestFehlendeDatei;
    procedure TestFalscheCaptainUeberschrift;
    procedure TestFalscheRaumschiffUeberschrift;
    procedure TestFalscheGuthabenUeberschrift;
    procedure TestFalscheLegalerAuftragUeberschrift;
    procedure TestFalscheIllegalerAuftragUeberschrift;
    procedure TestFalscheLetzteGeladenUeberschrift;
    procedure TestLeereDatei;
    procedure TestUngewoehnlicheGueltigeWerte;
  end;

implementation

procedure TTestDatle.SetUp;
begin
  inherited SetUp;
  FDateiname := GetTempFileName(GetTempDir(False), 'dtl');
  DeleteFile(FDateiname);

  FillChar(FSchiff, SizeOf(FSchiff), 0);
  FSchiff.Nr := 88;
  FSchiff.Captain := 'Vorher';
  FSchiff.Typ := 'Alt';
  FSchiff.Guthaben := 999;
  FSchiff.Legal := 9;
  FSchiff.LadLegal := 'Alt';
  FSchiff.Illegal := 8;
  FSchiff.LadIlleg := 'Alt';
  FErgebnis := 0;
end;

procedure TTestDatle.TearDown;
begin
  if FileExists(FDateiname) then
    DeleteFile(FDateiname);
  inherited TearDown;
end;

procedure TTestDatle.WriteLines(const Lines: array of string);
var
  Datei: Text;
  I: Integer;
begin
  Assign(Datei, FDateiname);
  Rewrite(Datei);
  try
    for I := Low(Lines) to High(Lines) do
      WriteLn(Datei, Lines[I]);
  finally
    Close(Datei);
  end;
end;

procedure TTestDatle.WriteStandardFile;
begin
  WriteStandardFileWithValues(-1, '', 'Mira', '120');
end;

procedure TTestDatle.WriteFileWithBadHeader(BadHeaderLine: Integer;
  const BadHeader: string);
begin
  WriteStandardFileWithValues(BadHeaderLine, BadHeader, 'Mira', '120');
end;

procedure TTestDatle.WriteStandardFileWithValues(BadHeaderLine: Integer;
  const BadHeader: string; const CaptainValue: string;
  const GuthabenValue: string);
var
  Lines: array[0..13] of string;
begin
  Lines[0] := 'Captain';
  Lines[1] := CaptainValue;
  Lines[2] := 'Raumschiff';
  Lines[3] := 'Falke';
  Lines[4] := 'Guthaben';
  Lines[5] := GuthabenValue;
  Lines[6] := 'Legaler Auftrag';
  Lines[7] := '3';
  Lines[8] := 'Geladen?';
  Lines[9] := 'Nein';
  Lines[10] := 'Illegaler Auftrag';
  Lines[11] := '4';
  Lines[12] := 'Geladen?';
  Lines[13] := 'Ja';

  if (BadHeaderLine >= Low(Lines)) and (BadHeaderLine <= High(Lines)) then
    Lines[BadHeaderLine] := BadHeader;

  WriteLines(Lines);
end;

procedure TTestDatle.ReadDatle;
begin
  FErgebnis := DatleAusDatei(FDateiname, FSchiff);
end;

procedure TTestDatle.TestGueltigeDateiLiestAlleFelder;
begin
  WriteStandardFile;

  ReadDatle;

  AssertEquals('Rueckgabewert bei gueltiger Datei', 1, FErgebnis);
  AssertEquals('Captain', 'Mira', FSchiff.Captain);
  AssertEquals('Raumschiff', 'Falke', FSchiff.Typ);
  AssertEquals('Guthaben', 120, FSchiff.Guthaben);
  AssertEquals('Legaler Auftrag', 3, FSchiff.Legal);
  AssertEquals('Legale Ladung', 'Nein', FSchiff.LadLegal);
  AssertEquals('Illegaler Auftrag', 4, FSchiff.Illegal);
  AssertEquals('Illegale Ladung', 'Ja', FSchiff.LadIlleg);
  AssertEquals('Schiffsnummer bleibt unveraendert', 88, FSchiff.Nr);
end;

procedure TTestDatle.TestFehlendeDatei;
begin
  ReadDatle;

  AssertEquals('Fehlercode bei fehlender Datei', $ff, FErgebnis);
  AssertEquals('Captain bleibt unveraendert', 'Vorher', FSchiff.Captain);
  AssertEquals('Typ bleibt unveraendert', 'Alt', FSchiff.Typ);
  AssertEquals('Guthaben bleibt unveraendert', 999, FSchiff.Guthaben);
  AssertEquals('Legal bleibt unveraendert', 9, FSchiff.Legal);
  AssertEquals('LadLegal bleibt unveraendert', 'Alt', FSchiff.LadLegal);
  AssertEquals('Illegal bleibt unveraendert', 8, FSchiff.Illegal);
  AssertEquals('LadIlleg bleibt unveraendert', 'Alt', FSchiff.LadIlleg);
end;

procedure TTestDatle.TestFalscheCaptainUeberschrift;
begin
  WriteFileWithBadHeader(0, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Captain-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Captain bleibt unveraendert', 'Vorher', FSchiff.Captain);
  AssertEquals('Raumschiff bleibt unveraendert', 'Alt', FSchiff.Typ);
end;

procedure TTestDatle.TestFalscheRaumschiffUeberschrift;
begin
  WriteFileWithBadHeader(2, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Raumschiff-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Captain wurde zuvor gelesen', 'Mira', FSchiff.Captain);
  AssertEquals('Raumschiff bleibt unveraendert', 'Alt', FSchiff.Typ);
end;

procedure TTestDatle.TestFalscheGuthabenUeberschrift;
begin
  WriteFileWithBadHeader(4, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Guthaben-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Captain wurde zuvor gelesen', 'Mira', FSchiff.Captain);
  AssertEquals('Raumschiff wurde zuvor gelesen', 'Falke', FSchiff.Typ);
  AssertEquals('Guthaben bleibt unveraendert', 999, FSchiff.Guthaben);
end;

procedure TTestDatle.TestFalscheLegalerAuftragUeberschrift;
begin
  WriteFileWithBadHeader(6, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Auftrags-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Guthaben wurde zuvor gelesen', 120, FSchiff.Guthaben);
  AssertEquals('Legal bleibt unveraendert', 9, FSchiff.Legal);
end;

procedure TTestDatle.TestFalscheIllegalerAuftragUeberschrift;
begin
  WriteFileWithBadHeader(10, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Auftrags-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Legale Ladung wurde zuvor gelesen', 'Nein', FSchiff.LadLegal);
  AssertEquals('Illegal bleibt unveraendert', 8, FSchiff.Illegal);
end;

procedure TTestDatle.TestFalscheLetzteGeladenUeberschrift;
begin
  WriteFileWithBadHeader(12, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher letzter Geladen-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Illegaler Auftrag wurde zuvor gelesen', 4, FSchiff.Illegal);
  AssertEquals('LadIlleg bleibt unveraendert', 'Alt', FSchiff.LadIlleg);
end;

procedure TTestDatle.TestLeereDatei;
begin
  WriteLines([]);

  ReadDatle;

  AssertEquals('Fehlercode bei leerer Datei', $ff, FErgebnis);
  AssertEquals('Captain bleibt unveraendert', 'Vorher', FSchiff.Captain);
end;

procedure TTestDatle.TestUngewoehnlicheGueltigeWerte;
begin
  WriteStandardFileWithValues(-1, '', '', '0');
  ReadDatle;

  AssertEquals('Rueckgabewert bei gueltigen Randwerten', 1, FErgebnis);
  AssertEquals('Leerer Captain', '', FSchiff.Captain);
  AssertEquals('Guthaben Null', 0, FSchiff.Guthaben);
end;

initialization
  RegisterTest(TTestDatle);

end.
