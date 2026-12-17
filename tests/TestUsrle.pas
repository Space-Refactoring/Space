unit TestUsrle;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, clientunit;

type
  TTestUsrle = class(TTestCase)
  private
    procedure SchreibeBenutzernummer(
      const Inhalt: string);
    procedure LoescheBenutzerdatei;
    procedure AufrufUsrle;
    procedure DateiSicherSchliessen;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestDateiNichtVorhanden;
    procedure TestKleinsteGueltigeNummer;
    procedure TestGroessteGueltigeNummer;
    procedure TestGueltigeNummer;
    procedure TestBenutzernummerNull;
    procedure TestBenutzernummerZuGross;
    procedure TestNegativeBenutzernummer;
    procedure TestLeereDatei;
    procedure TestNichtNumerischerInhalt;
    procedure TestMehrstelligeUngueltigeNummer;
    procedure TestFuehrendeNullen;
    procedure TestSchiffNrBleibtBeiFehler;
    procedure TestSchiffNrWirdBeiErfolgGesetzt;
  end;

implementation

procedure TTestUsrle.AufrufUsrle;
begin
  usrle;
end;

procedure TTestUsrle.DateiSicherSchliessen;
var
  Status: Integer;
begin
  {$I-}
  CloseFile(clientunit.einf);
  Status := IOResult;
  {$I+}
end;

procedure TTestUsrle.SchreibeBenutzernummer(
  const Inhalt: string);
var
  F: TextFile;
  Dateiname: string;
begin
  Dateiname :=
    IncludeTrailingPathDelimiter(clientunit.DiskPath) +
    'usrnr.txt';

  // Vorhandene Datei entfernen
  if FileExists(Dateiname) then
    DeleteFile(Dateiname);

  AssignFile(F, Dateiname);

  {$I-}
  Rewrite(F);
  {$I+}

  if IOResult <> 0 then
    Fail('Datei kann nicht erstellt werden: ' + Dateiname);

  WriteLn(F, Inhalt);

  CloseFile(F);
end;

procedure TTestUsrle.LoescheBenutzerdatei;
begin
  if FileExists(DiskPath + '\usrnr.txt') then
    DeleteFile(DiskPath + '\usrnr.txt');
end;

procedure TTestUsrle.SetUp;
begin
  inherited SetUp;

  clientunit.DiskPath := 'C:\Temp\usrle_tests';

  if not ForceDirectories(clientunit.DiskPath) then
    Fail('Testverzeichnis konnte nicht angelegt werden: ' +
         clientunit.DiskPath);

  LoescheBenutzerdatei;
  clientunit.Schiff.Nr := 0;
end;

procedure TTestUsrle.TearDown;
begin
  DateiSicherSchliessen;
  LoescheBenutzerdatei;

  inherited TearDown;
end;

// T01: Datei nicht vorhanden
procedure TTestUsrle.TestDateiNichtVorhanden;
begin
  Schiff.Nr := 10;

  AssertEquals('Fehler bei fehlender Datei',
    $FF, usrle);

  AssertEquals('Schiff.Nr darf nicht verändert werden',
    10, Schiff.Nr);
end;

// T02: Kleinste gültige Nummer
procedure TTestUsrle.TestKleinsteGueltigeNummer;
begin
  SchreibeBenutzernummer('1');

  AssertEquals('Benutzernummer 1 muss gültig sein',
    1, usrle);

  AssertEquals(1, Schiff.Nr);
end;

// T03: Größte gültige Nummer
procedure TTestUsrle.TestGroessteGueltigeNummer;
begin
  SchreibeBenutzernummer('99');

  AssertEquals('Benutzernummer 99 muss gültig sein',
    1, usrle);

  AssertEquals(99, Schiff.Nr);
end;

// T04: Reguläre gültige Nummer
procedure TTestUsrle.TestGueltigeNummer;
begin
  SchreibeBenutzernummer('42');

  AssertEquals(1, usrle);
  AssertEquals(42, Schiff.Nr);
end;

// T05: Benutzernummer 0
procedure TTestUsrle.TestBenutzernummerNull;
begin
  SchreibeBenutzernummer('0');
  Schiff.Nr := 10;

  AssertEquals($FF, usrle);
  AssertEquals(10, Schiff.Nr);
end;

// T06: Benutzernummer über 99
procedure TTestUsrle.TestBenutzernummerZuGross;
begin
  SchreibeBenutzernummer('100');
  Schiff.Nr := 10;

  AssertEquals($FF, usrle);
  AssertEquals(10, Schiff.Nr);
end;

// T07: Negative Benutzernummer
procedure TTestUsrle.TestNegativeBenutzernummer;
begin
  SchreibeBenutzernummer('-1');
  Schiff.Nr := 10;

  AssertEquals($FF, usrle);
  AssertEquals(10, Schiff.Nr);
end;

// T08: Leere Datei
procedure TTestUsrle.TestLeereDatei;
begin
  SchreibeBenutzernummer('');

  AssertException(EConvertError, @AufrufUsrle);
end;

// T09: Nicht numerischer Inhalt
procedure TTestUsrle.TestNichtNumerischerInhalt;
begin
  SchreibeBenutzernummer('ABC');

  AssertException(EConvertError, @AufrufUsrle);
end;

// T10: Mehrstellige ungültige Nummer
procedure TTestUsrle.TestMehrstelligeUngueltigeNummer;
begin
  SchreibeBenutzernummer('1234');

  AssertEquals($FF, usrle);
  AssertEquals(0, Schiff.Nr);
end;

// T11: Führende Nullen
procedure TTestUsrle.TestFuehrendeNullen;
begin
  SchreibeBenutzernummer('007');

  AssertEquals(1, usrle);
  AssertEquals(7, Schiff.Nr);
end;

// T12: Schiff.Nr bleibt bei Fehler unverändert
procedure TTestUsrle.TestSchiffNrBleibtBeiFehler;
begin
  Schiff.Nr := 55;
  SchreibeBenutzernummer('150');

  AssertEquals($FF, usrle);
  AssertEquals(55, Schiff.Nr);
end;

// T13: Schiff.Nr wird bei Erfolg gesetzt
procedure TTestUsrle.TestSchiffNrWirdBeiErfolgGesetzt;
begin
  Schiff.Nr := 55;
  SchreibeBenutzernummer('23');

  AssertEquals(1, usrle);
  AssertEquals(23, Schiff.Nr);
end;

initialization
  RegisterTest(TTestUsrle);

end.
