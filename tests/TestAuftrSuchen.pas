
unit TestAuftrSuchen;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, fpcunit, testregistry, clientunit;

type
	TTestAuftrSuchen = class(TTestCase)
	private
		FPreviousSchiff: Dock;
		FPreviousAAuftr: array[1..1500] of auftr;
		FPreviousBAuftr: array[1..1500] of auftr;
		FPreviousAAuftrVb: Integer;
		FPreviousBAuftrVb: Integer;

		function AuftraegeSindGleich(A: auftr; B: wauftr): Boolean;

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

	with A_Auftr[1] do begin
		startsek := 10;
		startort := 'Spaceport A';
		zielsek := 30;
		zielort := 'Spaceport B';
		ladung := 'Gold';
		lohn := 100;
	end;

	with A_Auftr[2] do begin
		startsek := 11;
		startort := 'Spaceport E';
		zielsek := 31;
		zielort := 'Spaceport F';
		ladung := 'Platin';
		lohn := 300;
	end;

	with A_Auftr[3] do begin
		startsek := 12;
		startort := 'Spaceport G';
		zielsek := 32;
		zielort := 'Spaceport H';
		ladung := 'Diamanten';
		lohn := 400;
	end;

	with A_Auftr[4] do begin
		startsek := 13;
		startort := 'Spaceport I';
		zielsek := 33;
		zielort := 'Spaceport J';
		ladung := 'Uran';
		lohn := 500;
	end;

	with A_Auftr[5] do begin
		startsek := 14;
		startort := 'Spaceport Q';
		zielsek := 34;
		zielort := 'Spaceport R';
		ladung := 'Silber';
		lohn := 600;
	end;

	with A_Auftr[6] do begin
		startsek := 15;
		startort := 'Spaceport S';
		zielsek := 35;
		zielort := 'Spaceport T';
		ladung := 'Kristalle';
		lohn := 700;
	end;

	with B_Auftr[1] do begin
		startsek := 20;
		startort := 'Spaceport C';
		zielsek := 40;
		zielort := 'Spaceport D';
		ladung := 'Munition';
		lohn := 200;
	end;

	with B_Auftr[2] do begin
		startsek := 21;
		startort := 'Spaceport K';
		zielsek := 41;
		zielort := 'Spaceport L';
		ladung := 'Treibstoff';
		lohn := 300;
	end;

	with B_Auftr[3] do begin
		startsek := 22;
		startort := 'Spaceport M';
		zielsek := 42;
		zielort := 'Spaceport N';
		ladung := 'Technik';
		lohn := 400;
	end;

	with B_Auftr[4] do begin
		startsek := 23;
		startort := 'Spaceport O';
		zielsek := 43;
		zielort := 'Spaceport P';
		ladung := 'Medikamente';
		lohn := 500;
	end;

	with B_Auftr[5] do begin
		startsek := 24;
		startort := 'Spaceport U';
		zielsek := 44;
		zielort := 'Spaceport V';
		ladung := 'Elektronik';
		lohn := 600;
	end;

	with B_Auftr[6] do begin
		startsek := 25;
		startort := 'Spaceport W';
		zielsek := 45;
		zielort := 'Spaceport X';
		ladung := 'Nahrung';
		lohn := 700;
	end;
end;

procedure TTestAuftrSuchen.TearDown;
begin
  Schiff := FPreviousSchiff;
  A_Auftr := FPreviousAAuftr;
  B_Auftr := FPreviousBAuftr;
  A_Auftr_vb := FPreviousAAuftrVb;
  B_Auftr_vb := FPreviousBAuftrVb;

  inherited TearDown;
end;

function TTestAuftrSuchen.AuftraegeSindGleich(A: auftr; B: wauftr): Boolean;
begin
	Result :=
		(A.startsek = B.startsek) and
		(A.startort = B.startort) and
		(A.zielsek = B.zielsek) and
		(A.zielort = B.zielort) and
		(A.ladung = B.ladung) and
		(A.lohn = B.lohn);
