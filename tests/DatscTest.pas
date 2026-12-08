unit DatscTest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, clientunit;

type
  TDatscTest = class(TTestCase)
  private
    FTestDirectory, FServerDirectory, FBServerDirectory: string;
    FPreviousSchiff: Dock;
    FPreviousServerPath, FPreviousBServerPath: string;
    FPreviousBServerDa: Boolean;
    FPreviousSektor: Byte;
    function ReadText(const Name: string): string;
    procedure PutText(const Name, Value: string);
    function ExpectedData: string;
    procedure RemoveTree(const Dir: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestErstelltDatendatei;
    procedure TestUeberschreibtDatendatei;
    procedure TestErstelltLogdatei;
    procedure TestErweitertLogdatei;
    procedure TestSchreibtDateienAufBeideServer;
    procedure TestFehlenderHauptserver;
    procedure TestLogdateiNichtBeschreibbar;
    procedure TestFehlendesInfoVerzeichnis;
    procedure TestDeaktivierterZweitserver;
    procedure TestFehlenderZweitserver;
  end;

implementation

procedure TDatscTest.SetUp;
var
  Guid: TGUID;
begin
  inherited SetUp;
  FPreviousSchiff := Schiff;
  FPreviousServerPath := ServerPath;
  FPreviousBServerPath := BServerPath;
  FPreviousBServerDa := BServerDa;
  FPreviousSektor := Sektor;
  if CreateGUID(Guid) <> 0 then
    Fail('Konnte kein temporaeres Testverzeichnis erzeugen');
  FTestDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'DatscTest_' + GUIDToString(Guid);
  FServerDirectory := FTestDirectory + '\A';
  FBServerDirectory := FTestDirectory + '\B';
  AssertTrue('Hauptserver-Verzeichnis anlegen',
    ForceDirectories(FServerDirectory + '\info'));
  AssertTrue('Zweitserver-Verzeichnis anlegen',
    ForceDirectories(FBServerDirectory + '\info'));
  ServerPath := FServerDirectory;
  BServerPath := FBServerDirectory;
  BServerDa := False;
  Sektor := 7;
  Schiff.Nr := 42;
  Schiff.Captain := 'Ada';
  Schiff.Typ := 'Explorer';
  Schiff.Guthaben := 1500;
  Schiff.Legal := 12;
  Schiff.LadLegal := 'Ja';
  Schiff.Illegal := 34;
  Schiff.LadIlleg := 'Nein';
end;

procedure TDatscTest.RemoveTree(const Dir: string);
var
  SR: TSearchRec;
  P: string;
begin
  if FindFirst(Dir + '\*', faAnyFile, SR) = 0 then
  try
    repeat
      if (SR.Name = '.') or (SR.Name = '..') then Continue;
      P := Dir + '\' + SR.Name;
      if (SR.Attr and faDirectory) <> 0 then RemoveTree(P)
      else DeleteFile(P);
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
  RemoveDir(Dir);
end;

procedure TDatscTest.TearDown;
begin
  Schiff := FPreviousSchiff;
  ServerPath := FPreviousServerPath;
  BServerPath := FPreviousBServerPath;
  BServerDa := FPreviousBServerDa;
  Sektor := FPreviousSektor;
  try
    if DirectoryExists(FTestDirectory) then
      RemoveTree(FTestDirectory);
  finally
    inherited TearDown;
  end;
end;

function TDatscTest.ReadText(const Name: string): string;
var
  L: TStringList;
begin
  L := TStringList.Create;
  try
    L.LoadFromFile(Name);
    Result := L.Text;
  finally
    L.Free;
  end;
end;

procedure TDatscTest.PutText(const Name, Value: string);
var
  L: TStringList;
begin
  L := TStringList.Create;
  try
    L.Text := Value;
    L.SaveToFile(Name);
  finally
    L.Free;
  end;
end;

function TDatscTest.ExpectedData: string;
begin
  Result := 'Captain' + LineEnding + 'Ada' + LineEnding +
    'Raumschiff' + LineEnding + 'Explorer' + LineEnding +
    'Guthaben' + LineEnding + '1500' + LineEnding +
    'Legaler Auftrag' + LineEnding + '12' + LineEnding +
    'Geladen?' + LineEnding + 'Ja' + LineEnding +
    'Illegaler Auftrag' + LineEnding + '34' + LineEnding +
    'Geladen?' + LineEnding + 'Nein' + LineEnding;
end;

procedure TDatscTest.TestErstelltDatendatei;
begin
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FServerDirectory + '\Dat_42.txt'));
end;

