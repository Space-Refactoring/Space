unit TestBUseSchreiben;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, Unit1;

type
  TTestBUseSchreiben = class(TTestCase)
  private
    FTempDir: string;
    FServerPath: string;
    FBServerPath: string;
    FConfig: TBUseTestConfig;
    procedure Ausfuehren(const AServerPath: string);
    function DateiPfad(const ABasisPfad: string; ASektor: Byte): string;
    procedure PruefeDateiInhalt(const ADateipfad: string;
      const AErwartet: array of string);
    procedure PruefeKeineDateienErzeugt;
    procedure LoescheBekannteDateien(const ABasisPfad: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestSchreibtSektor5DateiMitGemischtenFlags;
    procedure TestSchreibtSektor6Datei;
    procedure TestSchreibtSektor7Datei;
    procedure TestIgnoriertSektorKleiner5;
    procedure TestIgnoriertSektorGroesser7;
    procedure TestSchreibtLeereDateiBeiAnzahlNull;
    procedure TestSchreibtNurBisZurAngegebenenAnzahl;
    procedure TestUeberschreibtBestehendeDatei;
    procedure TestSchreibtAuchAufBServerWennAktiviert;
    procedure TestUngueltigerServerPfadWirftKeinenFehlerUndSchreibtBServer;
  end;

implementation

const
  FlagTrue = 'true';
  FlagFalse = 'false';
  MinIllegalerSektor = 5;
  MaxIllegalerSektor = 7;

procedure TTestBUseSchreiben.SetUp;
begin
  inherited SetUp;
  FTempDir := GetTempFileName;
  AssertTrue('Temporaerer Name ist vorhanden', FTempDir <> '');
  if FileExists(FTempDir) then
    AssertTrue('Temporaere Datei entfernen', DeleteFile(FTempDir));
  AssertTrue('Testverzeichnis anlegen', ForceDirectories(FTempDir));

  FServerPath := FTempDir + DirectorySeparator + 'server';
  FBServerPath := FTempDir + DirectorySeparator + 'bserver';
  AssertTrue('Serververzeichnis anlegen', ForceDirectories(FServerPath));
  AssertTrue('BSerververzeichnis anlegen', ForceDirectories(FBServerPath));

  FillChar(FConfig, SizeOf(FConfig), 0);
  FConfig.ServerPath := FServerPath;
  FConfig.BServerPath := FBServerPath;
  FConfig.BServerDa := False;
  FConfig.Sektor := MinIllegalerSektor;
  FConfig.BCodeVb := 0;
end;

procedure TTestBUseSchreiben.LoescheBekannteDateien(const ABasisPfad: string);
var
  SektorNr: Byte;
  Pfad: string;
begin
  for SektorNr := MinIllegalerSektor to MaxIllegalerSektor do
  begin
    Pfad := DateiPfad(ABasisPfad, SektorNr);
    if FileExists(Pfad) then
      AssertTrue('Testdatei entfernen', DeleteFile(Pfad));
  end;
end;

procedure TTestBUseSchreiben.TearDown;
begin
  LoescheBekannteDateien(FServerPath);
  LoescheBekannteDateien(FBServerPath);
  if DirectoryExists(FServerPath) then
    AssertTrue('Serververzeichnis entfernen', RemoveDir(FServerPath));
  if DirectoryExists(FBServerPath) then
    AssertTrue('BSerververzeichnis entfernen', RemoveDir(FBServerPath));
  if DirectoryExists(FTempDir) then
    AssertTrue('Testverzeichnis entfernen', RemoveDir(FTempDir));
  inherited TearDown;
end;

procedure TTestBUseSchreiben.Ausfuehren(const AServerPath: string);
begin
  FConfig.ServerPath := AServerPath;
  Unit1.BUseSchreibenFuerTest(FConfig);
end;

function TTestBUseSchreiben.DateiPfad(const ABasisPfad: string;
  ASektor: Byte): string;
begin
  Result := ABasisPfad + '\' + IntToStr(ASektor) + '_CB_use.txt';
end;

procedure TTestBUseSchreiben.PruefeDateiInhalt(const ADateipfad: string;
  const AErwartet: array of string);
var
  Inhalt: TStringList;
  ZeilenIndex: Integer;
begin
  AssertTrue('Datei muss existieren: ' + ADateipfad, FileExists(ADateipfad));
  Inhalt := TStringList.Create;
  try
    Inhalt.LoadFromFile(ADateipfad);
    AssertEquals('Zeilenanzahl in ' + ADateipfad, Length(AErwartet), Inhalt.Count);
    for ZeilenIndex := Low(AErwartet) to High(AErwartet) do
      AssertEquals('Zeile ' + IntToStr(ZeilenIndex), AErwartet[ZeilenIndex],
        Inhalt[ZeilenIndex]);
  finally
    Inhalt.Free;
  end;
end;

procedure TTestBUseSchreiben.PruefeKeineDateienErzeugt;
var
  SektorNr: Byte;
begin
  for SektorNr := MinIllegalerSektor to MaxIllegalerSektor do
  begin
    AssertFalse(FileExists(DateiPfad(FServerPath, SektorNr)));
    AssertFalse(FileExists(DateiPfad(FBServerPath, SektorNr)));
  end;
end;

procedure TTestBUseSchreiben.TestSchreibtSektor5DateiMitGemischtenFlags;
begin
  FConfig.Sektor := 5;
  FConfig.BCodeVb := 3;
  FConfig.BCodeUse[1] := True;
  FConfig.BCodeUse[2] := False;
  FConfig.BCodeUse[3] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagTrue, FlagFalse, FlagTrue]);
  AssertFalse('Keine Sektor-6-Datei', FileExists(DateiPfad(FServerPath, 6)));
  AssertFalse('Keine Sektor-7-Datei', FileExists(DateiPfad(FServerPath, 7)));
  AssertFalse('Keine BServer-Datei', FileExists(DateiPfad(FBServerPath, 5)));
