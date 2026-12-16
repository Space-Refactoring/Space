unit TestBUseSchreiben;

{$mode objfpc}{$H+}

interface

uses
  fpcunit;

type
  TBCodeUseArray = array[1..500] of Boolean;

  TTestBUseSchreiben = class(TTestCase)
  private
    FTempDir: string;
    FServerPath: string;
    FBServerPath: string;
    FBServerDa: Boolean;
    FSektor: Byte;
    FBCodeVb: Integer;
    FBCodeUse: TBCodeUseArray;
    procedure Ausfuehren(const AServerPath: string);
    function DateiPfad(const ABasisPfad: string; ASektor: Byte): string;
    procedure PruefeDateiInhalt(const ADateipfad: string;
      const AErwartet: array of string);
    procedure PruefeKeineDateienErzeugt;
    procedure VerzeichnisSicherstellen(const APfad: string);
    procedure DateiLoeschen(const APfad: string);
    procedure VerzeichnisEntfernen(const APfad: string);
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

uses
  Classes, testregistry, Windows, clientunit;

const
  FlagTrue = 'true';
  FlagFalse = 'false';
  PfadTrenner = '\';
  MinIllegalerSektor = 5;
  MaxIllegalerSektor = 7;

function ZahlZuText(AZahl: Integer): string;
begin
  Result := '';
  Str(AZahl, Result);
end;

function PfadVerbinden(const ABasis, AKind: string): string;
begin
  if (Length(ABasis) > 0) and (ABasis[Length(ABasis)] = PfadTrenner) then
    Result := ABasis + AKind
  else
    Result := ABasis + PfadTrenner + AKind;
end;

function TempBasisVerzeichnis: string;
var
  Laenge: LongWord;
begin
  Result := '';
  SetLength(Result, MAX_PATH);
  Laenge := GetTempPath(MAX_PATH, PChar(Result));
  if (Laenge > 0) and (Laenge <= MAX_PATH) then
    SetLength(Result, Laenge)
  else
  begin
    Result := '';
    GetDir(0, Result);
  end;
end;

function DateiExistiert(const APfad: string): Boolean;
var
  Datei: file;
begin
  {$I-}
  AssignFile(Datei, APfad);
  Reset(Datei, 1);
  {$I+}
  Result := IOResult = 0;
  if Result then
    CloseFile(Datei);
end;

function VerzeichnisExistiert(const APfad: string): Boolean;
var
  VorherigesVerzeichnis: string;
begin
  VorherigesVerzeichnis := '';
  GetDir(0, VorherigesVerzeichnis);
  {$I-}
  ChDir(APfad);
  {$I+}
  Result := IOResult = 0;
  if Result then
    ChDir(VorherigesVerzeichnis);
end;

procedure TTestBUseSchreiben.VerzeichnisSicherstellen(const APfad: string);
begin
  if not VerzeichnisExistiert(APfad) then
  begin
    {$I-}
    MkDir(APfad);
    {$I+}
    AssertEquals('Verzeichnis anlegen: ' + APfad, 0, IOResult);
  end;
end;

procedure TTestBUseSchreiben.DateiLoeschen(const APfad: string);
var
  Datei: file;
begin
  if DateiExistiert(APfad) then
  begin
    {$I-}
    AssignFile(Datei, APfad);
    Erase(Datei);
    {$I+}
    AssertEquals('Datei loeschen: ' + APfad, 0, IOResult);
  end;
end;

procedure TTestBUseSchreiben.VerzeichnisEntfernen(const APfad: string);
begin
  if VerzeichnisExistiert(APfad) then
  begin
    {$I-}
    RmDir(APfad);
    {$I+}
    AssertEquals('Verzeichnis entfernen: ' + APfad, 0, IOResult);
  end;
end;

