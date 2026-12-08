unit UseLesenTest;

{$mode objfpc}{$H+}

interface

uses
    Classes, fpcunit, SysUtils, testregistry, FileUtil,
    clientunit;

type 
    TUseLesenTest = class(TTestCase)

    private
        FTestDir: string;

    procedure WriteFile(const FILENAME: string; const lines: array of string);

    procedure CheckSektor(const SektorNum: integer);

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

procedure TUseLesenTest.WriteFile(const FILENAME: string; const lines: array of string);

var 
    OutFile: TextFile;
    i: Integer;

begin
    AssignFile(OutFile, IncludeTrailingPathDelimiter(FTestDir) + FILENAME);
    Rewrite(OutFile);

    try
        for i:=Low(lines) to High(lines) do
        WriteLn(OutFile, lines[i]);
    finally
        CloseFile(OutFile);
    end;
end;

procedure TUseLesenTest.CheckSektor(const SektorNum: Integer);
var
    prefix: string;
begin
    prefix := IntToStr(SektorNum);

    WriteFile(prefix + '_CA_use.txt', ['true', 'false']);
    WriteFile(prefix + '_CB_use.txt', ['false', 'true']);

    ServerPath := FTestDir;
    sektor := SektorNum;
    A_Code_vb := 2;
    B_Code_vb := 2;

    //Setting wrong value, to see if the Arrays does not get rest
    ACodeUse[1] := false;
    ACodeUse[2] := true;
    BCodeUse[1] := true;
    BCodeUse[2] := false;

    //Running Procedure
    UseLesen;

    AssertTrue('A, Sektor ' + prefix + ' Zeile 1 ist true', ACodeUse[1]);
    AssertFalse('A, Sektor ' + prefix + ' Zeile 2 ist false', ACodeUse[2]);
    AssertFalse('B, Sektor ' + prefix + ' Zeile 1 ist false', BCodeUse[1]);
    AssertTrue('B, Sektor ' + prefix + ' Zeile 2 ist true', BCodeUse[2]);

end;

procedure TUseLesenTest.SetUp;
begin
    inherited SetUp;

    // Alle drei Tests verwenden ein isoliertes Verzeichnis statt der echten
    // Serverdateien. Ein eventuell übrig gebliebenes Verzeichnis wird zuerst
    // entfernt, damit jeder Test mit einem sauberen Zustand beginnt.
    FTestDir := GetTempDir(false) + 'UseLesenTest';
    if DirectoryExists(FTestDir) then
        DeleteDirectory(FTestDir, true);
    ForceDirectories(FTestDir);
end;

procedure TUseLesenTest.TearDown;

begin
    // Testdateien wieder entfernen, damit spätere Testläufe nicht davon
    // abhängen, was ein vorheriger Lauf geschrieben hat.
    if DirectoryExists(FTestDir) then
        DeleteDirectory(FTestDir, true);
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
    // Eine fehlende A-Datei darf das Lesen der vorhandenen B-Datei
    // nicht verhindern. Beide A-Flags waren vorher true.
    WriteFile('5_CB_use.txt', ['true', 'false']);
    ServerPath := FTestDir;
    Sektor := 5;
    A_Code_vb := 2;
    B_Code_vb := 2;
    ACodeUse[1] := true;
    ACodeUse[2] := true;
    BCodeUse[1] := false;
    BCodeUse[2] := true;

    UseLesen;

    AssertFalse('Fehlende A-Datei: A1 wird zurueckgesetzt', ACodeUse[1]);
    AssertFalse('Fehlende A-Datei: A2 wird zurueckgesetzt', ACodeUse[2]);
    AssertTrue('Vorhandene B-Datei: B1 wird gelesen', BCodeUse[1]);
    AssertFalse('Vorhandene B-Datei: B2 wird gelesen', BCodeUse[2]);
end;

procedure TUseLesenTest.MissingBFileResetsBAndStillReadsA;
begin
    WriteFile('5_CA_use.txt', ['false', 'true']);
    ServerPath := FTestDir;
    Sektor := 5;
    A_Code_vb := 2;
    B_Code_vb := 2;
    ACodeUse[1] := true;
    ACodeUse[2] := false;
    BCodeUse[1] := true;
    BCodeUse[2] := true;

    UseLesen;

    AssertFalse('Vorhandene A-Datei: A1 wird gelesen', ACodeUse[1]);
    AssertTrue('Vorhandene A-Datei: A2 wird gelesen', ACodeUse[2]);
    AssertFalse('Fehlende B-Datei: B1 wird zurueckgesetzt', BCodeUse[1]);
    AssertFalse('Fehlende B-Datei: B2 wird zurueckgesetzt', BCodeUse[2]);