end;

procedure TTestAuftrSuchen.TestSchifftyp1;
var
	i, Nr: Integer;
begin
	schiff.typ := '1';

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		Nr := W_Auftr[i].nr;
		AssertTrue('Auftrage muessen aus Liste A gewaehlt werden',
			AuftraegeSindGleich(A_Auftr[Nr], W_Auftr[i]));
	end;
end;

procedure TTestAuftrSuchen.TestSchifftyp2;
var
	i, Nr: Integer;
begin
	schiff.typ := '2';

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		Nr := W_Auftr[i].nr;
		AssertTrue('Auftrage muessen aus Liste B gewaehlt werden',
			AuftraegeSindGleich(B_Auftr[Nr], W_Auftr[i]));
	end;
end;

procedure TTestAuftrSuchen.TestLeererSchiffstyp;
var
	i, Nr: Integer;
begin
	schiff.typ := '';

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		Nr := W_Auftr[i].nr;
		AssertTrue('Auftrage muessen aus Liste B gewaehlt werden',
			AuftraegeSindGleich(B_Auftr[Nr], W_Auftr[i]));
	end;
end;

procedure TTestAuftrSuchen.TestAktiverAuftrag;
begin
	schiff.typ := '2';

	AuftrSuchen;

	AssertEquals('Aktiver Auftrag soll 1 sein',
		1, W_Aktiv);
end;

procedure TTestAuftrSuchen.TestMaximaleAuftragsanzahl;
begin
	schiff.typ := '2';

	AuftrSuchen;

	AssertEquals('Maximale Auftragsanzahl soll 4 sein',
		4, W_Max);
end;

procedure TTestAuftrSuchen.TestEinAuftragVerfuegbar;
var
	i: Integer;
begin
	A_Auftr_vb := 2;

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		AssertEquals('Es muss Auftrag 1 ausgewaehlt werden',
    	1, W_Auftr[i].nr);
	end;
end;

procedure TTestAuftrSuchen.TestVierAuftraegeVerfuegbar;
var
	i, Nr: Integer;
begin
	A_Auftr_vb := 5;

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		Nr := W_Auftr[i].nr;
		AssertTrue('Auftragsnummer muss zwischen 1 und 4 liegen',
			(Nr >= 1) and (Nr <= 4));
	end;
end;

procedure TTestAuftrSuchen.TestLeererAuftrag;
var
	i: Integer;
begin
	A_Auftr_vb := 2;
	FillChar(A_Auftr[1], SizeOf(A_Auftr[1]), 0);

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		AssertTrue('Leerer Auftrag muss unveraendert uebernommen werden',
			AuftraegeSindGleich(A_Auftr[1], W_Auftr[i]));
	end;
end;

procedure TTestAuftrSuchen.TestNegativerLohn;
var
	i: Integer;
begin
	A_Auftr_vb := 2;
  A_Auftr[1].lohn := -5000;

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		AssertEquals('Negativer Lohn muss unveraendert übernommen werden',
			-5000, W_Auftr[i].lohn);
	end;
end;

procedure TTestAuftrSuchen.TestIdentischerStartUndZielort;
var
	i: Integer;
begin
	A_Auftr_vb := 2;
  A_Auftr[1].startsek := 10;
  A_Auftr[1].startort := 'Spaceport A';
  A_Auftr[1].zielsek := 10;
  A_Auftr[1].zielort := 'Spaceport A';

	AuftrSuchen;

	for i := 1 to 4 do
	begin
		AssertEquals('Zielort muss identisch zum Startort sein',
			W_Auftr[i].startort,
			W_Auftr[i].zielort);

		AssertEquals('Startsektor muss identisch zum Zielsektor sein',
			W_Auftr[i].startsek,
			W_Auftr[i].zielsek);
	end;
end;

initialization
	RegisterTest(TTestAuftrSuchen);
end.