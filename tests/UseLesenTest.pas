unit UseLesenTest;

{$mode objfpc}{$H+}

interface

uses
  Classes, fpcunit, SysUtils, testregistry, FileUtil;

type
  TUseLesenTest = class(TTestCase)

  private
    FTestDir: string;

    procedure WriteFile (const FILENAME: string; const Lines: array of string);

    procedure CheckSektor (const SektorNum: Integer);

  protected
    procedure SetUp; override;

    procedure TearDown; override;

  published
    procedure ReadFileForSector5;
    procedure ReadFileForSector6;
    procedure ReadFileForSector7;
    procedure MissingAFileResetsAAndStillReadsB;
    procedure MissingBFileResetsBAndStillReadsA;
    procedure ShortFilesLeaveRemainingFlagsFalse;
    procedure OnlyExactTrueMarksCodeAsUsed;
    procedure OtherSectorDoesNotChangeFlags;
    procedure SecondCallReloadsChangedFiles;
  end;

implementation

uses
  clientunit;

const
  UsedFlagText = 'true';
  UnusedFlagText = 'false';

procedure TUseLesenTest.WriteFile (const FILENAME: string; const Lines: array of string);

var
  OutFile: TextFile;
  I: Integer;

begin
  AssignFile(OutFile, IncludeTrailingPathDelimiter(FTestDir) + FILENAME);
  Rewrite(OutFile);

  try
    for I := Low(Lines) to High(Lines) do
      WriteLn(OutFile, Lines[I]);
  finally
    CloseFile(OutFile);
  end;
end;

procedure TUseLesenTest.CheckSektor (const SektorNum: Integer);
var
  Prefix: string;
begin
  Prefix := IntToStr(SektorNum);

  WriteFile(Prefix + '_CA_use.txt', [UsedFlagText, UnusedFlagText]);
  WriteFile(Prefix + '_CB_use.txt', [UnusedFlagText, UsedFlagText]);

  ServerPath := FTestDir;
  Sektor := SektorNum;
  A_Code_vb := 2;
  B_Code_vb := 2;

  //Setting wrong value, to see if the Arrays does not get rest
  ACodeUse[1] := False;
  ACodeUse[2] := True;
  BCodeUse[1] := True;
  BCodeUse[2] := False;

  //Running Procedure
  UseLesen;

  AssertTrue('A, Sektor ' + Prefix + ' Zeile 1 ist True', ACodeUse[1]);
  AssertFalse('A, Sektor ' + Prefix + ' Zeile 2 ist False', ACodeUse[2]);
  AssertFalse('B, Sektor ' + Prefix + ' Zeile 1 ist False', BCodeUse[1]);
  AssertTrue('B, Sektor ' + Prefix + ' Zeile 2 ist True', BCodeUse[2]);

end;

procedure TUseLesenTest.SetUp;
begin
  inherited SetUp;


  FTestDir := GetTempDir(False) + 'UseLesenTest';
  if DirectoryExists(FTestDir) then
    DeleteDirectory(FTestDir, True);
  ForceDirectories(FTestDir);
end;

procedure TUseLesenTest.TearDown;

begin

  if DirectoryExists(FTestDir) then
    DeleteDirectory(FTestDir, True);
  inherited TearDown;
end;

procedure TUseLesenTest.ReadFileForSector5;
begin
  CheckSektor(5);
end;

procedure TUseLesenTest.ReadFileForSector6;
begin
  CheckSektor(6);
end;

procedure TUseLesenTest.ReadFileForSector7;
begin
  CheckSektor(7);
end;

procedure TUseLesenTest.MissingAFileResetsAAndStillReadsB;
begin

  WriteFile('5_CB_use.txt', [UsedFlagText, UnusedFlagText]);
  ServerPath := FTestDir;
  Sektor := 5;
  A_Code_vb := 2;
  B_Code_vb := 2;
  ACodeUse[1] := True;
  ACodeUse[2] := True;
  BCodeUse[1] := False;
  BCodeUse[2] := True;

  UseLesen;

  AssertFalse('Fehlende A-Datei: A1 wird zurueckgesetzt', ACodeUse[1]);
  AssertFalse('Fehlende A-Datei: A2 wird zurueckgesetzt', ACodeUse[2]);
  AssertTrue('Vorhandene B-Datei: B1 wird gelesen', BCodeUse[1]);
  AssertFalse('Vorhandene B-Datei: B2 wird gelesen', BCodeUse[2]);
end;

