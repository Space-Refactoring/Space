
unit TestAuftrSuchen;

{$mode objfpc}{$H+}

interface

uses
	Classes, SysUtils, fpcunit, testregistry, Unit1;

type
	TTestAuftrSuchen = class(TTestCase)
	private
		Config: TAuftrSuchenTestConfig;
	protected
		procedure SetUp;
	published
		procedure TestSchiff1WaehltAuftraegeA;
		procedure TestSchiff2WaehltAuftraegeB;
		procedure TestUnbekanntesSchiffWaehltAuftraegeB;
		procedure TestAktiverAuftragWirdAuf1Gesetzt;
		procedure TestMaximaleAuftragsanzahlWirdAuf4Gesetzt;
		procedure TestNurEinAuftragVerfuegbar;
		procedure TestMehrAlsVierAuftraegeVerfuegbar;
		procedure TestLeererAuftrag;
		procedure TestNegativerLohn;
		procedure TestIdentischerStartUndZielort;
		procedure TestKeineAuftraege;
	end;

implementation
procedure TTestAuftrSuchen.SetUp;
begin
	inherited SetUp;
	FillChar(Config, SizeOf(Config), 0);

	with Config.A_Auftraege[1] do begin
		startsek := 10;
		startort := 'Spaceport A';
		zielsek := 30;
		zielort := 'Spaceport B';
		ladung := 'Gold';
		lohn := 100;
	end;

	with Config.A_Auftraege[2] do begin
		startsek := 11;
		startort := 'Spaceport E';
		zielsek := 31;
		zielort := 'Spaceport F';
		ladung := 'Platin';
		lohn := 300;
	end;

	with Config.A_Auftraege[3] do begin
		startsek := 12;
		startort := 'Spaceport G';
		zielsek := 32;
		zielort := 'Spaceport H';
		ladung := 'Diamanten';
		lohn := 400;
	end;

	with Config.A_Auftraege[4] do begin
		startsek := 13;
		startort := 'Spaceport I';
		zielsek := 33;
		zielort := 'Spaceport J';
		ladung := 'Uran';
		lohn := 500;
	end;

	with Config.A_Auftraege[5] do begin
		startsek := 14;
		startort := 'Spaceport Q';
		zielsek := 34;
		zielort := 'Spaceport R';
		ladung := 'Silber';
		lohn := 600;
	end;

	with Config.A_Auftraege[6] do begin
		startsek := 15;
		startort := 'Spaceport S';
		zielsek := 35;
		zielort := 'Spaceport T';
		ladung := 'Kristalle';
		lohn := 700;
	end;

	with Config.B_Auftraege[1] do begin
		startsek := 20;
		startort := 'Spaceport C';
		zielsek := 40;
		zielort := 'Spaceport D';
		ladung := 'Munition';
		lohn := 200;
	end;

	with Config.B_Auftraege[2] do begin
		startsek := 21;
		startort := 'Spaceport K';
		zielsek := 41;
		zielort := 'Spaceport L';
		ladung := 'Treibstoff';
		lohn := 300;
	end;

	with Config.B_Auftraege[3] do begin
		startsek := 22;
		startort := 'Spaceport M';
		zielsek := 42;
		zielort := 'Spaceport N';
		ladung := 'Technik';
		lohn := 400;
	end;

	with Config.B_Auftraege[4] do begin
		startsek := 23;
		startort := 'Spaceport O';
		zielsek := 43;
		zielort := 'Spaceport P';
		ladung := 'Medikamente';
		lohn := 500;
	end;

	with Config.B_Auftraege[5] do begin
		startsek := 24;
		startort := 'Spaceport U';
		zielsek := 44;
		zielort := 'Spaceport V';
		ladung := 'Elektronik';
		lohn := 600;
	end;

	with Config.B_Auftraege[6] do begin
		startsek := 25;
		startort := 'Spaceport W';
		zielsek := 45;
		zielort := 'Spaceport X';
		ladung := 'Nahrung';
		lohn := 700;
	end;
end;

procedure TTestAuftrSuchen.TestSchiff1WaehltAuftraegeA;
var
	Ergebnis: TAuftrSuchenTestResult;
	i, Nr: Integer;
