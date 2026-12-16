unit TestAUseSchreiben;

{$mode objfpc}{$H+}

interface

uses
  fpcunit;

type
  TACodeUseArray = array[1..500] of Boolean;

  TTestAUseSchreiben = class(TTestCase)
  private
    FTempDir: string;
    FServerPath: string;
    FBServerPath: string;
    FBServerDa: Boolean;
    FSektor: Byte;
    FACodeVb: Integer;
    FACodeUse: TACodeUseArray;
    procedure Ausfuehren(const AServerPath: string);
    function DateiPfad(const ABasisPfad: string; ASektor: Byte): string;
    procedure PruefeDateiInhalt(const ADateipfad: string;
      const AErwartet: array of string);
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
    procedure TestOhneCodesErzeugtLeereDatei;
    procedure TestSchreibtNurKonfigurierteAnzahl;
    procedure TestSchreibtAlle500Codes;
    procedure TestUeberschreibtVorhandeneDatei;
    procedure TestLegalerSektorErhaeltVorhandeneDatei;
    procedure TestSchreibtAuchAufBServer;
    procedure TestSchreibtSektor7AufBServer;
    procedure TestIgnoriertSektorGroesser7;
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

procedure TTestAUseSchreiben.VerzeichnisSicherstellen(const APfad: string);
begin
  if not VerzeichnisExistiert(APfad) then
  begin
    {$I-}
    MkDir(APfad);
    {$I+}
    AssertEquals('Verzeichnis anlegen: ' + APfad, 0, IOResult);
  end;
end;

procedure TTestAUseSchreiben.DateiLoeschen(const APfad: string);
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

procedure TTestAUseSchreiben.VerzeichnisEntfernen(const APfad: string);
begin
  if VerzeichnisExistiert(APfad) then
  begin
    {$I-}
    RmDir(APfad);
    {$I+}
    AssertEquals('Verzeichnis entfernen: ' + APfad, 0, IOResult);
  end;
end;

procedure TTestAUseSchreiben.SetUp;
begin
  inherited SetUp;
  FTempDir := PfadVerbinden(TempBasisVerzeichnis,
    'tmp_test_auseschreiben_' + ZahlZuText(Integer(GetCurrentProcessId)));
  FServerPath := PfadVerbinden(FTempDir, 'server');
  FBServerPath := PfadVerbinden(FTempDir, 'bserver');

  VerzeichnisSicherstellen(FTempDir);
  VerzeichnisSicherstellen(FServerPath);
  VerzeichnisSicherstellen(FBServerPath);
  LoescheBekannteDateien(FServerPath);
  LoescheBekannteDateien(FBServerPath);

  FBServerDa := False;
  FSektor := MinIllegalerSektor;
  FACodeVb := 0;
  FillChar(FACodeUse, SizeOf(FACodeUse), 0);
end;

procedure TTestAUseSchreiben.LoescheBekannteDateien(const ABasisPfad: string);
var
  SektorNr: Byte;
begin
  for SektorNr := MinIllegalerSektor to MaxIllegalerSektor do
    DateiLoeschen(DateiPfad(ABasisPfad, SektorNr));
end;

procedure TTestAUseSchreiben.TearDown;
begin
  LoescheBekannteDateien(FServerPath);
  LoescheBekannteDateien(FBServerPath);
  VerzeichnisEntfernen(FServerPath);
  VerzeichnisEntfernen(FBServerPath);
  VerzeichnisEntfernen(FTempDir);
  inherited TearDown;
end;

procedure TTestAUseSchreiben.Ausfuehren(const AServerPath: string);
var
  AlterServerPath: string;
  AlterBServerPath: string;
  AlterBServerDa: Boolean;
  AlterSektor: Byte;
  AlterACodeVb: Integer;
  AlterACodeUse: TACodeUseArray;
  CodeIndex: Integer;
