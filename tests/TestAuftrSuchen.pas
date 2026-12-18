
unit TestAuftrSuchen;

{$mode objfpc}{$H+}

interface

uses
  Classes, fpcunit, testregistry, clientunit;

type
  TTestAuftrSuchen = class(TTestCase)
  private
    FPreviousSchiff: Dock;
    FPreviousAAuftr: array[1..1500] of auftr;
    FPreviousBAuftr: array[1..1500] of auftr;
    FPreviousAAuftrVb: Integer;
    FPreviousBAuftrVb: Integer;
    FPreviousWAuftr: array[1..4] of wauftr;
    FPreviousWAktiv: Integer;
    FPreviousWMax: Integer;
    FPreviousRandSeed: LongInt;

    function AuftraegeSindGleich (Auftrag_A: auftr; Auftrag_B: wauftr): Boolean;
    procedure SetzeAuftrag (
    var Auftrag: auftr;
    StartSektor: Integer;
    StartOrt: string;
    ZielSektor: Integer;
    ZielOrt: string;
    Ladung: string;
    Lohn: Integer);

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure TestSchifftyp1;
    procedure TestSchifftyp2;
    procedure TestLeererSchiffstyp;
    procedure TestAktiverAuftrag;
    procedure TestMaximaleAuftragsanzahl;
    procedure TestEinAuftragVerfuegbar;
    procedure TestVierAuftraegeVerfuegbar;
    procedure TestLeererAuftrag;
    procedure TestNegativerLohn;
    procedure TestIdentischerStartUndZielort;
  end;

implementation

procedure TTestAuftrSuchen.SetUp;
begin
  inherited SetUp;

  // Urspruengliche Werte sichern
  FPreviousSchiff := Schiff;
  FPreviousAAuftr := A_Auftr;
  FPreviousBAuftr := B_Auftr;
  FPreviousAAuftrVb := A_Auftr_vb;
  FPreviousBAuftrVb := B_Auftr_vb;
  FPreviousWAuftr := W_Auftr;
  FPreviousWAktiv := W_Aktiv;
  FPreviousWMax := W_Max;
  FPreviousRandSeed := RandSeed;

  // Variablen zuruecksetzen
  FillChar(Schiff, SizeOf(Schiff), 0);
  FillChar(A_Auftr, SizeOf(A_Auftr), 0);
  FillChar(B_Auftr, SizeOf(B_Auftr), 0);
  FillChar(W_Auftr, SizeOf(W_Auftr), 0);
  W_Aktiv := 0;
  W_Max := 0;

  // Standardwerte
  Schiff.Typ := '1';
  A_Auftr_vb := 5;
  B_Auftr_vb := 5;

  RandSeed := 12345;

  SetzeAuftrag(A_Auftr[1], 10, 'Spaceport A', 30, 'Spaceport B', 'Gold', 100);
  SetzeAuftrag(A_Auftr[2], 11, 'Spaceport E', 31, 'Spaceport F', 'Platin', 300);
  SetzeAuftrag(A_Auftr[3], 12, 'Spaceport G', 32, 'Spaceport H', 'Diamanten', 400);
  SetzeAuftrag(A_Auftr[4], 13, 'Spaceport I', 33, 'Spaceport J', 'Uran', 500);
  SetzeAuftrag(A_Auftr[5], 14, 'Spaceport Q', 34, 'Spaceport R', 'Silber', 600);
  SetzeAuftrag(A_Auftr[6], 15, 'Spaceport S', 35, 'Spaceport T', 'Kristalle', 700);

  SetzeAuftrag(B_Auftr[1], 20, 'Spaceport C', 40, 'Spaceport D', 'Munition', 200);
  SetzeAuftrag(B_Auftr[2], 21, 'Spaceport K', 41, 'Spaceport L', 'Treibstoff', 300);
  SetzeAuftrag(B_Auftr[3], 22, 'Spaceport M', 42, 'Spaceport N', 'Technik', 400);
  SetzeAuftrag(B_Auftr[4], 23, 'Spaceport O', 43, 'Spaceport P', 'Medikamente', 500);
  SetzeAuftrag(B_Auftr[5], 24, 'Spaceport U', 44, 'Spaceport V', 'Elektronik', 600);
  SetzeAuftrag(B_Auftr[6], 25, 'Spaceport W', 45, 'Spaceport X', 'Nahrung', 700);