begin
	SetUp;
	Config.SchiffTyp := '1';
	Config.A_Auftr_vb := 5;
	Config.B_Auftr_vb := 5;

	Ergebnis := AuftrSuchenFuerTest(Config);

  for i := 1 to 4 do
  begin
    Nr := Ergebnis.Auftraege[i].nr;

	AssertTrue('Ergebnis-Auftrag ist leer', Ergebnis.Auftraege[i].startort <> '');
	AssertTrue('Config.A-Auftrag ist leer', Config.A_Auftraege[Nr].startort <> '');

    AssertEquals('Startsektor stimmt nicht',
      Config.A_Auftraege[Nr].startsek,
      Ergebnis.Auftraege[i].startsek);

    AssertEquals('Startort stimmt nicht',
      Config.A_Auftraege[Nr].startort,
      Ergebnis.Auftraege[i].startort);

    AssertEquals('Zielsektor stimmt nicht',
      Config.A_Auftraege[Nr].zielsek,
      Ergebnis.Auftraege[i].zielsek);

    AssertEquals('Zielort stimmt nicht',
      Config.A_Auftraege[Nr].zielort,
      Ergebnis.Auftraege[i].zielort);

    AssertEquals('Ladung stimmt nicht',
      Config.A_Auftraege[Nr].ladung,
      Ergebnis.Auftraege[i].ladung);

    AssertEquals('Lohn stimmt nicht',
      Config.A_Auftraege[Nr].lohn,
      Ergebnis.Auftraege[i].lohn);
  end;

	AssertEquals('Aktiver Auftrag muss 1 sein',
		1, Ergebnis.W_Aktiv);

	AssertEquals('Maximale Auftragsanzahl muss 4 sein',
		4, Ergebnis.W_Max);
end;

procedure TTestAuftrSuchen.TestSchiff2WaehltAuftraegeB;
var
	Ergebnis: TAuftrSuchenTestResult;
	i, Nr: Integer;
begin
	SetUp;
	Config.SchiffTyp := '2';
	Config.A_Auftr_vb := 5;
	Config.B_Auftr_vb := 5;

	Ergebnis := AuftrSuchenFuerTest(Config);

	for i := 1 to 4 do
  begin
    Nr := Ergebnis.Auftraege[i].nr;

    AssertEquals('Startsektor stimmt nicht',
      Config.B_Auftraege[Nr].startsek,
      Ergebnis.Auftraege[i].startsek);

    AssertEquals('Startort stimmt nicht',
      Config.B_Auftraege[Nr].startort,
      Ergebnis.Auftraege[i].startort);

    AssertEquals('Zielsektor stimmt nicht',
      Config.B_Auftraege[Nr].zielsek,
      Ergebnis.Auftraege[i].zielsek);

    AssertEquals('Zielort stimmt nicht',
      Config.B_Auftraege[Nr].zielort,
      Ergebnis.Auftraege[i].zielort);

    AssertEquals('Ladung stimmt nicht',
      Config.B_Auftraege[Nr].ladung,
      Ergebnis.Auftraege[i].ladung);

    AssertEquals('Lohn stimmt nicht',
      Config.B_Auftraege[Nr].lohn,
      Ergebnis.Auftraege[i].lohn);
  end;

	AssertEquals('Aktiver Auftrag muss 1 sein',
		1, Ergebnis.W_Aktiv);

	AssertEquals('Maximale Auftragsanzahl muss 4 sein',
		4, Ergebnis.W_Max);
end;

procedure TTestAuftrSuchen.TestUnbekanntesSchiffWaehltAuftraegeB;
var
	Ergebnis: TAuftrSuchenTestResult;
	i, Nr: Integer;
begin
	SetUp;
	Config.SchiffTyp := 'Mayonnaise ist KEIN instrument';
	Config.A_Auftr_vb := 5;
	Config.B_Auftr_vb := 5;

	Ergebnis := AuftrSuchenFuerTest(Config);

	for i := 1 to 4 do
  begin
    Nr := Ergebnis.Auftraege[i].nr;

    AssertEquals('Startsektor stimmt nicht',
      Config.B_Auftraege[Nr].startsek,
      Ergebnis.Auftraege[i].startsek);

    AssertEquals('Startort stimmt nicht',
      Config.B_Auftraege[Nr].startort,
      Ergebnis.Auftraege[i].startort);

    AssertEquals('Zielsektor stimmt nicht',
      Config.B_Auftraege[Nr].zielsek,
      Ergebnis.Auftraege[i].zielsek);

    AssertEquals('Zielort stimmt nicht',
      Config.B_Auftraege[Nr].zielort,
      Ergebnis.Auftraege[i].zielort);

    AssertEquals('Ladung stimmt nicht',
      Config.B_Auftraege[Nr].ladung,
      Ergebnis.Auftraege[i].ladung);

    AssertEquals('Lohn stimmt nicht',
      Config.B_Auftraege[Nr].lohn,
      Ergebnis.Auftraege[i].lohn);
  end;

	AssertEquals('Aktiver Auftrag muss 1 sein',
		1, Ergebnis.W_Aktiv);

	AssertEquals('Maximale Auftragsanzahl muss 4 sein',
		4, Ergebnis.W_Max);