begin
  AlterServerPath := clientunit.ServerPath;
  AlterBServerPath := clientunit.BServerPath;
  AlterBServerDa := clientunit.BServerDa;
  AlterSektor := clientunit.Sektor;
  AlterACodeVb := clientunit.A_Code_vb;
  AlterACodeUse := Default(TACodeUseArray);
  for CodeIndex := Low(clientunit.ACodeUse) to High(clientunit.ACodeUse) do
    AlterACodeUse[CodeIndex] := clientunit.ACodeUse[CodeIndex];
  try
    clientunit.ServerPath := AServerPath;
    clientunit.BServerPath := FBServerPath;
    clientunit.BServerDa := FBServerDa;
    clientunit.Sektor := FSektor;
    clientunit.A_Code_vb := FACodeVb;
    for CodeIndex := Low(FACodeUse) to High(FACodeUse) do
      clientunit.ACodeUse[CodeIndex] := FACodeUse[CodeIndex];

    clientunit.AUseSchreiben;
  finally
    clientunit.ServerPath := AlterServerPath;
    clientunit.BServerPath := AlterBServerPath;
    clientunit.BServerDa := AlterBServerDa;
    clientunit.Sektor := AlterSektor;
    clientunit.A_Code_vb := AlterACodeVb;
    for CodeIndex := Low(clientunit.ACodeUse) to High(clientunit.ACodeUse) do
      clientunit.ACodeUse[CodeIndex] := AlterACodeUse[CodeIndex];
  end;
end;

function TTestAUseSchreiben.DateiPfad(const ABasisPfad: string;
  ASektor: Byte): string;
begin
  Result := PfadVerbinden(ABasisPfad, ZahlZuText(ASektor) + '_CA_use.txt');
end;

procedure TTestAUseSchreiben.PruefeDateiInhalt(const ADateipfad: string;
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

procedure TTestAUseSchreiben.TestSchreibtSektor5DateiMitGemischtenFlags;
begin
  FSektor := 5;
  FACodeVb := 3;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  FACodeUse[3] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagTrue, FlagFalse, FlagTrue]);
  AssertFalse('Keine Sektor-6-Datei', DateiExistiert(DateiPfad(FServerPath, 6)));
  AssertFalse('Keine Sektor-7-Datei', DateiExistiert(DateiPfad(FServerPath, 7)));
  AssertFalse('Keine BServer-Datei', DateiExistiert(DateiPfad(FBServerPath, 5)));
end;

procedure TTestAUseSchreiben.TestSchreibtSektor6Datei;
begin
  FSektor := 6;
  FACodeVb := 2;
  FACodeUse[1] := False;
  FACodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 6), [FlagFalse, FlagTrue]);
  AssertFalse('Sektor 6 darf keine Sektor-5-Datei anlegen',
    DateiExistiert(DateiPfad(FServerPath, 5)));
end;

procedure TTestAUseSchreiben.TestSchreibtSektor7Datei;
begin
  FSektor := 7;
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 7), [FlagTrue, FlagTrue]);
  AssertFalse('Sektor 7 darf keine Sektor-5-Datei anlegen',
    DateiExistiert(DateiPfad(FServerPath, 5)));
end;

procedure TTestAUseSchreiben.TestOhneCodesErzeugtLeereDatei;
begin
  FACodeVb := 0;
  FACodeUse[1] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), []);
  AssertFalse('Kein Schreiben auf deaktivierten BServer',
    DateiExistiert(DateiPfad(FBServerPath, 5)));
end;

procedure TTestAUseSchreiben.TestSchreibtNurKonfigurierteAnzahl;
begin
  FACodeVb := 2;
  FACodeUse[1] := False;
  FACodeUse[2] := True;
  FACodeUse[3] := True;
  FACodeUse[500] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagFalse, FlagTrue]);
end;

procedure TTestAUseSchreiben.TestSchreibtAlle500Codes;
var
  Erwartet: array[1..500] of string;
  Index: Integer;
begin
  FACodeVb := 500;
  for Index := 1 to FACodeVb do
  begin
    FACodeUse[Index] := Odd(Index);
    if Odd(Index) then
      Erwartet[Index] := FlagTrue
    else
      Erwartet[Index] := FlagFalse;
  end;
  FACodeUse[500] := True;
  Erwartet[500] := FlagTrue;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), Erwartet);
