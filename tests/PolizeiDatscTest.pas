unit PolizeiDatscTest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, polizeiunit;

type
  TPolizeiDatscTest = class(TTestCase)
  private
    FTestDirectory: string;
    FPreviousServerPath: string;
    FPreviousSchiff: polizeiunit.Dock;
    FDataFile: string;
    FLogFile: string;
    FInfoFile: string;
    function ReadText(const FileName: string): string;
    procedure WriteText(const FileName, Content: string);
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

procedure TPolizeiDatscTest.SetUp;
var
  DirectoryGuid: TGUID;
begin
  inherited SetUp;
  FPreviousServerPath := polizeiunit.ServerPath;
  FPreviousSchiff := polizeiunit.Schiff;
  if CreateGUID(DirectoryGuid) <> 0 then
    Fail('Konnte keine GUID erzeugen');
  FTestDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'PolizeiDatscTest_' + GUIDToString(DirectoryGuid);
  if not ForceDirectories(FTestDirectory + '\info') then
    Fail('Konnte Testverzeichnis nicht anlegen');
  polizeiunit.ServerPath := FTestDirectory;
  polizeiunit.Schiff.Nr := 97;
  polizeiunit.Schiff.Captain := 'Mira';
  polizeiunit.Schiff.Typ := 'Falke';
  polizeiunit.Schiff.Guthaben := 120;
  polizeiunit.Schiff.Legal := 3;
  polizeiunit.Schiff.LadLegal := 'Nein';
  polizeiunit.Schiff.Illegal := 4;
  polizeiunit.Schiff.LadIlleg := 'Ja';
  FDataFile := FTestDirectory + '\Dat_97.txt';
  FLogFile := FTestDirectory + '\Log_97.txt';
  FInfoFile := FTestDirectory + '\info\Dat_97.txt';
end;

procedure TPolizeiDatscTest.TearDown;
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
    polizeiunit.ServerPath := FPreviousServerPath;
    polizeiunit.Schiff := FPreviousSchiff;
    inherited TearDown;
  end;
end;

function TPolizeiDatscTest.ReadText(const FileName: string): string;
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

procedure TPolizeiDatscTest.WriteText(const FileName, Content: string);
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

function TPolizeiDatscTest.ExpectedData: string;
begin
  Result := 'Captain' + sLineBreak + 'Mira' + sLineBreak +
    'Raumschiff' + sLineBreak + 'Falke' + sLineBreak +
    'Guthaben' + sLineBreak + '120' + sLineBreak +
    'Legaler Auftrag' + sLineBreak + '3' + sLineBreak +
    'Geladen?' + sLineBreak + 'Nein' + sLineBreak +
    'Illegaler Auftrag' + sLineBreak + '4' + sLineBreak +
    'Geladen?' + sLineBreak + 'Ja' + sLineBreak;
end;

procedure TPolizeiDatscTest.TestErstelltDatendatei;
begin
  AssertEquals('Rueckgabewert', 1, Integer(polizeiunit.datsc));
  AssertTrue('Datendatei existiert', FileExists(FDataFile));
  AssertEquals('Inhalt der Datendatei', ExpectedData, ReadText(FDataFile));
end;

procedure TPolizeiDatscTest.TestUeberschreibtDatendatei;
begin
  WriteText(FDataFile, string('Alter Inhalt' + sLineBreak));
  AssertEquals('Rueckgabewert', 1, Integer(polizeiunit.datsc));
  AssertEquals('Alter Inhalt wird ersetzt', ExpectedData, ReadText(FDataFile));
end;

procedure TPolizeiDatscTest.TestErstelltLogdatei;
begin
  AssertEquals('Rueckgabewert', 1, Integer(polizeiunit.datsc));
  AssertTrue('Logdatei existiert', FileExists(FLogFile));
  AssertEquals('Neue Logdatei mit Trennlinie',
    '----------------------' + sLineBreak + ExpectedData, ReadText(FLogFile));
end;