end;

procedure TUseLesenTest.ShortFilesLeaveRemainingFlagsFalse;
begin
    // Es gibt drei Codes, aber nur eine Zeile pro Datei.
    WriteFile('5_CA_use.txt', ['true']);
    WriteFile('5_CB_use.txt', ['false']);
    ServerPath := FTestDir;
    Sektor := 5;
    A_Code_vb := 3;
    B_Code_vb := 3;
    ACodeUse[1] := false;
    ACodeUse[2] := true;
    ACodeUse[3] := true;
    BCodeUse[1] := true;
    BCodeUse[2] := true;
    BCodeUse[3] := true;

    UseLesen;

    AssertTrue('A1 kommt aus der Datei', ACodeUse[1]);
    AssertFalse('A2 ohne Zeile bleibt false', ACodeUse[2]);
    AssertFalse('A3 ohne Zeile bleibt false', ACodeUse[3]);
    AssertFalse('B1 kommt aus der Datei', BCodeUse[1]);
    AssertFalse('B2 ohne Zeile bleibt false', BCodeUse[2]);
    AssertFalse('B3 ohne Zeile bleibt false', BCodeUse[3]);
end;

procedure TUseLesenTest.OnlyExactTrueMarksCodeAsUsed;
begin
    // Der Vergleich in UseLesen ist exakt und unterscheidet Grossschreibung
    // sowie Leerzeichen.
    WriteFile('5_CA_use.txt', ['true', 'TRUE', ' true', 'true ']);
    WriteFile('5_CB_use.txt', ['false', '', 'true', 'True']);
    ServerPath := FTestDir;
    Sektor := 5;
    A_Code_vb := 4;
    B_Code_vb := 4;

    UseLesen;

    AssertTrue('A1: exakt true', ACodeUse[1]);
    AssertFalse('A2: TRUE', ACodeUse[2]);
    AssertFalse('A3: fuehrendes Leerzeichen', ACodeUse[3]);
    AssertFalse('A4: folgendes Leerzeichen', ACodeUse[4]);
    AssertFalse('B1: false', BCodeUse[1]);
    AssertFalse('B2: leere Zeile', BCodeUse[2]);
    AssertTrue('B3: exakt true', BCodeUse[3]);
    AssertFalse('B4: True', BCodeUse[4]);
end;

procedure TUseLesenTest.OtherSectorDoesNotChangeFlags;
begin
    ServerPath := FTestDir;
    Sektor := 4;
    A_Code_vb := 2;
    B_Code_vb := 2;
    ACodeUse[1] := true;
    ACodeUse[2] := false;
    BCodeUse[1] := false;
    BCodeUse[2] := true;

    UseLesen;

    AssertTrue('Sektor 4: A1 bleibt true', ACodeUse[1]);
    AssertFalse('Sektor 4: A2 bleibt false', ACodeUse[2]);
    AssertFalse('Sektor 4: B1 bleibt false', BCodeUse[1]);
    AssertTrue('Sektor 4: B2 bleibt true', BCodeUse[2]);
end;

procedure TUseLesenTest.SecondCallReloadsChangedFiles;
begin
    ServerPath := FTestDir;
    Sektor := 5;
    A_Code_vb := 2;
    B_Code_vb := 2;
    WriteFile('5_CA_use.txt', ['true', 'false']);
    WriteFile('5_CB_use.txt', ['false', 'true']);
    UseLesen;
    AssertTrue('Erster Aufruf: A1', ACodeUse[1]);
    AssertTrue('Erster Aufruf: B2', BCodeUse[2]);

    // Dieselben Dateien mit vertauschten Werten ueberschreiben.
    WriteFile('5_CA_use.txt', ['false', 'true']);
    WriteFile('5_CB_use.txt', ['true', 'false']);
    UseLesen;

    AssertFalse('Zweiter Aufruf: A1', ACodeUse[1]);
    AssertTrue('Zweiter Aufruf: A2', ACodeUse[2]);
    AssertTrue('Zweiter Aufruf: B1', BCodeUse[1]);
    AssertFalse('Zweiter Aufruf: B2', BCodeUse[2]);
end;



initialization
    RegisterTest(TUseLesenTest);
end.
