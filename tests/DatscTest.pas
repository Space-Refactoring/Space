unit DatscTest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, fpcunit, testregistry, clientunit;

type
  TDatscTest = class(TTestCase)
  private
    FRoot, FPrimary, FSecondary: string;
    function DataText: string;
    function ReadText(const AFile: string): string;
    procedure WriteText(const AFile, AText: string);
    function PrimaryFile(const AName: string): string;
    function SecondaryFile(const AName: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure WritesShipDataToPrimaryFile;
    procedure WritesSameDataToPrimaryInfoFile;
    procedure CreatesLogWithInitialSeparator;
    procedure AppendsSectorEntryToExistingLog;
    procedure OverwritesExistingDataFile;
    procedure ReturnsErrorWhenPrimaryDirectoryIsMissing;
    procedure ReturnsSuccessWhenInfoDirectoryIsMissing;
    procedure DoesNotWriteSecondaryWhenDisabled;
    procedure WritesDataAndInfoToSecondaryWhenEnabled;
    procedure SecondaryFailureDoesNotChangeReturnValue;
  end;

implementation

function TDatscTest.PrimaryFile(const AName: string): string;
begin
  Result := FPrimary + '\' + AName;
end;

function TDatscTest.SecondaryFile(const AName: string): string;
begin
  Result := FSecondary + '\' + AName;
end;

function TDatscTest.DataText: string;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    // Genau die Reihenfolge der 14 Zeilen, die datsc derzeit schreibt.
    Lines.Add('Captain');
    Lines.Add('Ada');
    Lines.Add('Raumschiff');
    Lines.Add('Frachter');
    Lines.Add('Guthaben');
    Lines.Add('1234');
    Lines.Add('Legaler Auftrag');
    Lines.Add('17');
    Lines.Add('Geladen?');
    Lines.Add('ja');
    Lines.Add('Illegaler Auftrag');
    Lines.Add('29');
    Lines.Add('Geladen?');
    Lines.Add('nein');
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

function TDatscTest.ReadText(const AFile: string): string;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(AFile);
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure TDatscTest.WriteText(const AFile, AText: string);
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := AText;
    Lines.SaveToFile(AFile);
  finally
    Lines.Free;
  end;
end;

procedure TDatscTest.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(GetTempDir(False)) + 'DatscTest';
  if DirectoryExists(FRoot) then DeleteDirectory(FRoot, True);
  FPrimary := FRoot + '\primary';
  FSecondary := FRoot + '\secondary';
  ForceDirectories(FPrimary + '\info');
  ForceDirectories(FSecondary + '\info');
  ServerPath := FPrimary;
  BServerPath := FSecondary;
  BServerDa := False;
  Sektor := 5;
  Schiff.Nr := 42;
  Schiff.Captain := 'Ada';
  Schiff.Typ := 'Frachter';
  Schiff.Guthaben := 1234;
  Schiff.Legal := 17;
  Schiff.LadLegal := 'ja';
  Schiff.Illegal := 29;
  Schiff.LadIlleg := 'nein';
end;

procedure TDatscTest.TearDown;
begin
  if DirectoryExists(FRoot) then DeleteDirectory(FRoot, True);
  inherited TearDown;
end;

procedure TDatscTest.WritesShipDataToPrimaryFile;
begin
  AssertEquals('Rueckgabewert', 1, Integer(datsc));
  AssertEquals('Dat-Datei', DataText, ReadText(PrimaryFile('Dat_42.txt')));
end;

procedure TDatscTest.WritesSameDataToPrimaryInfoFile;
begin
  AssertEquals('Rueckgabewert', 1, Integer(datsc));
  AssertEquals('Info-Datei', DataText, ReadText(PrimaryFile('info\Dat_42.txt')));
end;

procedure TDatscTest.CreatesLogWithInitialSeparator;
begin
  AssertEquals('Rueckgabewert', 1, Integer(datsc));
  AssertEquals('Neues Log', '----------------------' + LineEnding + DataText,
    ReadText(PrimaryFile('Log_42.txt')));
end;

procedure TDatscTest.AppendsSectorEntryToExistingLog;
begin
  WriteText(PrimaryFile('Log_42.txt'), 'alter Eintrag' + LineEnding);
  AssertEquals('Rueckgabewert', 1, Integer(datsc));
  AssertEquals('Bestehendes Log bleibt erhalten',
    'alter Eintrag' + LineEnding + '----- Sektor:5 ------' + LineEnding + DataText,
    ReadText(PrimaryFile('Log_42.txt')));
end;

procedure TDatscTest.OverwritesExistingDataFile;
begin
  WriteText(PrimaryFile('Dat_42.txt'), 'veraltete Daten' + LineEnding);
  AssertEquals('Rueckgabewert', 1, Integer(datsc));
  AssertEquals('Dat-Datei wird ersetzt', DataText, ReadText(PrimaryFile('Dat_42.txt')));
end;

procedure TDatscTest.ReturnsErrorWhenPrimaryDirectoryIsMissing;
begin
  // Das erste rewrite scheitert; der zweite Server ist abgeschaltet.
  ServerPath := FRoot + '\missing';
  AssertEquals('Fehlercode', 255, Integer(datsc));
  AssertFalse('Keine Dat-Datei', FileExists(ServerPath + '\Dat_42.txt'));
end;

procedure TDatscTest.ReturnsSuccessWhenInfoDirectoryIsMissing;
begin
  DeleteDirectory(FPrimary + '\info', False);
  AssertEquals('Fehlende Info-Datei aendert den Rueckgabewert nicht', 1, Integer(datsc));
  AssertTrue('Dat-Datei wurde geschrieben', FileExists(PrimaryFile('Dat_42.txt')));
  AssertFalse('Info-Datei fehlt', FileExists(PrimaryFile('info\Dat_42.txt')));
end;

procedure TDatscTest.DoesNotWriteSecondaryWhenDisabled;
begin
  AssertEquals('Rueckgabewert', 1, Integer(datsc));
  AssertFalse('Kein zweiter Datensatz', FileExists(SecondaryFile('Dat_42.txt')));
  AssertFalse('Kein zweites Log', FileExists(SecondaryFile('Log_42.txt')));
  AssertFalse('Keine zweite Info', FileExists(SecondaryFile('info\Dat_42.txt')));
end;

procedure TDatscTest.WritesDataAndInfoToSecondaryWhenEnabled;
begin
  BServerDa := True;
  AssertEquals('Rueckgabewert', 1, Integer(datsc));
  AssertEquals('Zweiter Datensatz', DataText, ReadText(SecondaryFile('Dat_42.txt')));
  AssertEquals('Zweite Info', DataText, ReadText(SecondaryFile('info\Dat_42.txt')));
  AssertEquals('Zweites neues Log', '----------------------' + LineEnding + DataText,
    ReadText(SecondaryFile('Log_42.txt')));
end;

procedure TDatscTest.SecondaryFailureDoesNotChangeReturnValue;
begin
  BServerDa := True;
  BServerPath := FRoot + '\missing';
  AssertEquals('Fehler des zweiten Servers bleibt im Ergebnis unsichtbar',
    1, Integer(datsc));
  AssertTrue('Erster Server schreibt trotzdem', FileExists(PrimaryFile('Dat_42.txt')));
  AssertFalse('Zweiter Server schreibt keine Datei',
    FileExists(BServerPath + '\Dat_42.txt'));
end;

initialization
  RegisterTest(TDatscTest);

end.
