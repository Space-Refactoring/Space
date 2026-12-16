unit TestPolizeiDatle;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, polizeiunit;

type
  TTestPolizeiDatle = class(TTestCase)
  private
    FTestDir: string;
    FDateiname: string;
    FAlterServerPath: string;
    FAltesSchiff: Dock;
    FStartSchiff: Dock;
    FZeilen: TStringList;
    procedure SchreibeDatei;
    procedure PruefeZahlenfehler;
    function Lesen: Byte;
    procedure PruefeSchiff(const Erwartet: Dock);
    function StandardSchiff: Dock;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestGueltigeDateiLiestAlleFelder;
    procedure TestFehlendeDateiErhaeltSchiff;
    procedure TestLeereDateiErhaeltSchiff;
    procedure TestFalscheErsteUeberschriftErhaeltSchiff;
    procedure TestFalscheLetzteUeberschriftErhaeltLetztesFeld;
    procedure TestKuerztTexteAufFeldlaenge;
    procedure TestLiestNegativeZahlenUndNull;
    procedure TestAkzeptiertLeereTextfelder;
    procedure TestUngueltigeZahlLoestLesefehlerAus;
    procedure TestErneutesLesenUebernimmtGeaenderteDatei;
    procedure TestSchiffsnummerWaehltDatei;
    procedure TestAbgeschnitteneDateiUebernimmtNurGeleseneFelder;
    procedure TestLiestNachFalscherGuthabenUeberschriftWeiter;
    procedure TestUngueltigeLegaleAuftragsnummer;
    procedure TestUngueltigeIllegaleAuftragsnummer;
    procedure TestIgnoriertZusaetzlicheZeilen;
  end;

implementation

procedure TTestPolizeiDatle.SetUp;
begin
  inherited SetUp;
  FAlterServerPath := polizeiunit.ServerPath;
  FAltesSchiff := polizeiunit.Schiff;
  FTestDir := GetTempFileName;
  AssertTrue('Temporaeren Dateinamen erzeugen', FTestDir <> '');
  if FileExists(FTestDir) then
    AssertTrue('Temporaere Datei entfernen', DeleteFile(FTestDir));
  AssertTrue('Testverzeichnis anlegen', ForceDirectories(FTestDir));
  polizeiunit.ServerPath := FTestDir;
  polizeiunit.Schiff.Nr := 88;
  polizeiunit.Schiff.Captain := 'Vorher';
  polizeiunit.Schiff.Typ := 'Alt';
  polizeiunit.Schiff.Guthaben := 999;
  polizeiunit.Schiff.Legal := 9;
  polizeiunit.Schiff.LadLegal := 'Alt legal';
  polizeiunit.Schiff.Illegal := 8;
  polizeiunit.Schiff.LadIlleg := 'Alt illeg';
  FStartSchiff := polizeiunit.Schiff;
  FDateiname := FTestDir + '\Dat_88.txt';
  FZeilen := TStringList.Create;
  FZeilen.AddStrings(['Captain', 'Mira', 'Raumschiff', 'Falke',
    'Guthaben', '120', 'Legaler Auftrag', '3', 'Geladen?', 'Ja',
    'Illegaler Auftrag', '4', 'Geladen?', 'Nein']);
end;

procedure TTestPolizeiDatle.TearDown;
begin
  try
    FZeilen.Free;
    if FileExists(FDateiname) then
      AssertTrue('Testdatei entfernen', DeleteFile(FDateiname));
    if DirectoryExists(FTestDir) then
      AssertTrue('Testverzeichnis entfernen', RemoveDir(FTestDir));
  finally
    polizeiunit.ServerPath := FAlterServerPath;
    polizeiunit.Schiff := FAltesSchiff;
    inherited TearDown;
  end;
end;

procedure TTestPolizeiDatle.SchreibeDatei;
begin
  FZeilen.SaveToFile(FDateiname);
end;

function TTestPolizeiDatle.Lesen: Byte;
begin
  try
    Result := polizeiunit.datle;
  except
    // The legacy reader leaves its file open on a conversion error.
    {$I-}
    CloseFile(polizeiunit.einf);
    {$I+}
    IOResult;
    raise;
  end;
end;

function TTestPolizeiDatle.StandardSchiff: Dock;
begin
  Result := FStartSchiff;
  Result.Captain := 'Mira';
  Result.Typ := 'Falke';
  Result.Guthaben := 120;
  Result.Legal := 3;
  Result.LadLegal := 'Ja';
  Result.Illegal := 4;
  Result.LadIlleg := 'Nein';
end;