end;

procedure TTestAuftrSuchen.TearDown;
begin
  Schiff := FPreviousSchiff;
  A_Auftr := FPreviousAAuftr;
  B_Auftr := FPreviousBAuftr;
  A_Auftr_vb := FPreviousAAuftrVb;
  B_Auftr_vb := FPreviousBAuftrVb;
  W_Auftr := FPreviousWAuftr;
  W_Aktiv := FPreviousWAktiv;
  W_Max := FPreviousWMax;
  RandSeed := FPreviousRandSeed;

  inherited TearDown;
end;

function TTestAuftrSuchen.AuftraegeSindGleich (Auftrag_A: auftr; Auftrag_B: wauftr): Boolean;
begin
  Result :=
    (Auftrag_A.startsek = Auftrag_B.startsek) and
    (Auftrag_A.startort = Auftrag_B.startort) and
    (Auftrag_A.zielsek = Auftrag_B.zielsek) and
    (Auftrag_A.zielort = Auftrag_B.zielort) and
    (Auftrag_A.ladung = Auftrag_B.ladung) and
    (Auftrag_A.lohn = Auftrag_B.lohn);
end;

procedure TTestAuftrSuchen.SetzeAuftrag (
var Auftrag: auftr;
StartSektor: Integer;
StartOrt: string;
ZielSektor: Integer;
ZielOrt: string;
Ladung: string;
Lohn: Integer);
begin
  Auftrag.startsek := StartSektor;
  Auftrag.startort := StartOrt;
  Auftrag.zielsek := ZielSektor;
  Auftrag.zielort := ZielOrt;
  Auftrag.ladung := Ladung;
  Auftrag.lohn := Lohn;
end;

procedure TTestAuftrSuchen.TestSchifftyp1;
var
  I, Auftrag_Nr: Integer;
  ErwarteteReihenfolge: array[1..4] of Integer;
  RandSeedSpeicher: LongInt;
begin
  Schiff.Typ := '1';

  RandSeedSpeicher := RandSeed;
  for I := 1 to 4 do
    repeat
      ErwarteteReihenfolge[I] := Random(A_Auftr_vb);
    until ErwarteteReihenfolge[I] > 0;
  RandSeed := RandSeedSpeicher;

  AuftrSuchen;

  for I := 1 to 4 do
  begin
    Auftrag_Nr := W_Auftr[I].nr;
    AssertEquals('Reihenfolge der Auftraege muss richtig sein',
    ErwarteteReihenfolge[I], Auftrag_Nr);
    AssertTrue('Auftrage muessen aus Liste A gewaehlt werden',
    AuftraegeSindGleich(A_Auftr[Auftrag_Nr], W_Auftr[I]));
  end;
end;

procedure TTestAuftrSuchen.TestSchifftyp2;
var
  I, Auftrag_Nr: Integer;
  ErwarteteReihenfolge: array[1..4] of Integer;
  RandSeedSpeicher: LongInt;
begin
  Schiff.Typ := '2';

  RandSeedSpeicher := RandSeed;
  for I := 1 to 4 do
    repeat
      ErwarteteReihenfolge[I] := Random(B_Auftr_vb);
    until ErwarteteReihenfolge[I] > 0;
  RandSeed := RandSeedSpeicher;

  AuftrSuchen;

  for I := 1 to 4 do
  begin
    Auftrag_Nr := W_Auftr[I].nr;
    AssertEquals('Reihenfolge der Auftraege muss richtig sein',
    ErwarteteReihenfolge[I], Auftrag_Nr);
    AssertTrue('Auftrage muessen aus Liste B gewaehlt werden',
    AuftraegeSindGleich(B_Auftr[Auftrag_Nr], W_Auftr[I]));
  end;
end;

procedure TTestAuftrSuchen.TestLeererSchiffstyp;
var
  I, Auftrag_Nr: Integer;
  ErwarteteReihenfolge: array[1..4] of Integer;
  RandSeedSpeicher: LongInt;
