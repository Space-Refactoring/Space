unit TestEreignLesen;

{$mode objfpc}{$H+}

interface

implementation

uses
  Classes, SysUtils, fpcunit, testregistry, clientunit;

type
  TTestEreignLesen = class(TTestCase)
  private
    FTempDir: string;
    FServerPath: string;
    FDateiname: string;
    FAlterServerPath: string;
    FAlteEreignisse: array[1..1000] of ereign;
    FAlteAnzahl: Integer;
    procedure SchreibeDatei(const Zeilen: array of string);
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
var
  EreignisIndex: Integer;
begin
  inherited SetUp;
  FAlterServerPath := clientunit.ServerPath;
  FAlteAnzahl := clientunit.Ereign_vb;
  for EreignisIndex := Low(clientunit.Ereignis) to High(clientunit.Ereignis) do
    FAlteEreignisse[EreignisIndex] := clientunit.Ereignis[EreignisIndex];

  FTempDir := SysUtils.GetTempFileName;
  AssertTrue('Temporaerer Name ist vorhanden', FTempDir <> '');
  if FileExists(FTempDir) then
    AssertTrue('Temporaere Datei entfernen', DeleteFile(FTempDir));
  AssertTrue('Testverzeichnis anlegen', ForceDirectories(FTempDir));

  FServerPath := FTempDir + DirectorySeparator + 'server';
  AssertTrue('Serververzeichnis anlegen', ForceDirectories(FServerPath));
  // EreignLesen uses this Windows path directly.
  FDateiname := FServerPath + '\Ereign.dat';
  clientunit.ServerPath := FServerPath;
  FillChar(clientunit.Ereignis, SizeOf(clientunit.Ereignis), 0);
  clientunit.Ereign_vb := 0;
end;

procedure TTestEreignLesen.TearDown;
var
  EreignisIndex: Integer;
begin
  try
    if FileExists(FDateiname) then
      AssertTrue('Testdatei entfernen', DeleteFile(FDateiname));
    if DirectoryExists(FServerPath) then
      AssertTrue('Serververzeichnis entfernen', RemoveDir(FServerPath));
    if DirectoryExists(FTempDir) then
      AssertTrue('Testverzeichnis entfernen', RemoveDir(FTempDir));
  finally
    clientunit.ServerPath := FAlterServerPath;
    clientunit.Ereign_vb := FAlteAnzahl;
    for EreignisIndex := Low(clientunit.Ereignis) to High(clientunit.Ereignis) do
      clientunit.Ereignis[EreignisIndex] := FAlteEreignisse[EreignisIndex];
    inherited TearDown;
  end;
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

procedure TTestEreignLesen.TestLiestEinEreignis;
begin
  SchreibeDatei(['1', 'Piratenangriff', 'Steuerungsschaden', '2300']);

  clientunit.EreignLesen;

  AssertEquals(1, clientunit.Ereign_vb);
  AssertEquals('Piratenangriff', clientunit.Ereignis[1].was);
  AssertEquals('Steuerungsschaden', clientunit.Ereignis[1].defekt);
  AssertEquals(2300, clientunit.Ereignis[1].kosten);
end;

procedure TTestEreignLesen.TestLiestZweiEreignisse;
begin
  SchreibeDatei([
    '1', 'Piratenangriff', 'Steuerungsschaden', '2300',
    '2', 'Asteroidenfeld', 'Radar kaputt', '3600'
  ]);

  clientunit.EreignLesen;

  AssertEquals(2, clientunit.Ereign_vb);
  AssertEquals('Piratenangriff', clientunit.Ereignis[1].was);
  AssertEquals('Steuerungsschaden', clientunit.Ereignis[1].defekt);
  AssertEquals(2300, clientunit.Ereignis[1].kosten);
  AssertEquals('Asteroidenfeld', clientunit.Ereignis[2].was);
  AssertEquals('Radar kaputt', clientunit.Ereignis[2].defekt);
  AssertEquals(3600, clientunit.Ereignis[2].kosten);
end;

