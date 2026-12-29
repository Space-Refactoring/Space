unit TestAUseSchreiben;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, TestUseSchreibenUtils;

type
  TACodeUseArray = array[1..500] of Boolean;

  TTestAUseSchreiben = class(TTestCase)
  private
    FPfade: TTestPfade;
    FBServerDa: Boolean;
    FSektor: Byte;
    FACodeVb: Integer;
    FACodeUse: TACodeUseArray;
    procedure Ausfuehren(const AServerPath: string);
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
  SysUtils, testregistry, clientunit;

const
  CodeTyp = 'A';

procedure TTestAUseSchreiben.SetUp;
begin
  inherited SetUp;
  FPfade := ErstelleTestverzeichnisse;
  FBServerDa := False;
  FSektor := MinIllegalerSektor;
  FACodeVb := 0;
  FillChar(FACodeUse, SizeOf(FACodeUse), 0);
end;

procedure TTestAUseSchreiben.TearDown;
begin
  try
    EntferneTestverzeichnisse(FPfade, CodeTyp);
  finally
    inherited TearDown;
  end;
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
    clientunit.BServerPath := FPfade.BServer;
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

procedure TTestAUseSchreiben.TestSchreibtSektor5DateiMitGemischtenFlags;
begin
  FSektor := 5;
  FACodeVb := 3;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  FACodeUse[3] := True;

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp), [FlagTrue, FlagFalse, FlagTrue]);
  AssertFalse('Keine Sektor-6-Datei', FileExists(DateiPfad(FPfade.Server, 6, CodeTyp)));
  AssertFalse('Keine Sektor-7-Datei', FileExists(DateiPfad(FPfade.Server, 7, CodeTyp)));
  AssertFalse('Keine BServer-Datei', FileExists(DateiPfad(FPfade.BServer, 5, CodeTyp)));
end;

procedure TTestAUseSchreiben.TestSchreibtSektor6Datei;
begin
  FSektor := 6;
  FACodeVb := 2;
  FACodeUse[1] := False;
  FACodeUse[2] := True;

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 6, CodeTyp), [FlagFalse, FlagTrue]);
  AssertFalse('Sektor 6 darf keine Sektor-5-Datei anlegen',
    FileExists(DateiPfad(FPfade.Server, 5, CodeTyp)));
end;

procedure TTestAUseSchreiben.TestSchreibtSektor7Datei;
begin
  FSektor := 7;
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := True;

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 7, CodeTyp), [FlagTrue, FlagTrue]);
  AssertFalse('Sektor 7 darf keine Sektor-5-Datei anlegen',
    FileExists(DateiPfad(FPfade.Server, 5, CodeTyp)));
end;

procedure TTestAUseSchreiben.TestOhneCodesErzeugtLeereDatei;
begin
  FACodeVb := 0;
  FACodeUse[1] := True;

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp), []);
  AssertFalse('Kein Schreiben auf deaktivierten BServer',
    FileExists(DateiPfad(FPfade.BServer, 5, CodeTyp)));
end;

procedure TTestAUseSchreiben.TestSchreibtNurKonfigurierteAnzahl;
begin
  FACodeVb := 2;
  FACodeUse[1] := False;
  FACodeUse[2] := True;
  FACodeUse[3] := True;
  FACodeUse[500] := True;

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp), [FlagFalse, FlagTrue]);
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

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp), Erwartet);
end;

procedure TTestAUseSchreiben.TestUeberschreibtVorhandeneDatei;
begin
  FACodeVb := 3;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  FACodeUse[3] := True;
  Ausfuehren(FPfade.Server);
  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp),
    [FlagTrue, FlagFalse, FlagTrue]);

  FACodeVb := 1;
  FACodeUse[1] := False;
  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp), [FlagFalse]);
end;

procedure TTestAUseSchreiben.TestLegalerSektorErhaeltVorhandeneDatei;
begin
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  Ausfuehren(FPfade.Server);
  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp), [FlagTrue, FlagFalse]);

  FSektor := 4;
  FACodeVb := 1;
  FACodeUse[1] := False;
  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 5, CodeTyp), [FlagTrue, FlagFalse]);
  AssertFalse('Keine Sektor-6-Datei', FileExists(DateiPfad(FPfade.Server, 6, CodeTyp)));
  AssertFalse('Keine Sektor-7-Datei', FileExists(DateiPfad(FPfade.Server, 7, CodeTyp)));
  AssertFalse('Keine BServer-Datei', FileExists(DateiPfad(FPfade.BServer, 5, CodeTyp)));
end;

procedure TTestAUseSchreiben.TestSchreibtAuchAufBServer;
begin
  FBServerDa := True;
  FSektor := 6;
  FACodeVb := 3;
  FACodeUse[1] := True;
  FACodeUse[2] := False;
  FACodeUse[3] := True;

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.Server, 6, CodeTyp),
    [FlagTrue, FlagFalse, FlagTrue]);
  PruefeDateiInhalt(DateiPfad(FPfade.BServer, 6, CodeTyp),
    [FlagTrue, FlagFalse, FlagTrue]);
  AssertFalse('Keine BServer-Datei fuer Sektor 5',
    FileExists(DateiPfad(FPfade.BServer, 5, CodeTyp)));
  AssertFalse('Keine BServer-Datei fuer Sektor 7',
    FileExists(DateiPfad(FPfade.BServer, 7, CodeTyp)));
end;

procedure TTestAUseSchreiben.TestSchreibtSektor7AufBServer;
begin
  FSektor := 7;
  FBServerDa := True;
  FACodeVb := 3;
  FACodeUse[1] := False;
  FACodeUse[2] := True;
  FACodeUse[3] := True;

  Ausfuehren(FPfade.Server);

  PruefeDateiInhalt(DateiPfad(FPfade.BServer, 7, CodeTyp),
    [FlagFalse, FlagTrue, FlagTrue]);
  AssertFalse('Keine BServer-Datei fuer Sektor 5',
    FileExists(DateiPfad(FPfade.BServer, 5, CodeTyp)));
  AssertFalse('Keine BServer-Datei fuer Sektor 6',
    FileExists(DateiPfad(FPfade.BServer, 6, CodeTyp)));
end;

procedure TTestAUseSchreiben.TestIgnoriertSektorGroesser7;
begin
  FSektor := 8;
  FBServerDa := False;
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := True;

  Ausfuehren(FPfade.Server);

  PruefeKeineDateienErzeugt(FPfade, CodeTyp);
end;

procedure TTestAUseSchreiben.TestUngueltigerServerPfadWirftKeinenFehlerUndSchreibtBServer;
var
  UngueltigerPfad: string;
begin
  UngueltigerPfad := FPfade.Basis + DirectorySeparator + 'nicht_vorhanden';
  FSektor := 5;
  FBServerDa := True;
  FACodeVb := 2;
  FACodeUse[1] := True;
  FACodeUse[2] := False;

  Ausfuehren(UngueltigerPfad);

  AssertFalse(FileExists(DateiPfad(UngueltigerPfad, 5, CodeTyp)));
  PruefeDateiInhalt(DateiPfad(FPfade.BServer, 5, CodeTyp), [FlagTrue, FlagFalse]);
end;

initialization
  RegisterTest(TTestAUseSchreiben);

end.
