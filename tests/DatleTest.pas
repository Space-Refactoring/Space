unit DatleTest;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry, clientunit;

type
  TDatleTest = class(TTestCase)
  private
    FDateiname: string;
    FTestDirectory: string;
    FPreviousServerPath: string;
    FPreviousSchiff: Dock;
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

uses
  Datenspeicherung;

procedure TDatleTest.SetUp;
var
  Guid: TGUID;
begin
  inherited SetUp;
  FPreviousServerPath := ServerPath;
  FPreviousSchiff := Schiff;

  if CreateGUID(Guid) <> 0 then
    Fail('Konnte kein temporaeres Testverzeichnis erzeugen');

  FTestDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'DatleTest_' + GUIDToString(Guid);
  if not ForceDirectories(FTestDirectory) then
    Fail('Konnte temporaeres Testverzeichnis nicht anlegen');

  ServerPath := FTestDirectory;
  FillChar(Schiff, SizeOf(Schiff), 0);
  Schiff.Nr := 88;
  Schiff.Captain := 'Vorher';
  Schiff.Typ := 'Alt';
  Schiff.Guthaben := 999;
  Schiff.Legal := 9;
  Schiff.LadLegal := 'Alt';
  Schiff.Illegal := 8;
  Schiff.LadIlleg := 'Alt';
  FDateiname := ServerPath + '\Dat_' + IntToStr(Schiff.Nr) + '.txt';
  FErgebnis := 0;
end;

procedure TDatleTest.TearDown;
begin
  if FileExists(FDateiname) then
    DeleteFile(FDateiname);
  if DirectoryExists(FTestDirectory) then
    RemoveDir(FTestDirectory);

  ServerPath := FPreviousServerPath;
  Schiff := FPreviousSchiff;
  inherited TearDown;
end;

procedure TDatleTest.WriteLines(const Lines: array of string);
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

procedure TDatleTest.WriteStandardFile;
begin
  WriteStandardFileWithValues(-1, '', 'Mira', '120');
end;

procedure TDatleTest.WriteFileWithBadHeader(BadHeaderLine: Integer;
  const BadHeader: string);
begin
  WriteStandardFileWithValues(BadHeaderLine, BadHeader, 'Mira', '120');
end;

procedure TDatleTest.WriteStandardFileWithValues(BadHeaderLine: Integer;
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

procedure TDatleTest.ReadDatle;
begin
  FErgebnis := datle;
end;

procedure TDatleTest.TestGueltigeDateiLiestAlleFelder;
begin
  WriteStandardFile;
  ReadDatle;

  AssertEquals('Rueckgabewert bei gueltiger Datei', 1, FErgebnis);
  AssertEquals('Captain', 'Mira', Schiff.Captain);
  AssertEquals('Raumschiff', 'Falke', Schiff.Typ);
  AssertEquals('Guthaben', 120, Schiff.Guthaben);
  AssertEquals('Legaler Auftrag', 3, Schiff.Legal);
  AssertEquals('Legale Ladung', 'Nein', Schiff.LadLegal);
  AssertEquals('Illegaler Auftrag', 4, Schiff.Illegal);
  AssertEquals('Illegale Ladung', 'Ja', Schiff.LadIlleg);
  AssertEquals('Schiffsnummer bleibt unveraendert', 88, Schiff.Nr);
end;

procedure TDatleTest.TestFehlendeDatei;
begin
  ReadDatle;

  AssertEquals('Fehlercode bei fehlender Datei', $ff, FErgebnis);
  AssertEquals('Captain bleibt unveraendert', 'Vorher', Schiff.Captain);
  AssertEquals('Typ bleibt unveraendert', 'Alt', Schiff.Typ);
  AssertEquals('Guthaben bleibt unveraendert', 999, Schiff.Guthaben);
  AssertEquals('Legal bleibt unveraendert', 9, Schiff.Legal);
  AssertEquals('LadLegal bleibt unveraendert', 'Alt', Schiff.LadLegal);
  AssertEquals('Illegal bleibt unveraendert', 8, Schiff.Illegal);
  AssertEquals('LadIlleg bleibt unveraendert', 'Alt', Schiff.LadIlleg);
end;

procedure TDatleTest.TestFalscheCaptainUeberschrift;
begin
  WriteFileWithBadHeader(0, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Captain-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Captain bleibt unveraendert', 'Vorher', Schiff.Captain);
  AssertEquals('Raumschiff bleibt unveraendert', 'Alt', Schiff.Typ);
end;

procedure TDatleTest.TestFalscheRaumschiffUeberschrift;
begin
  WriteFileWithBadHeader(2, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Raumschiff-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Captain wurde zuvor gelesen', 'Mira', Schiff.Captain);
  AssertEquals('Raumschiff bleibt unveraendert', 'Alt', Schiff.Typ);
end;

procedure TDatleTest.TestFalscheGuthabenUeberschrift;
begin
  WriteFileWithBadHeader(4, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Guthaben-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Captain wurde zuvor gelesen', 'Mira', Schiff.Captain);
  AssertEquals('Raumschiff wurde zuvor gelesen', 'Falke', Schiff.Typ);
  AssertEquals('Guthaben bleibt unveraendert', 999, Schiff.Guthaben);
end;

procedure TDatleTest.TestFalscheLegalerAuftragUeberschrift;
begin
  WriteFileWithBadHeader(6, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Auftrags-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Guthaben wurde zuvor gelesen', 120, Schiff.Guthaben);
  AssertEquals('Legal bleibt unveraendert', 9, Schiff.Legal);
end;

procedure TDatleTest.TestFalscheIllegalerAuftragUeberschrift;
begin
  WriteFileWithBadHeader(10, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher Auftrags-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Legale Ladung wurde zuvor gelesen', 'Nein', Schiff.LadLegal);
  AssertEquals('Illegal bleibt unveraendert', 8, Schiff.Illegal);
end;

procedure TDatleTest.TestFalscheLetzteGeladenUeberschrift;
begin
  WriteFileWithBadHeader(12, 'Falsche Ueberschrift');
  ReadDatle;

  AssertEquals('Fehlercode bei falscher letzter Geladen-Ueberschrift', $ff,
    FErgebnis);
  AssertEquals('Illegaler Auftrag wurde zuvor gelesen', 4, Schiff.Illegal);
  AssertEquals('LadIlleg bleibt unveraendert', 'Alt', Schiff.LadIlleg);
end;

procedure TDatleTest.TestLeereDatei;
begin
  WriteLines([]);
  ReadDatle;

  AssertEquals('Fehlercode bei leerer Datei', $ff, FErgebnis);
  AssertEquals('Captain bleibt unveraendert', 'Vorher', Schiff.Captain);
end;

procedure TDatleTest.TestUngewoehnlicheGueltigeWerte;
begin
  WriteStandardFileWithValues(-1, '', '', '0');
  ReadDatle;

  AssertEquals('Rueckgabewert bei gueltigen Randwerten', 1, FErgebnis);
  AssertEquals('Leerer Captain', '', Schiff.Captain);
  AssertEquals('Guthaben Null', 0, Schiff.Guthaben);
end;

initialization
  RegisterTest(TDatleTest);

end.
