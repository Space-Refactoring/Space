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



initialization
    RegisterTest(TUseLesenTest);
end.