end;

procedure TTestBUseSchreiben.TestSchreibtSektor6Datei;
begin
  FConfig.Sektor := 6;
  FConfig.BCodeVb := 2;
  FConfig.BCodeUse[1] := False;
  FConfig.BCodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 6), [FlagFalse, FlagTrue]);
  AssertFalse('Sektor 6 darf keine Sektor-5-Datei anlegen',
    FileExists(DateiPfad(FServerPath, 5)));
end;

procedure TTestBUseSchreiben.TestSchreibtSektor7Datei;
begin
  FConfig.Sektor := 7;
  FConfig.BCodeVb := 2;
  FConfig.BCodeUse[1] := True;
  FConfig.BCodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 7), [FlagTrue, FlagTrue]);
  AssertFalse('Sektor 7 darf keine Sektor-5-Datei anlegen',
    FileExists(DateiPfad(FServerPath, 5)));
end;

procedure TTestBUseSchreiben.TestIgnoriertSektorKleiner5;
begin
  FConfig.Sektor := 4;
  FConfig.BServerDa := True;
  FConfig.BCodeVb := 2;
  FConfig.BCodeUse[1] := True;
  FConfig.BCodeUse[2] := False;

  Ausfuehren(FServerPath);

  PruefeKeineDateienErzeugt;
end;

procedure TTestBUseSchreiben.TestIgnoriertSektorGroesser7;
begin
  FConfig.Sektor := 8;
  FConfig.BServerDa := True;
  FConfig.BCodeVb := 2;
  FConfig.BCodeUse[1] := True;
  FConfig.BCodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeKeineDateienErzeugt;
end;

procedure TTestBUseSchreiben.TestSchreibtLeereDateiBeiAnzahlNull;
begin
  FConfig.Sektor := 5;
  FConfig.BCodeVb := 0;
  FConfig.BCodeUse[1] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), []);
end;

procedure TTestBUseSchreiben.TestSchreibtNurBisZurAngegebenenAnzahl;
begin
  FConfig.Sektor := 5;
  FConfig.BCodeVb := 2;
  FConfig.BCodeUse[1] := True;
  FConfig.BCodeUse[2] := False;
  FConfig.BCodeUse[3] := True;
  FConfig.BCodeUse[4] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagTrue, FlagFalse]);
end;

procedure TTestBUseSchreiben.TestUeberschreibtBestehendeDatei;
var
  AltInhalt: TStringList;
begin
  AltInhalt := TStringList.Create;
  try
    AltInhalt.Add(FlagTrue);
    AltInhalt.Add(FlagTrue);
    AltInhalt.Add(FlagTrue);
    AltInhalt.Add(FlagTrue);
    AltInhalt.SaveToFile(DateiPfad(FServerPath, 5));
  finally
    AltInhalt.Free;
  end;

  FConfig.Sektor := 5;
  FConfig.BCodeVb := 1;
  FConfig.BCodeUse[1] := False;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagFalse]);
end;

procedure TTestBUseSchreiben.TestSchreibtAuchAufBServerWennAktiviert;
begin
  FConfig.Sektor := 6;
  FConfig.BServerDa := True;
  FConfig.BCodeVb := 3;
  FConfig.BCodeUse[1] := False;
  FConfig.BCodeUse[2] := True;
  FConfig.BCodeUse[3] := False;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 6), [FlagFalse, FlagTrue, FlagFalse]);
  PruefeDateiInhalt(DateiPfad(FBServerPath, 6), [FlagFalse, FlagTrue, FlagFalse]);
end;

procedure TTestBUseSchreiben.TestUngueltigerServerPfadWirftKeinenFehlerUndSchreibtBServer;
var
  UngueltigerPfad: string;
begin
  UngueltigerPfad := FTempDir + DirectorySeparator + 'nicht_vorhanden';
  FConfig.Sektor := 5;
  FConfig.BServerDa := True;
  FConfig.BCodeVb := 2;
  FConfig.BCodeUse[1] := True;
  FConfig.BCodeUse[2] := False;

  Ausfuehren(UngueltigerPfad);

  AssertFalse(FileExists(DateiPfad(UngueltigerPfad, 5)));
  PruefeDateiInhalt(DateiPfad(FBServerPath, 5), [FlagTrue, FlagFalse]);
end;

initialization
  RegisterTest(TTestBUseSchreiben);

end.