procedure TTestPolizeiDatle.PruefeSchiff(const Erwartet: Dock);
begin
  AssertEquals('Schiffsnummer', Erwartet.Nr, polizeiunit.Schiff.Nr);
  AssertEquals('Captain', Erwartet.Captain, polizeiunit.Schiff.Captain);
  AssertEquals('Raumschiff', Erwartet.Typ, polizeiunit.Schiff.Typ);
  AssertEquals('Guthaben', Erwartet.Guthaben, polizeiunit.Schiff.Guthaben);
  AssertEquals('Legaler Auftrag', Erwartet.Legal, polizeiunit.Schiff.Legal);
  AssertEquals('Legale Ladung', Erwartet.LadLegal, polizeiunit.Schiff.LadLegal);
  AssertEquals('Illegaler Auftrag', Erwartet.Illegal, polizeiunit.Schiff.Illegal);
  AssertEquals('Illegale Ladung', Erwartet.LadIlleg, polizeiunit.Schiff.LadIlleg);
end;

procedure TTestPolizeiDatle.TestGueltigeDateiLiestAlleFelder;
begin
  SchreibeDatei;

  AssertEquals('Gueltige Datei', 1, Lesen);
  PruefeSchiff(StandardSchiff);
end;

procedure TTestPolizeiDatle.TestFehlendeDateiErhaeltSchiff;
begin
  AssertFalse('Datei fehlt', FileExists(FDateiname));

  AssertEquals('Fehlende Datei', $ff, Lesen);
  PruefeSchiff(FStartSchiff);
end;

procedure TTestPolizeiDatle.TestLeereDateiErhaeltSchiff;
begin
  FZeilen.Clear;
  SchreibeDatei;

  AssertEquals('Leere Datei', $ff, Lesen);
  PruefeSchiff(FStartSchiff);
end;

procedure TTestPolizeiDatle.TestFalscheErsteUeberschriftErhaeltSchiff;
begin
  FZeilen[0] := 'captain';
  SchreibeDatei;

  AssertEquals('Ueberschrift ist gross-/kleinschreibungssensitiv', $ff, Lesen);
  PruefeSchiff(FStartSchiff);
end;

procedure TTestPolizeiDatle.TestFalscheLetzteUeberschriftErhaeltLetztesFeld;
var
  Erwartet: Dock;
begin
  FZeilen[12] := 'Falsche Ueberschrift';
  SchreibeDatei;
  Erwartet := StandardSchiff;
  Erwartet.LadIlleg := FStartSchiff.LadIlleg;

  AssertEquals('Fehler bei letzter Ueberschrift', $ff, Lesen);
  PruefeSchiff(Erwartet);
end;

procedure TTestPolizeiDatle.TestKuerztTexteAufFeldlaenge;
var
  Erwartet: Dock;
begin
  FZeilen[1] := StringOfChar('A', 45);
  FZeilen[3] := StringOfChar('B', 15);
  FZeilen[9] := StringOfChar('C', 15);
  FZeilen[13] := StringOfChar('D', 15);
  SchreibeDatei;
  Erwartet := StandardSchiff;
  Erwartet.Captain := StringOfChar('A', 40);
  Erwartet.Typ := StringOfChar('B', 10);
  Erwartet.LadLegal := StringOfChar('C', 10);
  Erwartet.LadIlleg := StringOfChar('D', 10);

  AssertEquals('Lange Texte sind erlaubt', 1, Lesen);
  PruefeSchiff(Erwartet);
end;

procedure TTestPolizeiDatle.TestLiestNegativeZahlenUndNull;
var
  Erwartet: Dock;
begin
  FZeilen[5] := '-120';
  FZeilen[7] := '-3';
  FZeilen[11] := '0';
  SchreibeDatei;
  Erwartet := StandardSchiff;
  Erwartet.Guthaben := -120;
  Erwartet.Legal := -3;
  Erwartet.Illegal := 0;

  AssertEquals('Vorzeichen und Null werden gelesen', 1, Lesen);
  PruefeSchiff(Erwartet);
end;

procedure TTestPolizeiDatle.TestAkzeptiertLeereTextfelder;
var
  Erwartet: Dock;
begin
  FZeilen[1] := '';
  FZeilen[3] := '';
  FZeilen[9] := '';
  FZeilen[13] := '';
  SchreibeDatei;
  Erwartet := StandardSchiff;
  Erwartet.Captain := '';
  Erwartet.Typ := '';
  Erwartet.LadLegal := '';
  Erwartet.LadIlleg := '';

  AssertEquals('Leere Texte sind erlaubt', 1, Lesen);
  PruefeSchiff(Erwartet);
end;

procedure TTestPolizeiDatle.PruefeZahlenfehler;
begin
  SchreibeDatei;

  try
    Lesen;
    Fail('Ungueltige Zahl muss einen EInOutError ausloesen');
  except
    on Fehler: EInOutError do
      AssertEquals('Ungueltiges Zahlenformat', 106, Fehler.ErrorCode);
  end;
end;

procedure TTestPolizeiDatle.TestUngueltigeZahlLoestLesefehlerAus;
begin
  FZeilen[5] := 'keine Zahl';
  PruefeZahlenfehler;
  AssertEquals('Captain wurde bereits gelesen', 'Mira', polizeiunit.Schiff.Captain);
  AssertEquals('Typ wurde bereits gelesen', 'Falke', polizeiunit.Schiff.Typ);
  AssertEquals('Spaeteres Feld bleibt unveraendert',
    FStartSchiff.Legal, polizeiunit.Schiff.Legal);
  AssertEquals('Letztes Feld bleibt unveraendert',
    FStartSchiff.LadIlleg, polizeiunit.Schiff.LadIlleg);