end;

procedure TTestAuftrSuchen.TestAktiverAuftragWirdAuf1Gesetzt;
var
	Ergebnis: TAuftrSuchenTestResult;
begin
	SetUp;
	Config.SchiffTyp := '2';
	Config.A_Auftr_vb := 5;
	Config.B_Auftr_vb := 5;

	Ergebnis := AuftrSuchenFuerTest(Config);

	AssertEquals('Aktiver Auftrag soll 1 sein',
		1, Ergebnis.W_Aktiv);
end;

procedure TTestAuftrSuchen.TestMaximaleAuftragsanzahlWirdAuf4Gesetzt;
var
	Ergebnis: TAuftrSuchenTestResult;
begin
	SetUp;
	Config.SchiffTyp := '2';
	Config.A_Auftr_vb := 5;
	Config.B_Auftr_vb := 5;

	Ergebnis := AuftrSuchenFuerTest(Config);

	AssertEquals('Maximale Auftragsanzahl soll 4 sein',
		4, Ergebnis.W_Max);
end;

procedure TTestAuftrSuchen.TestNurEinAuftragVerfuegbar;
var
	Ergebnis: TAuftrSuchenTestResult;
	i: Integer;
begin
	SetUp;
	Config.SchiffTyp := '1';
	Config.A_Auftr_vb := 2;
	Config.B_Auftr_vb := 2;

	with Config.A_Auftraege[1] do begin
		startsek := 10;
		startort := 'Spaceport A';
		zielsek := 30;
		zielort := 'Spaceport B';
		ladung := 'Gold';
		lohn := 100;
	end;

	Ergebnis := AuftrSuchenFuerTest(Config);

	for i := 1 to 4 do
	begin
		AssertEquals('Es soll nur Auftrag 1 ausgewaehlt werden',
			1, Ergebnis.Auftraege[i].Nr);

		AssertEquals('Startort muss Spaceport A sein',
			'Spaceport A', Ergebnis.Auftraege[i].Startort);

		AssertEquals('Zielort muss Spaceport B sein',
			'Spaceport B', Ergebnis.Auftraege[i].Zielort);
	end;
end;

procedure TTestAuftrSuchen.TestMehrAlsVierAuftraegeVerfuegbar;
var
	Ergebnis: TAuftrSuchenTestResult;
	i, Nr: Integer;
begin
	SetUp;
	Config.SchiffTyp := '1';
	Config.A_Auftr_vb := 7;
	Config.B_Auftr_vb := 7;

	Ergebnis := AuftrSuchenFuerTest(Config);

	for i := 1 to 4 do
	begin
		Nr := Ergebnis.Auftraege[i].nr;

		AssertTrue('Auftragsnummer muss zwischen 1 und 6 liegen',
			(Nr >= 1) and (Nr <= 6));

		AssertEquals('Startsektor stimmt nicht',
			Config.A_Auftraege[Nr].startsek,
			Ergebnis.Auftraege[i].startsek);

		AssertEquals('Startort stimmt nicht',
			Config.A_Auftraege[Nr].startort,
			Ergebnis.Auftraege[i].startort);

		AssertEquals('Zielsektor stimmt nicht',
			Config.A_Auftraege[Nr].zielsek,
			Ergebnis.Auftraege[i].zielsek);

		AssertEquals('Zielort stimmt nicht',
			Config.A_Auftraege[Nr].zielort,
			Ergebnis.Auftraege[i].zielort);

		AssertEquals('Ladung stimmt nicht',
			Config.A_Auftraege[Nr].ladung,
			Ergebnis.Auftraege[i].ladung);

		AssertEquals('Lohn stimmt nicht',
			Config.A_Auftraege[Nr].lohn,
			Ergebnis.Auftraege[i].lohn);
	end;

	AssertEquals('Aktiver Auftrag muss 1 sein',
		1, Ergebnis.W_Aktiv);

	AssertEquals('Maximale Auftragsanzahl muss 4 sein',
		4, Ergebnis.W_Max);