end;

procedure TTestAUseSchreiben.TestUeberschreibtVorhandeneDatei;
begin
  FACodeVb := 3;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  FACodeUse[3] := True;
  Ausfuehren(FServerPath);
  PruefeDateiInhalt(DateiPfad(FServerPath, 5),
    [FlagTrue, FlagFalse, FlagTrue]);

  FACodeVb := 1;
  FACodeUse[1] := False;
  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagFalse]);
end;

procedure TTestAUseSchreiben.TestLegalerSektorErhaeltVorhandeneDatei;
begin
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  Ausfuehren(FServerPath);
  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagTrue, FlagFalse]);

  FSektor := 4;
  FACodeVb := 1;
  FACodeUse[1] := False;
  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 5), [FlagTrue, FlagFalse]);
  AssertFalse('Keine Sektor-6-Datei', DateiExistiert(DateiPfad(FServerPath, 6)));
  AssertFalse('Keine Sektor-7-Datei', DateiExistiert(DateiPfad(FServerPath, 7)));
  AssertFalse('Keine BServer-Datei', DateiExistiert(DateiPfad(FBServerPath, 5)));
end;

procedure TTestAUseSchreiben.TestSchreibtAuchAufBServer;
begin
  FBServerDa := True;
  FSektor := 6;
  FACodeVb := 3;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  FACodeUse[3] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FServerPath, 6),
    [FlagTrue, FlagFalse, FlagTrue]);
  PruefeDateiInhalt(DateiPfad(FBServerPath, 6),
    [FlagTrue, FlagFalse, FlagTrue]);
  AssertFalse('Keine BServer-Datei fuer Sektor 5',
    DateiExistiert(DateiPfad(FBServerPath, 5)));
  AssertFalse('Keine BServer-Datei fuer Sektor 7',
    DateiExistiert(DateiPfad(FBServerPath, 7)));
end;

procedure TTestAUseSchreiben.TestSchreibtSektor7AufBServer;
begin
  FSektor := 7;
  FBServerDa := True;
  FACodeVb := 3;
  FACodeUse[1] := False;
  FACodeUse[2] := True;
  FACodeUse[3] := True;

  Ausfuehren(FServerPath);

  PruefeDateiInhalt(DateiPfad(FBServerPath, 7),
    [FlagFalse, FlagTrue, FlagTrue]);
  AssertFalse('Keine BServer-Datei fuer Sektor 5',
    DateiExistiert(DateiPfad(FBServerPath, 5)));
  AssertFalse('Keine BServer-Datei fuer Sektor 6',
    DateiExistiert(DateiPfad(FBServerPath, 6)));
end;

procedure TTestAUseSchreiben.TestIgnoriertSektorGroesser7;
var
  SektorNr: Byte;
begin
  FSektor := 8;
  FBServerDa := False;
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := True;

  Ausfuehren(FServerPath);

  for SektorNr := MinIllegalerSektor to MaxIllegalerSektor do
  begin
    AssertFalse(DateiExistiert(DateiPfad(FServerPath, SektorNr)));
    AssertFalse(DateiExistiert(DateiPfad(FBServerPath, SektorNr)));
  end;
end;

procedure TTestAUseSchreiben.TestUngueltigerServerPfadWirftKeinenFehlerUndSchreibtBServer;
var
  UngueltigerPfad: string;
begin
  UngueltigerPfad := PfadVerbinden(FTempDir, 'nicht_vorhanden');
  FSektor := 5;
  FBServerDa := True;
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := False;

  Ausfuehren(UngueltigerPfad);

  AssertFalse(DateiExistiert(DateiPfad(UngueltigerPfad, 5)));
  PruefeDateiInhalt(DateiPfad(FBServerPath, 5), [FlagTrue, FlagFalse]);
end;

initialization
  RegisterTest(TTestAUseSchreiben);

end.