procedure TPolizeiDatscTest.TestErweitertLogdatei;
begin
  WriteText(FLogFile, 'Alter Eintrag' + sLineBreak);
  AssertEquals('Rueckgabewert', 1, Integer(polizeiunit.datsc));
  AssertEquals('Alter Eintrag bleibt erhalten',
    'Alter Eintrag' + sLineBreak + '----- Polizei ------' + sLineBreak +
    ExpectedData, ReadText(FLogFile));
end;

procedure TPolizeiDatscTest.TestErstelltInfoDatei;
begin
  AssertEquals('Rueckgabewert', 1, Integer(polizeiunit.datsc));
  AssertTrue('Info-Datei existiert', FileExists(FInfoFile));
  AssertEquals('Inhalt der Info-Datei', ExpectedData, ReadText(FInfoFile));
end;

procedure TPolizeiDatscTest.TestUeberschreibtInfoDatei;
begin
  WriteText(FInfoFile, 'Alter Inhalt' + sLineBreak);
  AssertEquals('Rueckgabewert', 1, Integer(polizeiunit.datsc));
  AssertEquals('Alter Inhalt wird ersetzt', ExpectedData, ReadText(FInfoFile));
end;

procedure TPolizeiDatscTest.TestFehlenderServer;
begin
  polizeiunit.ServerPath := FTestDirectory + '\fehlend';
  AssertEquals('Fehlercode bei fehlendem Server', $FF,
    Integer(polizeiunit.datsc));
  AssertFalse('Datendatei fehlt', FileExists(FDataFile));
  AssertFalse('Logdatei fehlt', FileExists(FLogFile));
  AssertFalse('Info-Datei fehlt', FileExists(FInfoFile));
end;

procedure TPolizeiDatscTest.TestLogdateiNichtBeschreibbar;
begin
  AssertTrue('Verzeichnis blockiert Logdatei', CreateDir(FLogFile));
  AssertEquals('Fehlercode bei blockierter Logdatei', $FF,
    Integer(polizeiunit.datsc));
  AssertEquals('Datendatei wird trotzdem geschrieben',
    ExpectedData, ReadText(FDataFile));
  AssertEquals('Info-Datei wird trotzdem geschrieben',
    ExpectedData, ReadText(FInfoFile));
end;

procedure TPolizeiDatscTest.TestFehlendesInfoVerzeichnis;
begin
  AssertTrue('Info-Verzeichnis entfernen', RemoveDir(FTestDirectory + '\info'));
  AssertEquals('Fehlende Info-Datei wird ignoriert', 1,
    Integer(polizeiunit.datsc));
  AssertFalse('Info-Datei fehlt', FileExists(FInfoFile));
  AssertEquals('Datendatei wird geschrieben', ExpectedData, ReadText(FDataFile));
  AssertEquals('Logdatei wird geschrieben',
    '----------------------' + sLineBreak + ExpectedData, ReadText(FLogFile));
end;

procedure TPolizeiDatscTest.TestUngewoehnlicheGueltigeWerte;
var
  ExpectedContent: string;
begin
  polizeiunit.Schiff.Captain := '';
  polizeiunit.Schiff.Guthaben := 0;
  ExpectedContent := 'Captain' + sLineBreak + sLineBreak +
    'Raumschiff' + sLineBreak + 'Falke' + sLineBreak +
    'Guthaben' + sLineBreak + '0' + sLineBreak +
    'Legaler Auftrag' + sLineBreak + '3' + sLineBreak +
    'Geladen?' + sLineBreak + 'Nein' + sLineBreak +
    'Illegaler Auftrag' + sLineBreak + '4' + sLineBreak +
    'Geladen?' + sLineBreak + 'Ja' + sLineBreak;
  AssertEquals('Rueckgabewert bei Randwerten', 1, Integer(polizeiunit.datsc));
  AssertEquals('Randwerte in Datendatei', ExpectedContent, ReadText(FDataFile));
  AssertEquals('Randwerte in Info-Datei', ExpectedContent, ReadText(FInfoFile));
end;

initialization
  RegisterTest(TPolizeiDatscTest);

end.
