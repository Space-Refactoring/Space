unit UpgradeDatscTest;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, upgradeunit;

type
  TUpgradeDatscTest = class(TTestCase)
  private
    FTestDirectory: string;
    FPreviousServerPath: string;
    FPreviousSchiff: upgradeunit.Dock;
    FDataFile: string;
    FLogFile: string;
    FInfoFile: string;
    function ReadText (const FileName: string): string;
    procedure WriteText (const FileName, Content: string);
    function ExpectedData: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestErstelltDatendatei;
    procedure TestUeberschreibtDatendatei;
    procedure TestErstelltLogdatei;
    procedure TestErweitertLogdatei;
    procedure TestErstelltInfoDatei;
    procedure TestUeberschreibtInfoDatei;
    procedure TestFehlenderServer;
    procedure TestLogdateiNichtBeschreibbar;
    procedure TestFehlendesInfoVerzeichnis;
    procedure TestUngewoehnlicheGueltigeWerte;
  end;

implementation

uses
  Classes, Sysutils, testregistry;


procedure TUpgradeDatscTest.SetUp;
var
  DirectoryGuid: TGUID;
begin
  inherited SetUp;
  FPreviousServerPath := upgradeunit.ServerPath;
  FPreviousSchiff := upgradeunit.Schiff;
  if CreateGUID(DirectoryGuid) <> 0 then
    Fail('Konnte keine GUID erzeugen');
  FTestDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'UpgradeDatscTest_' + GUIDToString(DirectoryGuid);
  if not ForceDirectories(FTestDirectory + '\info') then
    Fail('Konnte Testverzeichnis nicht anlegen');
  upgradeunit.ServerPath := FTestDirectory;
  upgradeunit.Schiff.Nr := 94;
  upgradeunit.Schiff.Captain := 'Mira';
  upgradeunit.Schiff.Typ := 'Falke';
  upgradeunit.Schiff.Guthaben := 120;
  upgradeunit.Schiff.Legal := 3;
  upgradeunit.Schiff.LadLegal := 'Nein';
  upgradeunit.Schiff.Illegal := 4;
  upgradeunit.Schiff.LadIlleg := 'Ja';
  FDataFile := FTestDirectory + '\Dat_94.txt';
  FLogFile := FTestDirectory + '\Log_94.txt';
  FInfoFile := FTestDirectory + '\info\Dat_94.txt';
end;

procedure TUpgradeDatscTest.TearDown;
begin
  try
    if FileExists(FDataFile) then
      DeleteFile(FDataFile);
    if FileExists(FLogFile) then
      DeleteFile(FLogFile);
    if DirectoryExists(FLogFile) then
      RemoveDir(FLogFile);
    if FileExists(FInfoFile) then
      DeleteFile(FInfoFile);
    if DirectoryExists(FTestDirectory + '\info') then
      RemoveDir(FTestDirectory + '\info');
    if DirectoryExists(FTestDirectory) then
      RemoveDir(FTestDirectory);
  finally
    upgradeunit.ServerPath := FPreviousServerPath;
    upgradeunit.Schiff := FPreviousSchiff;
    inherited TearDown;
  end;
end;

function TUpgradeDatscTest.ReadText (const FileName: string): string;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(FileName);
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure TUpgradeDatscTest.WriteText (const FileName, Content: string);
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := Content;
    Lines.SaveToFile(FileName);
  finally
    Lines.Free;
  end;
end;

function TUpgradeDatscTest.ExpectedData: string;
begin
  Result := 'Captain' + sLineBreak + 'Mira' + sLineBreak +
    'Raumschiff' + sLineBreak + 'Falke' + sLineBreak +
    'Guthaben' + sLineBreak + '120' + sLineBreak +
    'Legaler Auftrag' + sLineBreak + '3' + sLineBreak +
    'Geladen?' + sLineBreak + 'Nein' + sLineBreak +
    'Illegaler Auftrag' + sLineBreak + '4' + sLineBreak +
    'Geladen?' + sLineBreak + 'Ja' + sLineBreak;
end;

procedure TUpgradeDatscTest.TestErstelltDatendatei;
begin
  AssertEquals('Rueckgabewert', 1, Integer(upgradeunit.datsc));
  AssertTrue('Datendatei existiert', FileExists(FDataFile));
  AssertEquals('Inhalt der Datendatei', ExpectedData, ReadText(FDataFile));
end;

procedure TUpgradeDatscTest.TestUeberschreibtDatendatei;
begin
  WriteText(FDataFile, string('Alter Inhalt' + sLineBreak));
  AssertEquals('Rueckgabewert', 1, Integer(upgradeunit.datsc));
  AssertEquals('Alter Inhalt wird ersetzt', ExpectedData, ReadText(FDataFile));
