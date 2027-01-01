unit TestIniLesen;

{$mode objfpc}{$H+}

interface

uses
  fpcunit;

type
  TTestIniLesen = class(TTestCase)
  private
    FTestverzeichnis: string;
    FAlterProgrammPath, FAlterDiskPath, FAlterServerPath, FAlterBServerPath: string;
    FAlterSektor, FAlterIniSektor: Byte;
    FAlterBServerDa: Boolean;
    procedure SchreibeIni(const Zeilen: array of string);
    procedure PruefeStandardwerte;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestVollstaendigeKonfiguration;
    procedure TestFehlendeDatei;
    procedure TestLeereDatei;
    procedure TestNurSektor;
    procedure TestSektorNull;
    procedure TestMaximalerByteWert;
    procedure TestUngueltigeSektornummer;
    procedure TestKleingeschriebenerSektor;
    procedure TestFalscheDiskUeberschrift;
    procedure TestFalscheServerUeberschrift;
    procedure TestLeererBServerPfad;
    procedure TestErneutesLesenOhneBServer;
  end;

implementation

uses
  Classes, SysUtils, testregistry, clientunit;

const
  TestDisk = 'b:\';
  TestServer = 'C:\Server';
  TestBServer = 'D:\Backup';

procedure TTestIniLesen.SetUp;
var
  Guid: TGUID;
begin
  inherited SetUp;
  FAlterProgrammPath := ProgrammPath;
  FAlterDiskPath := DiskPath;
  FAlterServerPath := ServerPath;
  FAlterBServerPath := BServerPath;
  FAlterSektor := Sektor;
  FAlterIniSektor := IniSektor;
  FAlterBServerDa := BServerDa;

  AssertEquals('GUID erstellen', 0, CreateGUID(Guid));
  FTestverzeichnis := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'IniLesen_' + GUIDToString(Guid);
  AssertTrue('Testverzeichnis anlegen', CreateDir(FTestverzeichnis));
  ProgrammPath := IncludeTrailingPathDelimiter(FTestverzeichnis);
  DiskPath := 'alte Disk';
  ServerPath := 'alter Server';
  BServerPath := 'alter BServer';
  Sektor := 5;
  IniSektor := 5;
  BServerDa := True;
end;

procedure TTestIniLesen.TearDown;
var
  Dateiname: string;
begin
  Dateiname := FTestverzeichnis + DirectorySeparator + 'space.ini';
  ProgrammPath := FAlterProgrammPath;
  DiskPath := FAlterDiskPath;
  ServerPath := FAlterServerPath;
  BServerPath := FAlterBServerPath;
  Sektor := FAlterSektor;
  IniSektor := FAlterIniSektor;
  BServerDa := FAlterBServerDa;
  try
    if FileExists(Dateiname) then
      AssertTrue('space.ini entfernen', DeleteFile(Dateiname));
    AssertTrue('Testverzeichnis entfernen', RemoveDir(FTestverzeichnis));
  finally
    inherited TearDown;
  end;
end;

procedure TTestIniLesen.SchreibeIni(const Zeilen: array of string);
var
  Datei: TStringList;
  Zeile: string;
begin
  Datei := TStringList.Create;
  try
    for Zeile in Zeilen do
      Datei.Add(Zeile);
    Datei.SaveToFile(ProgrammPath + 'space.ini');
  finally
    Datei.Free;
  end;
end;