procedure TTestBUseSchreiben.SetUp;
begin
  inherited SetUp;
  FTempDir := PfadVerbinden(TempBasisVerzeichnis,
    'tmp_test_buseschreiben_' + ZahlZuText(Integer(GetCurrentProcessId)));
  FServerPath := PfadVerbinden(FTempDir, 'server');
  FBServerPath := PfadVerbinden(FTempDir, 'bserver');

  VerzeichnisSicherstellen(FTempDir);
  VerzeichnisSicherstellen(FServerPath);
  VerzeichnisSicherstellen(FBServerPath);
  LoescheBekannteDateien(FServerPath);
  LoescheBekannteDateien(FBServerPath);

  FBServerDa := False;
  FSektor := MinIllegalerSektor;
  FBCodeVb := 0;
  FillChar(FBCodeUse, SizeOf(FBCodeUse), 0);
end;

procedure TTestBUseSchreiben.LoescheBekannteDateien(const ABasisPfad: string);
var
  SektorNr: Byte;
begin
  for SektorNr := MinIllegalerSektor to MaxIllegalerSektor do
    DateiLoeschen(DateiPfad(ABasisPfad, SektorNr));
end;

procedure TTestBUseSchreiben.TearDown;
begin
  LoescheBekannteDateien(FServerPath);
  LoescheBekannteDateien(FBServerPath);
  VerzeichnisEntfernen(FServerPath);
  VerzeichnisEntfernen(FBServerPath);
  VerzeichnisEntfernen(FTempDir);
  inherited TearDown;
end;

procedure TTestBUseSchreiben.Ausfuehren(const AServerPath: string);
var
  AlterServerPath: string;
  AlterBServerPath: string;
  AlterBServerDa: Boolean;
  AlterSektor: Byte;
  AlterBCodeVb: Integer;
  AlterBCodeUse: TBCodeUseArray;
  CodeIndex: Integer;
begin
  AlterServerPath := clientunit.ServerPath;
  AlterBServerPath := clientunit.BServerPath;
  AlterBServerDa := clientunit.BServerDa;
  AlterSektor := clientunit.Sektor;
  AlterBCodeVb := clientunit.B_Code_vb;
  AlterBCodeUse := Default(TBCodeUseArray);
  for CodeIndex := Low(clientunit.BCodeUse) to High(clientunit.BCodeUse) do
    AlterBCodeUse[CodeIndex] := clientunit.BCodeUse[CodeIndex];
  try
    clientunit.ServerPath := AServerPath;
    clientunit.BServerPath := FBServerPath;
    clientunit.BServerDa := FBServerDa;
    clientunit.Sektor := FSektor;
    clientunit.B_Code_vb := FBCodeVb;
    for CodeIndex := Low(clientunit.BCodeUse) to High(clientunit.BCodeUse) do
      clientunit.BCodeUse[CodeIndex] := FBCodeUse[CodeIndex];

    clientunit.BUseSchreiben;
  finally
    clientunit.ServerPath := AlterServerPath;
    clientunit.BServerPath := AlterBServerPath;
    clientunit.BServerDa := AlterBServerDa;
    clientunit.Sektor := AlterSektor;
    clientunit.B_Code_vb := AlterBCodeVb;
    for CodeIndex := Low(clientunit.BCodeUse) to High(clientunit.BCodeUse) do
      clientunit.BCodeUse[CodeIndex] := AlterBCodeUse[CodeIndex];
  end;
end;

function TTestBUseSchreiben.DateiPfad(const ABasisPfad: string;
  ASektor: Byte): string;
begin
  Result := PfadVerbinden(ABasisPfad, ZahlZuText(ASektor) + '_CB_use.txt');
end;

procedure TTestBUseSchreiben.PruefeDateiInhalt(const ADateipfad: string;
  const AErwartet: array of string);
var
  Inhalt: TStringList;
  ZeilenIndex: Integer;
