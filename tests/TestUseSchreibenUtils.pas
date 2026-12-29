unit TestUseSchreibenUtils;

{$mode objfpc}{$H+}

interface

const
  FlagTrue = 'true';
  FlagFalse = 'false';
  MinIllegalerSektor = 5;
  MaxIllegalerSektor = 7;

type
  TTestPfade = record
    Basis, Server, BServer: string;
  end;

function ErstelleTestverzeichnisse: TTestPfade;
procedure EntferneTestverzeichnisse(const APfade: TTestPfade; ACodeTyp: Char);
function DateiPfad(const ABasisPfad: string; ASektor: Byte; ACodeTyp: Char): string;
procedure PruefeDateiInhalt(const ADateipfad: string;
  const AErwartet: array of string);
procedure PruefeKeineDateienErzeugt(const APfade: TTestPfade; ACodeTyp: Char);

implementation

uses
  Classes, SysUtils, fpcunit;

function ErstelleTestverzeichnisse: TTestPfade;
var
  Guid: TGUID;
begin
  TAssert.AssertEquals('Testverzeichnis benennen', 0, CreateGUID(Guid));
  Result.Basis := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'UseSchreiben_' + GUIDToString(Guid);
  Result.Server := Result.Basis + DirectorySeparator + 'server';
  Result.BServer := Result.Basis + DirectorySeparator + 'bserver';

  TAssert.AssertTrue('Verzeichnis anlegen: ' + Result.Basis, CreateDir(Result.Basis));
  try
    TAssert.AssertTrue('Verzeichnis anlegen: ' + Result.Server, CreateDir(Result.Server));
    TAssert.AssertTrue('Verzeichnis anlegen: ' + Result.BServer, CreateDir(Result.BServer));
  except
    if DirectoryExists(Result.Server) then
      RemoveDir(Result.Server);
    RemoveDir(Result.Basis);
    raise;
  end;
end;

function DateiPfad(const ABasisPfad: string; ASektor: Byte; ACodeTyp: Char): string;
begin
  Result := IncludeTrailingPathDelimiter(ABasisPfad) + IntToStr(ASektor) +
    '_C' + ACodeTyp + '_use.txt';
end;

procedure EntferneTestverzeichnisse(const APfade: TTestPfade; ACodeTyp: Char);

  procedure EntferneSerververzeichnis(const APfad: string);
  var
    SektorNr: Byte;
    Dateiname: string;
  begin
    for SektorNr := MinIllegalerSektor to MaxIllegalerSektor do
    begin
      Dateiname := DateiPfad(APfad, SektorNr, ACodeTyp);
      if FileExists(Dateiname) then
        TAssert.AssertTrue('Datei loeschen: ' + Dateiname, DeleteFile(Dateiname));
    end;
    TAssert.AssertTrue('Verzeichnis entfernen: ' + APfad, RemoveDir(APfad));
  end;

begin
  EntferneSerververzeichnis(APfade.Server);
  EntferneSerververzeichnis(APfade.BServer);
  TAssert.AssertTrue('Verzeichnis entfernen: ' + APfade.Basis, RemoveDir(APfade.Basis));
end;

procedure PruefeDateiInhalt(const ADateipfad: string;
  const AErwartet: array of string);
var
  Inhalt: TStringList;
  ZeilenIndex: Integer;
begin
  TAssert.AssertTrue('Datei muss existieren: ' + ADateipfad, FileExists(ADateipfad));
  Inhalt := TStringList.Create;
  try
    Inhalt.LoadFromFile(ADateipfad);
    TAssert.AssertEquals('Zeilenanzahl in ' + ADateipfad, Length(AErwartet), Inhalt.Count);
    for ZeilenIndex := Low(AErwartet) to High(AErwartet) do
      TAssert.AssertEquals('Zeile ' + IntToStr(ZeilenIndex), AErwartet[ZeilenIndex],
        Inhalt[ZeilenIndex]);
  finally
    Inhalt.Free;
  end;
end;

procedure PruefeKeineDateienErzeugt(const APfade: TTestPfade; ACodeTyp: Char);
var
  SektorNr: Byte;
begin
  for SektorNr := MinIllegalerSektor to MaxIllegalerSektor do
  begin
    TAssert.AssertFalse(FileExists(DateiPfad(APfade.Server, SektorNr, ACodeTyp)));
    TAssert.AssertFalse(FileExists(DateiPfad(APfade.BServer, SektorNr, ACodeTyp)));
  end;
end;

end.