end;

procedure TTestAuftrSuchen.TestLeererAuftrag;
var
  Ergebnis: TAuftrSuchenTestResult;
  i, Nr: Integer;
begin
  SetUp;
  Config.SchiffTyp := '1';
  Config.A_Auftr_vb := 2;
  Config.B_Auftr_vb := 2;

  with Config.A_Auftraege[1] do
  begin
    startsek := 0;
    startort := '';
    zielsek := 0;
    zielort := '';
    ladung := '';
    lohn := 0;
  end;

  Ergebnis := AuftrSuchenFuerTest(Config);

  for i := 1 to 4 do
  begin
    Nr := Ergebnis.Auftraege[i].nr;

    AssertEquals('Es muss Auftrag 1 ausgewählt werden',
      1, Nr);

    AssertEquals('Startsektor muss 0 sein',
      0, Ergebnis.Auftraege[i].startsek);

    AssertEquals('Startort muss leer sein',
      '', Ergebnis.Auftraege[i].startort);

    AssertEquals('Zielsektor muss 0 sein',
      0, Ergebnis.Auftraege[i].zielsek);

    AssertEquals('Zielort muss leer sein',
      '', Ergebnis.Auftraege[i].zielort);

    AssertEquals('Ladung muss leer sein',
      '', Ergebnis.Auftraege[i].ladung);

    AssertEquals('Lohn muss 0 sein',
      0, Ergebnis.Auftraege[i].lohn);
  end;
end;

procedure TTestAuftrSuchen.TestNegativerLohn;
var
  Ergebnis: TAuftrSuchenTestResult;
  i, Nr: Integer;
begin
  SetUp;
  Config.SchiffTyp := '1';
  Config.A_Auftr_vb := 2;
  Config.B_Auftr_vb := 2;

  with Config.A_Auftraege[1] do
  begin
    startsek := 10;
    startort := 'Spaceport A';
    zielsek := 30;
    zielort := 'Spaceport B';
    ladung := 'Gold';
    lohn := -5000;
  end;

  Ergebnis := AuftrSuchenFuerTest(Config);

  for i := 1 to 4 do
  begin
    Nr := Ergebnis.Auftraege[i].nr;


    AssertEquals('Negativer Lohn muss unveraendert übernommen werden',
      -5000, Ergebnis.Auftraege[i].lohn);
  end;
end;

procedure TTestAuftrSuchen.TestIdentischerStartUndZielort;
var
  Ergebnis: TAuftrSuchenTestResult;
  i, Nr: Integer;
begin
  SetUp;
  Config.SchiffTyp := '1';
  Config.A_Auftr_vb := 2;
  Config.B_Auftr_vb := 2;

  with Config.A_Auftraege[1] do
  begin
    startsek := 10;
    startort := 'Spaceport A';
    zielsek := 10;
    zielort := 'Spaceport A';
    ladung := 'Gold';
    lohn := 100;
  end;

  Ergebnis := AuftrSuchenFuerTest(Config);

  for i := 1 to 4 do
  begin
    Nr := Ergebnis.Auftraege[i].nr;

    AssertEquals('Startort stimmt nicht',
      'Spaceport A', Ergebnis.Auftraege[i].startort);

    AssertEquals('Zielort muss identisch zum Startort sein',
      Ergebnis.Auftraege[i].startort,
      Ergebnis.Auftraege[i].zielort);

    AssertEquals('Startsektor muss identisch zum Zielsektor sein',
      Ergebnis.Auftraege[i].startsek,
      Ergebnis.Auftraege[i].zielsek);
  end;
end;

procedure TTestAuftrSuchen.TestKeineAuftraege;
var
  Ergebnis: TAuftrSuchenTestResult;
  i, Nr: Integer;
begin
  Config.SchiffTyp := '1';
  Config.A_Auftr_vb := 2;
  Config.B_Auftr_vb := 2;

  Ergebnis := AuftrSuchenFuerTest(Config);

  for i := 1 to 4 do
  begin
	AssertEquals('Es soll kein Auftrag gefunden werden', Ergebnis.Auftraege[i].startort, '');
  end;
end;

initialization
	RegisterTest(TTestAuftrSuchen);

end.