end;

procedure TUpgradeDatscTest.TestErstelltLogdatei;
begin
  AssertEquals('Rueckgabewert', 1, Integer(upgradeunit.datsc));
  AssertTrue('Logdatei existiert', FileExists(FLogFile));
  AssertEquals('Neue Logdatei mit Trennlinie',
    '----------------------' + sLineBreak + ExpectedData, ReadText(FLogFile));
end;

procedure TUpgradeDatscTest.TestErweitertLogdatei;
begin
  WriteText(FLogFile, 'Alter Eintrag' + sLineBreak);
  AssertEquals('Rueckgabewert', 1, Integer(upgradeunit.datsc));
  AssertEquals('Alter Eintrag bleibt erhalten',
    'Alter Eintrag' + sLineBreak + '----- Upgrade ------' + sLineBreak +
    ExpectedData, ReadText(FLogFile));
end;

procedure TUpgradeDatscTest.TestErstelltInfoDatei;
begin
  AssertEquals('Rueckgabewert', 1, Integer(upgradeunit.datsc));
  AssertTrue('Info-Datei existiert', FileExists(FInfoFile));
  AssertEquals('Inhalt der Info-Datei', ExpectedData, ReadText(FInfoFile));
end;

procedure TUpgradeDatscTest.TestUeberschreibtInfoDatei;
begin
  WriteText(FInfoFile, 'Alter Inhalt' + sLineBreak);
  AssertEquals('Rueckgabewert', 1, Integer(upgradeunit.datsc));
  AssertEquals('Alter Inhalt wird ersetzt', ExpectedData, ReadText(FInfoFile));
end;

procedure TUpgradeDatscTest.TestFehlenderServer;
begin
  upgradeunit.ServerPath := FTestDirectory + '\fehlend';
  AssertEquals('Fehlercode bei fehlendem Server', $FF,
    Integer(upgradeunit.datsc));
  AssertFalse('Datendatei fehlt', FileExists(FDataFile));
  AssertFalse('Logdatei fehlt', FileExists(FLogFile));
  AssertFalse('Info-Datei fehlt', FileExists(FInfoFile));
end;

procedure TUpgradeDatscTest.TestLogdateiNichtBeschreibbar;
begin
  AssertTrue('Verzeichnis blockiert Logdatei', CreateDir(FLogFile));
  AssertEquals('Fehlercode bei blockierter Logdatei', $FF,
    Integer(upgradeunit.datsc));
  AssertEquals('Datendatei wird trotzdem geschrieben',
    ExpectedData, ReadText(FDataFile));
  AssertEquals('Info-Datei wird trotzdem geschrieben',
    ExpectedData, ReadText(FInfoFile));
end;

procedure TUpgradeDatscTest.TestFehlendesInfoVerzeichnis;
begin
  AssertTrue('Info-Verzeichnis entfernen', RemoveDir(FTestDirectory + '\info'));
  AssertEquals('Fehlende Info-Datei wird ignoriert', 1,
    Integer(upgradeunit.datsc));
  AssertFalse('Info-Datei fehlt', FileExists(FInfoFile));
  AssertEquals('Datendatei wird geschrieben', ExpectedData, ReadText(FDataFile));
  AssertEquals('Logdatei wird geschrieben',
    '----------------------' + sLineBreak + ExpectedData, ReadText(FLogFile));
end;

procedure TUpgradeDatscTest.TestUngewoehnlicheGueltigeWerte;
var
  ExpectedContent: string;
begin
  upgradeunit.Schiff.Captain := '';
  upgradeunit.Schiff.Guthaben := 0;
  ExpectedContent := 'Captain' + sLineBreak + sLineBreak +
    'Raumschiff' + sLineBreak + 'Falke' + sLineBreak +
    'Guthaben' + sLineBreak + '0' + sLineBreak +
    'Legaler Auftrag' + sLineBreak + '3' + sLineBreak +
    'Geladen?' + sLineBreak + 'Nein' + sLineBreak +
    'Illegaler Auftrag' + sLineBreak + '4' + sLineBreak +
    'Geladen?' + sLineBreak + 'Ja' + sLineBreak;
  AssertEquals('Rueckgabewert bei Randwerten', 1, Integer(upgradeunit.datsc));
  AssertEquals('Randwerte in Datendatei', ExpectedContent, ReadText(FDataFile));
  AssertEquals('Randwerte in Info-Datei', ExpectedContent, ReadText(FInfoFile));
end;

initialization
  RegisterTest(TUpgradeDatscTest);

end.