end;

procedure TTestPolizeiDatle.TestErneutesLesenUebernimmtGeaenderteDatei;
var
  Erwartet: Dock;
begin
  SchreibeDatei;
  AssertEquals('Erster Aufruf', 1, Lesen);
  PruefeSchiff(StandardSchiff);

  FZeilen[1] := 'Neu';
  FZeilen[3] := '2';
  FZeilen[5] := '450';
  FZeilen[7] := '0';
  FZeilen[9] := 'Nein';
  FZeilen[11] := '7';
  FZeilen[13] := 'Ja';
  SchreibeDatei;
  Erwartet := StandardSchiff;
  Erwartet.Captain := 'Neu';
  Erwartet.Typ := '2';
  Erwartet.Guthaben := 450;
  Erwartet.Legal := 0;
  Erwartet.LadLegal := 'Nein';
  Erwartet.Illegal := 7;
  Erwartet.LadIlleg := 'Ja';

  AssertEquals('Zweiter Aufruf', 1, Lesen);
  PruefeSchiff(Erwartet);
end;

procedure TTestPolizeiDatle.TestSchiffsnummerWaehltDatei;
var
  ZweiteDatei: string;
  Erwartet: Dock;
begin
  SchreibeDatei;
  ZweiteDatei := FTestDir + '\Dat_17.txt';
  FZeilen[1] := 'Luna';
  FZeilen[5] := '750';
  FZeilen.SaveToFile(ZweiteDatei);
  try
    polizeiunit.Schiff.Nr := 17;
    Erwartet := StandardSchiff;
    Erwartet.Nr := 17;
    Erwartet.Captain := 'Luna';
    Erwartet.Guthaben := 750;
    AssertEquals('Datei von Schiff 17', 1, Lesen);
    PruefeSchiff(Erwartet);

    polizeiunit.Schiff.Nr := 88;
    AssertEquals('Zurueck zu Schiff 88', 1, Lesen);
    PruefeSchiff(StandardSchiff);
  finally
    AssertTrue('Zweite Testdatei entfernen', DeleteFile(ZweiteDatei));
  end;
end;

procedure TTestPolizeiDatle.TestAbgeschnitteneDateiUebernimmtNurGeleseneFelder;
var
  Erwartet: Dock;
begin
  while FZeilen.Count > 6 do
    FZeilen.Delete(FZeilen.Count - 1);
  SchreibeDatei;
  Erwartet := FStartSchiff;
  Erwartet.Captain := 'Mira';
  Erwartet.Typ := 'Falke';
  Erwartet.Guthaben := 120;

  AssertEquals('Dateiende nach Guthaben', $ff, Lesen);
  PruefeSchiff(Erwartet);
end;

procedure TTestPolizeiDatle.TestLiestNachFalscherGuthabenUeberschriftWeiter;
var
  Erwartet: Dock;
begin
  // Bei falscher Ueberschrift liest datle keine zugehoerige Wertzeile.
  FZeilen[4] := 'Kontostand';
  FZeilen.Delete(5);
  SchreibeDatei;
  Erwartet := StandardSchiff;
  Erwartet.Guthaben := FStartSchiff.Guthaben;

  AssertEquals('Fehler bleibt trotz gueltiger Folgefelder', $ff, Lesen);
  PruefeSchiff(Erwartet);
end;

procedure TTestPolizeiDatle.TestUngueltigeLegaleAuftragsnummer;
begin
  FZeilen[7] := 'abc';
  PruefeZahlenfehler;
  AssertEquals('Guthaben gelesen', 120, polizeiunit.Schiff.Guthaben);
  AssertEquals('Ladung unveraendert', FStartSchiff.LadLegal,
    polizeiunit.Schiff.LadLegal);
  AssertEquals('Illegaler Auftrag unveraendert', FStartSchiff.Illegal,
    polizeiunit.Schiff.Illegal);
end;

procedure TTestPolizeiDatle.TestUngueltigeIllegaleAuftragsnummer;
begin
  FZeilen[11] := 'abc';
  PruefeZahlenfehler;
  AssertEquals('Legaler Auftrag gelesen', 3, polizeiunit.Schiff.Legal);
  AssertEquals('Legale Ladung gelesen', 'Ja', polizeiunit.Schiff.LadLegal);
  AssertEquals('Illegale Ladung unveraendert', FStartSchiff.LadIlleg,
    polizeiunit.Schiff.LadIlleg);
end;

procedure TTestPolizeiDatle.TestIgnoriertZusaetzlicheZeilen;
begin
  FZeilen.AddStrings(['Captain', 'Anderer Name', 'Guthaben', '9999']);
  SchreibeDatei;

  AssertEquals('Zusatzzeilen nach dem Datensatz', 1, Lesen);
  PruefeSchiff(StandardSchiff);
end;

initialization
  RegisterTest(TTestPolizeiDatle);

end.