procedure TTestEreignLesen.TestLeereDateiSetztNurAnzahlZurueck;
begin
  clientunit.Ereign_vb := 1;
  clientunit.Ereignis[1].was := 'Alter Eintrag';
  clientunit.Ereignis[1].defekt := 'Alter Defekt';
  clientunit.Ereignis[1].kosten := 450;
  SchreibeDatei([]);

  clientunit.EreignLesen;

  AssertEquals(0, clientunit.Ereign_vb);
  AssertEquals('Alter Eintrag', clientunit.Ereignis[1].was);
  AssertEquals('Alter Defekt', clientunit.Ereignis[1].defekt);
  AssertEquals(450, clientunit.Ereignis[1].kosten);
end;

procedure TTestEreignLesen.TestFehlendeDateiErhaeltZustand;
begin
  clientunit.Ereign_vb := 1;
  clientunit.Ereignis[1].was := 'Alter Eintrag';
  clientunit.Ereignis[1].defekt := 'Alter Defekt';
  clientunit.Ereignis[1].kosten := 450;
  AssertFalse(FileExists(FDateiname));

  clientunit.EreignLesen;

  AssertEquals(1, clientunit.Ereign_vb);
  AssertEquals('Alter Eintrag', clientunit.Ereignis[1].was);
  AssertEquals('Alter Defekt', clientunit.Ereignis[1].defekt);
  AssertEquals(450, clientunit.Ereignis[1].kosten);
end;

procedure TTestEreignLesen.TestIgnoriertLeerzeilenZwischenEreignissen;
begin
  SchreibeDatei([
    '', '1', 'Erstes Ereignis', 'Erster Defekt', '100',
    '', '', '2', 'Zweites Ereignis', 'Zweiter Defekt', '200', ''
  ]);

  clientunit.EreignLesen;

  AssertEquals(2, clientunit.Ereign_vb);
  AssertEquals('Erstes Ereignis', clientunit.Ereignis[1].was);
  AssertEquals('Zweites Ereignis', clientunit.Ereignis[2].was);
  AssertEquals('Zweiter Defekt', clientunit.Ereignis[2].defekt);
  AssertEquals(200, clientunit.Ereignis[2].kosten);
end;

procedure TTestEreignLesen.TestErwartetEinsAlsErsteNummer;
begin
  SchreibeDatei(['2', 'Ereignis', 'Defekt', '200']);

  clientunit.EreignLesen;

  AssertEquals(0, clientunit.Ereign_vb);
  AssertEquals('', clientunit.Ereignis[1].was);
  AssertEquals('', clientunit.Ereignis[2].was);
end;

procedure TTestEreignLesen.TestUeberspringtEreignisNachNummernluecke;
begin
  SchreibeDatei([
    '1', 'Erstes Ereignis', 'Erster Defekt', '100',
    '3', 'Drittes Ereignis', 'Dritter Defekt', '300'
  ]);

  clientunit.EreignLesen;

  AssertEquals(1, clientunit.Ereign_vb);
  AssertEquals('Erstes Ereignis', clientunit.Ereignis[1].was);
  AssertEquals('', clientunit.Ereignis[2].was);
  AssertEquals('', clientunit.Ereignis[3].was);
end;

procedure TTestEreignLesen.TestUngueltigeKostenWerden9999;
begin
  SchreibeDatei(['1', 'Ereignis', 'Defekt', 'abc']);

  clientunit.EreignLesen;

  AssertEquals(1, clientunit.Ereign_vb);
  AssertEquals(9999, clientunit.Ereignis[1].kosten);
end;

procedure TTestEreignLesen.TestAkzeptiertLeerzeichenAmZahlenende;
begin
  SchreibeDatei(['1   ', 'Ereignis', 'Defekt', '2300   ']);

  clientunit.EreignLesen;

  AssertEquals(1, clientunit.Ereign_vb);
  AssertEquals('Ereignis', clientunit.Ereignis[1].was);
  AssertEquals(2300, clientunit.Ereignis[1].kosten);
end;

procedure TTestEreignLesen.TestKuerztBeideTexteAuf40Zeichen;
begin
  SchreibeDatei([
    '1', StringOfChar('A', 45), StringOfChar('B', 45), '100'
  ]);

  clientunit.EreignLesen;

  AssertEquals(1, clientunit.Ereign_vb);
  AssertEquals(StringOfChar('A', 40), clientunit.Ereignis[1].was);
  AssertEquals(StringOfChar('B', 40), clientunit.Ereignis[1].defekt);
  AssertEquals(100, clientunit.Ereignis[1].kosten);
end;

initialization
  RegisterTest(TTestEreignLesen);

end.