begin
  Schiff.Typ := '';

  RandSeedSpeicher := RandSeed;
  for I := 1 to 4 do
    repeat
      ErwarteteReihenfolge[I] := Random(B_Auftr_vb);
    until ErwarteteReihenfolge[I] > 0;
  RandSeed := RandSeedSpeicher;

  AuftrSuchen;

  for I := 1 to 4 do
  begin
    Auftrag_Nr := W_Auftr[I].nr;
    AssertEquals('Reihenfolge der Auftraege muss richtig sein',
    ErwarteteReihenfolge[I], Auftrag_Nr);
    AssertTrue('Auftrage muessen aus Liste B gewaehlt werden',
    AuftraegeSindGleich(B_Auftr[Auftrag_Nr], W_Auftr[I]));
  end;
end;

procedure TTestAuftrSuchen.TestAktiverAuftrag;
begin
  Schiff.Typ := '2';

  AuftrSuchen;

  AssertEquals('Aktiver Auftrag soll 1 sein',
  1, W_Aktiv);
end;

procedure TTestAuftrSuchen.TestMaximaleAuftragsanzahl;
begin
  Schiff.Typ := '2';

  AuftrSuchen;

  AssertEquals('Maximale Auftragsanzahl soll 4 sein',
  4, W_Max);
end;

{Testfall für Auswahl von 0 Auftraegen (A_Auftr_vb := 1) wird ausgelassen, da bei dem wert eine Endlosschleife auftritt, siehe Issue #154}

procedure TTestAuftrSuchen.TestEinAuftragVerfuegbar;
var
  I: Integer;
begin
  A_Auftr_vb := 2;

  AuftrSuchen;

  for I := 1 to 4 do
    AssertEquals('Es muss Auftrag 1 ausgewaehlt werden',
    1, W_Auftr[I].nr);
end;

procedure TTestAuftrSuchen.TestVierAuftraegeVerfuegbar;
var
  I, Auftrag_Nr: Integer;
  ErwarteteReihenfolge: array[1..4] of Integer;
  RandSeedSpeicher: LongInt;
begin
  A_Auftr_vb := 5;

  RandSeedSpeicher := RandSeed;
  for I := 1 to 4 do
    repeat
      ErwarteteReihenfolge[I] := Random(A_Auftr_vb);
    until ErwarteteReihenfolge[I] > 0;
  RandSeed := RandSeedSpeicher;

  AuftrSuchen;

  for I := 1 to 4 do
  begin
    Auftrag_Nr := W_Auftr[I].nr;
    AssertEquals('Reihenfolge der Auftraege muss richtig sein',
    ErwarteteReihenfolge[I], Auftrag_Nr);
    AssertTrue('Auftragsnummer muss zwischen 1 und 4 liegen',
    (Auftrag_Nr >= 1) and (Auftrag_Nr <= 4));
  end;
end;

procedure TTestAuftrSuchen.TestLeererAuftrag;
var
  I: Integer;
begin
  A_Auftr_vb := 2;
  FillChar(A_Auftr[1], SizeOf(A_Auftr[1]), 0);

  AuftrSuchen;

  for I := 1 to 4 do
    AssertTrue('Leerer Auftrag muss unveraendert uebernommen werden',
    AuftraegeSindGleich(A_Auftr[1], W_Auftr[I]));
end;

procedure TTestAuftrSuchen.TestNegativerLohn;
var
  I: Integer;
begin
  A_Auftr_vb := 2;
  A_Auftr[1].lohn := -5000;

  AuftrSuchen;

  for I := 1 to 4 do
    AssertEquals('Negativer Lohn muss unveraendert übernommen werden',
    -5000, W_Auftr[I].lohn);
end;

procedure TTestAuftrSuchen.TestIdentischerStartUndZielort;
var
  I: Integer;
begin
  A_Auftr_vb := 2;
  A_Auftr[1].startsek := 10;
  A_Auftr[1].startort := 'Spaceport A';
  A_Auftr[1].zielsek := 10;
  A_Auftr[1].zielort := 'Spaceport A';

  AuftrSuchen;

  for I := 1 to 4 do
  begin
    AssertEquals('Zielort muss identisch zum Startort sein',
    W_Auftr[I].startort,
    W_Auftr[I].zielort);

    AssertEquals('Startsektor muss identisch zum Zielsektor sein',
    W_Auftr[I].startsek,
    W_Auftr[I].zielsek);
  end;
end;

initialization
  RegisterTest(TTestAuftrSuchen);
end.
