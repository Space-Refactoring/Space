unit TestEreignLesen;

{$mode objfpc}{$H+}

interface

implementation

uses
  Classes, SysUtils, fpcunit, testregistry, Unit1;

type
  TTestEreignLesen = class(TTestCase)
  private
    FTempDir: string;
    FServerPath: string;
    FDateiname: string;
    FEreignisse: TEreignisTestListe;
    FAnzahl: Integer;
    procedure SchreibeDatei(const Zeilen: array of string);
    procedure Lesen;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestLiestEinEreignis;
    procedure TestLiestZweiEreignisse;
    procedure TestLeereDateiSetztNurAnzahlZurueck;
    procedure TestFehlendeDateiErhaeltZustand;
    procedure TestIgnoriertLeerzeilenZwischenEreignissen;
    procedure TestErwartetEinsAlsErsteNummer;
    procedure TestUeberspringtEreignisNachNummernluecke;
    procedure TestUngueltigeKostenWerden9999;
    procedure TestAkzeptiertLeerzeichenAmZahlenende;
    procedure TestKuerztBeideTexteAuf40Zeichen;
  end;

procedure TTestEreignLesen.SetUp;
begin
  inherited SetUp;
  FTempDir := SysUtils.GetTempFileName;
  AssertTrue('Temporaerer Name ist vorhanden', FTempDir <> '');
  if FileExists(FTempDir) then
    AssertTrue('Temporaere Datei entfernen', DeleteFile(FTempDir));
  AssertTrue('Testverzeichnis anlegen', ForceDirectories(FTempDir));

  FServerPath := FTempDir + DirectorySeparator + 'server';
  AssertTrue('Serververzeichnis anlegen', ForceDirectories(FServerPath));
  // Use the exact filename requested by the legacy reader.
  FDateiname := FServerPath + '\Ereign.dat';
  FillChar(FEreignisse, SizeOf(FEreignisse), 0);
  FAnzahl := 0;
end;

procedure TTestEreignLesen.TearDown;
begin
  if FileExists(FDateiname) then
    AssertTrue('Testdatei entfernen', DeleteFile(FDateiname));
  if DirectoryExists(FServerPath) then
    AssertTrue('Serververzeichnis entfernen', RemoveDir(FServerPath));
  if DirectoryExists(FTempDir) then
    AssertTrue('Testverzeichnis entfernen', RemoveDir(FTempDir));
  inherited TearDown;
end;

procedure TTestEreignLesen.SchreibeDatei(const Zeilen: array of string);
var
  Inhalt: TStringList;
  ZeilenIndex: Integer;
begin
  Inhalt := TStringList.Create;
  try
    for ZeilenIndex := Low(Zeilen) to High(Zeilen) do
      Inhalt.Add(Zeilen[ZeilenIndex]);
    Inhalt.SaveToFile(FDateiname);
  finally
    Inhalt.Free;
  end;
end;

procedure TTestEreignLesen.Lesen;
begin
  Unit1.EreignLesenFuerTest(FServerPath, FEreignisse, FAnzahl);
end;

procedure TTestEreignLesen.TestLiestEinEreignis;
begin
  SchreibeDatei(['1', 'Piratenangriff', 'Steuerungsschaden', '2300']);

  Lesen;

  AssertEquals(1, FAnzahl);
  AssertEquals('Piratenangriff', FEreignisse[1].was);
  AssertEquals('Steuerungsschaden', FEreignisse[1].defekt);
  AssertEquals(2300, FEreignisse[1].kosten);
end;

procedure TTestEreignLesen.TestLiestZweiEreignisse;
begin
  SchreibeDatei([
    '1', 'Piratenangriff', 'Steuerungsschaden', '2300',
    '2', 'Asteroidenfeld', 'Radar kaputt', '3600'
  ]);

  Lesen;

  AssertEquals(2, FAnzahl);
  AssertEquals('Piratenangriff', FEreignisse[1].was);
  AssertEquals('Steuerungsschaden', FEreignisse[1].defekt);
  AssertEquals(2300, FEreignisse[1].kosten);
  AssertEquals('Asteroidenfeld', FEreignisse[2].was);
  AssertEquals('Radar kaputt', FEreignisse[2].defekt);
  AssertEquals(3600, FEreignisse[2].kosten);
