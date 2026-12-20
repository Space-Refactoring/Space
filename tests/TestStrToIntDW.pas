
unit TestStrToIntDW;

{$mode objfpc}{$H+}

interface

uses
  Classes, fpcunit, testregistry, clientunit;

type
  TTestStrToIntDW = class(TTestCase)
  published
    procedure TestZahl;
    procedure TestNegativesVorzeichen;
    procedure TestPositivesVorzeichen;
    procedure TestDezimalPunkt;
    procedure TestDezimalKomma;
    procedure TestZahlMitSpaceEnde;
    procedure TestZahlMitSpaceAnfang;
    procedure TestZahlMitSpaceMitte;
    procedure TestBuchstaben;
    procedure TestSonderzeichen;
    procedure TestNurLeerZeichen;
    procedure TestLeererString;
  end;

implementation

procedure TTestStrToIntDW.TestZahl;
begin
  AssertEquals('Die Funktion soll 123 zurueckgeben',
  123, StrToIntDW('123'));
end;

procedure TTestStrToIntDW.TestNegativesVorzeichen;
begin
  AssertEquals('Die Funktion soll  9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW('-123'));
end;

procedure TTestStrToIntDW.TestPositivesVorzeichen;
begin
  AssertEquals('Die Funktion soll  9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW('+123'));
end;

procedure TTestStrToIntDW.TestDezimalPunkt;
begin
  AssertEquals('Die Funktion soll  9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW('1.23'));
end;

procedure TTestStrToIntDW.TestDezimalKomma;
begin
  AssertEquals('Die Funktion soll  9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW('1,23'));
end;

procedure TTestStrToIntDW.TestZahlMitSpaceEnde;
begin
  AssertEquals('Die Funktion soll 123 zurueckgeben',
  123, StrToIntDW('123 '));
end;

procedure TTestStrToIntDW.TestZahlMitSpaceAnfang;
begin
  AssertEquals('Die Funktion soll 9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW(' 123'));
end;

procedure TTestStrToIntDW.TestZahlMitSpaceMitte;
begin
  AssertEquals('Die Funktion soll 9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW('12 3'));
end;

procedure TTestStrToIntDW.TestBuchstaben;
begin
  AssertEquals('Die Funktion soll 9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW('1ab34c5'));
end;

procedure TTestStrToIntDW.TestSonderzeichen;
begin
  AssertEquals('Die Funktion soll 9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW('1$23'));
end;

procedure TTestStrToIntDW.TestNurLeerZeichen;
begin
  AssertEquals('Die Funktion soll 9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW(' '));
end;

procedure TTestStrToIntDW.TestLeererString;
begin
  AssertEquals('Die Funktion soll 9999 (Wert für inkorrekte Eingabe) zurueckgeben',
  9999, StrToIntDW(''));
end;

initialization
  RegisterTest(TTestStrToIntDW);
end.