procedure TTestIniLesen.PruefeStandardwerte;
begin
  AssertEquals(0, Sektor);
  AssertEquals(5, IniSektor);
  AssertEquals('a:\', DiskPath);
  AssertEquals('d:\', ServerPath);
  AssertFalse(BServerDa);
  AssertEquals('alter BServer', BServerPath);
end;

procedure TTestIniLesen.TestVollstaendigeKonfiguration;
begin
  SchreibeIni(['Sektor', '7', 'Disk', TestDisk, 'Server', 'C:\Space Server',
    'BServer', TestBServer]);
  IniLesen;

  AssertEquals(7, Sektor);
  AssertEquals(7, IniSektor);
  AssertEquals(TestDisk, DiskPath);
  AssertEquals('C:\Space Server', ServerPath);
  AssertTrue(BServerDa);
  AssertEquals(TestBServer, BServerPath);
end;

procedure TTestIniLesen.TestFehlendeDatei;
begin
  IniLesen;
  PruefeStandardwerte;
end;

procedure TTestIniLesen.TestLeereDatei;
begin
  SchreibeIni([]);
  IniLesen;
  PruefeStandardwerte;
end;

procedure TTestIniLesen.TestNurSektor;
begin
  SchreibeIni(['Sektor', '3']);
  IniLesen;

  AssertEquals(3, Sektor);
  AssertEquals(3, IniSektor);
  AssertEquals('a:\', DiskPath);
  AssertEquals('d:\', ServerPath);
  AssertFalse(BServerDa);
end;

procedure TTestIniLesen.TestSektorNull;
begin
  SchreibeIni(['Sektor', '0']);
  IniLesen;

  AssertEquals(0, Sektor);
  AssertEquals(0, IniSektor);
end;

procedure TTestIniLesen.TestMaximalerByteWert;
begin
  SchreibeIni(['Sektor', '255']);
  IniLesen;

  AssertEquals(255, Sektor);
  AssertEquals(255, IniSektor);
end;

procedure TTestIniLesen.TestUngueltigeSektornummer;
begin
  SchreibeIni(['Sektor', 'abc']);
  try
    IniLesen;
    Fail('Lesefehler bei ungueltiger Sektornummer erwartet');
  except
    on Fehler: EInOutError do
    begin
      CloseFile(einf);
      AssertEquals(106, Fehler.ErrorCode);
    end;
  end;
end;

procedure TTestIniLesen.TestKleingeschriebenerSektor;
begin
  SchreibeIni(['sektor', 'Disk', TestDisk, 'Server', TestServer]);
  IniLesen;

  AssertEquals(0, Sektor);
  AssertEquals(5, IniSektor);
  AssertEquals(TestDisk, DiskPath);
  AssertEquals(TestServer, ServerPath);
end;

procedure TTestIniLesen.TestFalscheDiskUeberschrift;
begin
  SchreibeIni(['Sektor', '2', 'Diskette', 'Server', TestServer]);
  IniLesen;

  AssertEquals('a:\', DiskPath);
  AssertEquals(TestServer, ServerPath);
end;

procedure TTestIniLesen.TestFalscheServerUeberschrift;
begin
  SchreibeIni(['Sektor', '2', 'Disk', TestDisk, 'server', 'BServer', TestBServer]);
  IniLesen;

  AssertEquals('d:\', ServerPath);
  AssertTrue(BServerDa);
  AssertEquals(TestBServer, BServerPath);
end;

procedure TTestIniLesen.TestLeererBServerPfad;
begin
  SchreibeIni(['Sektor', '1', 'Disk', TestDisk, 'Server', TestServer, 'BServer', '']);
  IniLesen;

  AssertTrue(BServerDa);
  AssertEquals('', BServerPath);
end;

procedure TTestIniLesen.TestErneutesLesenOhneBServer;
begin
  SchreibeIni(['Sektor', '6', 'Disk', TestDisk, 'Server', TestServer,
    'BServer', TestBServer]);
  IniLesen;
  AssertTrue(BServerDa);

  SchreibeIni(['Sektor', '4', 'Disk', 'c:\', 'Server', 'E:\Server']);
  IniLesen;

  AssertEquals(4, IniSektor);
  AssertEquals('E:\Server', ServerPath);
  AssertFalse(BServerDa);
  AssertEquals(TestBServer, BServerPath);
end;

initialization
  RegisterTest(TTestIniLesen);

end.