end;

procedure TTestEreignLesen.TestLeereDateiSetztNurAnzahlZurueck;
begin
  FAnzahl := 1;
  FEreignisse[1].was := 'Alter Eintrag';
  FEreignisse[1].defekt := 'Alter Defekt';
  FEreignisse[1].kosten := 450;
  SchreibeDatei([]);

  Lesen;

  AssertEquals(0, FAnzahl);
  AssertEquals('Alter Eintrag', FEreignisse[1].was);
  AssertEquals('Alter Defekt', FEreignisse[1].defekt);
  AssertEquals(450, FEreignisse[1].kosten);
end;

procedure TTestEreignLesen.TestFehlendeDateiErhaeltZustand;
begin
  FAnzahl := 1;
  FEreignisse[1].was := 'Alter Eintrag';
  FEreignisse[1].defekt := 'Alter Defekt';
  FEreignisse[1].kosten := 450;
  AssertFalse(FileExists(FDateiname));

  Lesen;

  AssertEquals(1, FAnzahl);
  AssertEquals('Alter Eintrag', FEreignisse[1].was);
  AssertEquals('Alter Defekt', FEreignisse[1].defekt);
  AssertEquals(450, FEreignisse[1].kosten);
end;

procedure TTestEreignLesen.TestIgnoriertLeerzeilenZwischenEreignissen;
begin
  SchreibeDatei([
    '', '1', 'Erstes Ereignis', 'Erster Defekt', '100',
    '', '', '2', 'Zweites Ereignis', 'Zweiter Defekt', '200', ''
  ]);

  Lesen;

  AssertEquals(2, FAnzahl);
  AssertEquals('Erstes Ereignis', FEreignisse[1].was);
  AssertEquals('Zweites Ereignis', FEreignisse[2].was);
  AssertEquals('Zweiter Defekt', FEreignisse[2].defekt);
  AssertEquals(200, FEreignisse[2].kosten);
end;

procedure TTestEreignLesen.TestErwartetEinsAlsErsteNummer;
begin
  SchreibeDatei(['2', 'Ereignis', 'Defekt', '200']);

  Lesen;

  AssertEquals(0, FAnzahl);
  AssertEquals('', FEreignisse[1].was);
  AssertEquals('', FEreignisse[2].was);
end;

procedure TTestEreignLesen.TestUeberspringtEreignisNachNummernluecke;
begin
  SchreibeDatei([
    '1', 'Erstes Ereignis', 'Erster Defekt', '100',
    '3', 'Drittes Ereignis', 'Dritter Defekt', '300'
  ]);

  Lesen;

  AssertEquals(1, FAnzahl);
  AssertEquals('Erstes Ereignis', FEreignisse[1].was);
  AssertEquals('', FEreignisse[2].was);
  AssertEquals('', FEreignisse[3].was);
end;

procedure TTestEreignLesen.TestUngueltigeKostenWerden9999;
begin
  SchreibeDatei(['1', 'Ereignis', 'Defekt', 'abc']);

  Lesen;

  AssertEquals(1, FAnzahl);
  AssertEquals(9999, FEreignisse[1].kosten);
end;

procedure TTestEreignLesen.TestAkzeptiertLeerzeichenAmZahlenende;
begin
  SchreibeDatei(['1   ', 'Ereignis', 'Defekt', '2300   ']);

  Lesen;

  AssertEquals(1, FAnzahl);
  AssertEquals('Ereignis', FEreignisse[1].was);
  AssertEquals(2300, FEreignisse[1].kosten);
end;

procedure TTestEreignLesen.TestKuerztBeideTexteAuf40Zeichen;
begin
  SchreibeDatei([
    '1', StringOfChar('A', 45), StringOfChar('B', 45), '100'
  ]);

  Lesen;

  AssertEquals(1, FAnzahl);
  AssertEquals(StringOfChar('A', 40), FEreignisse[1].was);
  AssertEquals(StringOfChar('B', 40), FEreignisse[1].defekt);
  AssertEquals(100, FEreignisse[1].kosten);
end;

initialization
  RegisterTest(TTestEreignLesen);

end.