procedure TUseLesenTest.MissingBFileResetsBAndStillReadsA;
begin
  WriteFile('5_CA_use.txt', [UnusedFlagText, UsedFlagText]);
  ServerPath := FTestDir;
  Sektor := 5;
  A_Code_vb := 2;
  B_Code_vb := 2;
  ACodeUse[1] := True;
  ACodeUse[2] := False;
  BCodeUse[1] := True;
  BCodeUse[2] := True;

  UseLesen;

  AssertFalse('Vorhandene A-Datei: A1 wird gelesen', ACodeUse[1]);
  AssertTrue('Vorhandene A-Datei: A2 wird gelesen', ACodeUse[2]);
  AssertFalse('Fehlende B-Datei: B1 wird zurueckgesetzt', BCodeUse[1]);
  AssertFalse('Fehlende B-Datei: B2 wird zurueckgesetzt', BCodeUse[2]);
end;

procedure TUseLesenTest.ShortFilesLeaveRemainingFlagsFalse;
begin

  WriteFile('5_CA_use.txt', [UsedFlagText]);
  WriteFile('5_CB_use.txt', [UnusedFlagText]);
  ServerPath := FTestDir;
  Sektor := 5;
  A_Code_vb := 3;
  B_Code_vb := 3;
  ACodeUse[1] := False;
  ACodeUse[2] := True;
  ACodeUse[3] := True;
  BCodeUse[1] := True;
  BCodeUse[2] := True;
  BCodeUse[3] := True;

  UseLesen;

  AssertTrue('A1 kommt aus der Datei', ACodeUse[1]);
  AssertFalse('A2 ohne Zeile bleibt False', ACodeUse[2]);
  AssertFalse('A3 ohne Zeile bleibt False', ACodeUse[3]);
  AssertFalse('B1 kommt aus der Datei', BCodeUse[1]);
  AssertFalse('B2 ohne Zeile bleibt False', BCodeUse[2]);
  AssertFalse('B3 ohne Zeile bleibt False', BCodeUse[3]);
end;

procedure TUseLesenTest.OnlyExactTrueMarksCodeAsUsed;
begin
  WriteFile('5_CA_use.txt', [UsedFlagText, 'True', ' ' + UsedFlagText, UsedFlagText + ' ']);
  WriteFile('5_CB_use.txt', [UnusedFlagText, '', UsedFlagText, 'True']);
  ServerPath := FTestDir;
  Sektor := 5;
  A_Code_vb := 4;
  B_Code_vb := 4;

  UseLesen;

  AssertTrue('A1: exakt ' + UsedFlagText, ACodeUse[1]);
  AssertFalse('A2: True', ACodeUse[2]);
  AssertFalse('A3: fuehrendes Leerzeichen', ACodeUse[3]);
  AssertFalse('A4: folgendes Leerzeichen', ACodeUse[4]);
  AssertFalse('B1: False', BCodeUse[1]);
  AssertFalse('B2: leere Zeile', BCodeUse[2]);
  AssertTrue('B3: exakt ' + UsedFlagText, BCodeUse[3]);
  AssertFalse('B4: True', BCodeUse[4]);
end;

procedure TUseLesenTest.OtherSectorDoesNotChangeFlags;
begin
  ServerPath := FTestDir;
  Sektor := 4;
  A_Code_vb := 2;
  B_Code_vb := 2;
  ACodeUse[1] := True;
  ACodeUse[2] := False;
  BCodeUse[1] := False;
  BCodeUse[2] := True;

  UseLesen;

  AssertTrue('Sektor 4: A1 bleibt True', ACodeUse[1]);
  AssertFalse('Sektor 4: A2 bleibt False', ACodeUse[2]);
  AssertFalse('Sektor 4: B1 bleibt False', BCodeUse[1]);
  AssertTrue('Sektor 4: B2 bleibt True', BCodeUse[2]);
end;

procedure TUseLesenTest.SecondCallReloadsChangedFiles;
begin
  ServerPath := FTestDir;
  Sektor := 5;
  A_Code_vb := 2;
  B_Code_vb := 2;
  WriteFile('5_CA_use.txt', [UsedFlagText, UnusedFlagText]);
  WriteFile('5_CB_use.txt', [UnusedFlagText, UsedFlagText]);
  UseLesen;
  AssertTrue('Erster Aufruf: A1', ACodeUse[1]);
  AssertTrue('Erster Aufruf: B2', BCodeUse[2]);

  WriteFile('5_CA_use.txt', [UnusedFlagText, UsedFlagText]);
  WriteFile('5_CB_use.txt', [UsedFlagText, UnusedFlagText]);
  UseLesen;

  AssertFalse('Zweiter Aufruf: A1', ACodeUse[1]);
  AssertTrue('Zweiter Aufruf: A2', ACodeUse[2]);
  AssertTrue('Zweiter Aufruf: B1', BCodeUse[1]);
  AssertFalse('Zweiter Aufruf: B2', BCodeUse[2]);
end;


initialization
  RegisterTest(TUseLesenTest);
end.