procedure TDatscTest.TestUeberschreibtDatendatei;
begin
  PutText(FServerDirectory + '\Dat_42.txt', 'Alter Inhalt');
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FServerDirectory + '\Dat_42.txt'));
end;

procedure TDatscTest.TestErstelltLogdatei;
begin
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertEquals('Inhalt der neuen Logdatei', '----------------------' + LineEnding + ExpectedData,
    ReadText(FServerDirectory + '\Log_42.txt'));
end;

procedure TDatscTest.TestErweitertLogdatei;
begin
  PutText(FServerDirectory + '\Log_42.txt', 'Alt');
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertEquals('Inhalt der erweiterten Logdatei', 'Alt' + LineEnding + '----- Sektor:7 ------' +
    LineEnding + ExpectedData, ReadText(FServerDirectory + '\Log_42.txt'));
end;

procedure TDatscTest.TestSchreibtDateienAufBeideServer;
begin
  BServerDa := True;
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FServerDirectory + '\info\Dat_42.txt'));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FBServerDirectory + '\info\Dat_42.txt'));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FBServerDirectory + '\Dat_42.txt'));
  AssertEquals('Inhalt der neuen Logdatei', '----------------------' + LineEnding + ExpectedData,
    ReadText(FBServerDirectory + '\Log_42.txt'));
end;

procedure TDatscTest.TestFehlenderHauptserver;
begin
  ServerPath := FServerDirectory + '\missing';
  AssertEquals('Fehlercode bei Schreibfehler', $ff, Integer(datsc));
  AssertFalse('Datei darf nicht existieren', FileExists(ServerPath + '\Log_42.txt'));
end;

procedure TDatscTest.TestLogdateiNichtBeschreibbar;
begin
  AssertTrue(CreateDir(FServerDirectory + '\Log_42.txt'));
  AssertEquals('Fehlercode bei Schreibfehler', $ff, Integer(datsc));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FServerDirectory + '\Dat_42.txt'));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FServerDirectory + '\info\Dat_42.txt'));
end;

procedure TDatscTest.TestFehlendesInfoVerzeichnis;
begin
  AssertTrue(RemoveDir(FServerDirectory + '\info'));
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertFalse('Datei darf nicht existieren', FileExists(FServerDirectory + '\info\Dat_42.txt'));
end;

procedure TDatscTest.TestDeaktivierterZweitserver;
begin
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertFalse('Datei darf nicht existieren', FileExists(FBServerDirectory + '\Dat_42.txt'));
  AssertFalse('Datei darf nicht existieren', FileExists(FBServerDirectory + '\Log_42.txt'));
  AssertFalse('Datei darf nicht existieren', FileExists(FBServerDirectory + '\info\Dat_42.txt'));
end;

procedure TDatscTest.TestFehlenderZweitserver;
begin
  BServerDa := True;
  BServerPath := FBServerDirectory + '\missing';
  AssertEquals('Rueckgabewert bei erfolgreicher Speicherung', 1, Integer(datsc));
  AssertEquals('Inhalt der Datendatei', ExpectedData,
    ReadText(FServerDirectory + '\Dat_42.txt'));
  AssertFalse('Datei darf nicht existieren', FileExists(BServerPath + '\Dat_42.txt'));
end;

initialization
  RegisterTest(TDatscTest);

end.