begin
  AssertTrue('Datei muss existieren: ' + ADateipfad, DateiExistiert(ADateipfad));
  Inhalt := TStringList.Create;
  try
    Inhalt.LoadFromFile(ADateipfad);
    AssertEquals('Zeilenanzahl in ' + ADateipfad, Length(AErwartet), Inhalt.Count);
    for ZeilenIndex := Low(AErwartet) to High(AErwartet) do
      AssertEquals('Zeile ' + ZahlZuText(ZeilenIndex), AErwartet[ZeilenIndex],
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
    AssertFalse(DateiExistiert(DateiPfad(FServerPath, SektorNr)));
    AssertFalse(DateiExistiert(DateiPfad(FBServerPath, SektorNr)));
  end;
end;

procedure TTestBUseSchreiben.TestSchreibtSektor5DateiMitGemischtenFlags;
begin
  FSektor := 5;
  FBCodeVb := 3;
  FBCodeUse[1] := True;
  FBCodeUse[2] := False;
  FBCodeUse[3] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagTrue, FlagFalse, FlagTrue]);
  AssertFalse('Keine Sektor-6-Datei', DateiExistiert(DateiPfad(FServerPath, 6)));
  AssertFalse('Keine Sektor-7-Datei', DateiExistiert(DateiPfad(FServerPath, 7)));
  AssertFalse('Keine BServer-Datei', DateiExistiert(DateiPfad(FBServerPath, 5)));
end;

procedure TTestBUseSchreiben.TestSchreibtSektor6Datei;
begin
  FSektor := 6;
  FBCodeVb := 2;
  FBCodeUse[1] := False;
  FBCodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 6), [FlagFalse, FlagTrue]);
  AssertFalse('Sektor 6 darf keine Sektor-5-Datei anlegen',
    DateiExistiert(DateiPfad(FServerPath, 5)));
end;

procedure TTestBUseSchreiben.TestSchreibtSektor7Datei;
begin
  FSektor := 7;
  FBCodeVb := 2;
  FBCodeUse[1] := True;
  FBCodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 7), [FlagTrue, FlagTrue]);
  AssertFalse('Sektor 7 darf keine Sektor-5-Datei anlegen',
    DateiExistiert(DateiPfad(FServerPath, 5)));
end;

procedure TTestBUseSchreiben.TestIgnoriertSektorKleiner5;
begin
  FSektor := 4;
  FBServerDa := True;
  FBCodeVb := 2;
  FBCodeUse[1] := True;
  FBCodeUse[2] := False;

  Ausfuehren(FServerPath);

  PruefeKeineDateienErzeugt;
end;

procedure TTestBUseSchreiben.TestIgnoriertSektorGroesser7;
begin
  FSektor := 8;
  FBServerDa := True;
  FBCodeVb := 2;
  FBCodeUse[1] := True;
  FBCodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeKeineDateienErzeugt;
end;

procedure TTestBUseSchreiben.TestSchreibtLeereDateiBeiAnzahlNull;
begin
  FSektor := 5;
  FBCodeVb := 0;
  FBCodeUse[1] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), []);
end;

procedure TTestBUseSchreiben.TestSchreibtNurBisZurAngegebenenAnzahl;
begin
  FSektor := 5;
  FBCodeVb := 2;
  FBCodeUse[1] := True;
  FBCodeUse[2] := False;
  FBCodeUse[3] := True;
  FBCodeUse[4] := True;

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

  FSektor := 5;
  FBCodeVb := 1;
  FBCodeUse[1] := False;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagFalse]);
end;

procedure TTestBUseSchreiben.TestSchreibtAuchAufBServerWennAktiviert;
begin
  FSektor := 6;
  FBServerDa := True;
  FBCodeVb := 3;
  FBCodeUse[1] := False;
  FBCodeUse[2] := True;
  FBCodeUse[3] := False;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 6), [FlagFalse, FlagTrue, FlagFalse]);
  PruefeDateiInhalt(DateiPfad(FBServerPath, 6), [FlagFalse, FlagTrue, FlagFalse]);
end;

procedure TTestBUseSchreiben.TestUngueltigerServerPfadWirftKeinenFehlerUndSchreibtBServer;
var
  UngueltigerPfad: string;
begin
  UngueltigerPfad := PfadVerbinden(FTempDir, 'nicht_vorhanden');
  FSektor := 5;
  FBServerDa := True;
  FBCodeVb := 2;
  FBCodeUse[1] := True;
  FBCodeUse[2] := False;

  Ausfuehren(UngueltigerPfad);

  AssertFalse(DateiExistiert(DateiPfad(UngueltigerPfad, 5)));
  PruefeDateiInhalt(DateiPfad(FBServerPath, 5), [FlagTrue, FlagFalse]);
end;

initialization
  RegisterTest(TTestBUseSchreiben);

end.
