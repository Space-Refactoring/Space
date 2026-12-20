
unit TestAuftrAnz;

{$mode objfpc}{$H+}

interface

uses
  Classes, fpcunit, testregistry, clientunit, Forms, ExtCtrls, StdCtrls;

type
  TTestAuftrAnz = class(TTestCase)
  private
    FPreviousWAktiv: Integer;
    FPreviousWMax: Integer;
    FPreviousWAuftr: array[1..4] of wauftr;
    FPreviousBef: char;

    procedure SetzeAuftrag (
    var Auftrag: wauftr;
    StartSektor: Integer;
    StartOrt: string;
    ZielSektor: Integer;
    ZielOrt: string;
    Ladung: string;
    Lohn: Integer;
    Nr: LongInt);

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure TestInitialisierung;

    procedure TestEingabeEnterWAktivOk;
    procedure TestEingabeEnterWAktivZuKlein;
    procedure TestEingabeEnterWAktivZuHoch;
    procedure TestEingabeLinksRand;
    procedure TestEingabeLinksNichtRand;
    procedure TestEingabeRechtsRand;
    procedure TestEingabeRechtsNichtRand;
    procedure TestEingabeUngewoehnlich;

    procedure TestPruefungWAktivOk;
    procedure TestPruefungsWAktivNull;
    procedure TestPruefungsWAktivZuHoch;

    procedure TestAnzeigeAuftragsInformationen;
    procedure TestAnzeigeAuftragAngenommen;
    procedure TestAnzeigeIndikatorLinks;
    procedure TestAnzeigeIndikatorRechts;
    procedure TestAnzeigeIndikatorBeide;
    procedure TestAnzeigeIndikatorKeine;
  end;

implementation

procedure TTestAuftrAnz.SetUp;
begin
  inherited SetUp;

  // Urspruengliche Werte sichern
  FPreviousWAktiv := W_Aktiv;
  FPreviousWMax := W_Max;
  FPreviousWAuftr := W_Auftr;
  FPreviousBef := Bef;

  // Standardwerte
  W_Aktiv := 1;
  W_Max := 4;

  SetzeAuftrag(W_Auftr[1], 10, 'Spaceport A', 30, 'Spaceport B', 'Gold', 100, 1);

  ClientForm := TClientForm.CreateNew(nil);
  ClientForm.M_Info := TMemo.Create(ClientForm);
  ClientForm.M_Auftrag := TMemo.Create(ClientForm);
  ClientForm.P_Auftrag := TPanel.Create(ClientForm);
  ClientForm.L_Links := TLabel.Create(ClientForm);
  ClientForm.L_Rechts := TLabel.Create(ClientForm);
end;

procedure TTestAuftrAnz.TearDown;
begin
  ClientForm.Free;
  ClientForm := nil;

  W_Aktiv := FPreviousWAktiv;
  W_Max := FPreviousWMax;
  W_Auftr := FPreviousWAuftr;
  Bef := FPreviousBef;

  inherited TearDown;
end;

procedure TTestAuftrAnz.SetzeAuftrag (
var Auftrag: wauftr;
StartSektor: Integer;
StartOrt: string;
ZielSektor: Integer;
ZielOrt: string;
Ladung: string;
Lohn: Integer;
Nr: LongInt);
begin
  Auftrag.startsek := StartSektor;
  Auftrag.startort := StartOrt;
  Auftrag.zielsek := ZielSektor;
  Auftrag.zielort := ZielOrt;
  Auftrag.ladung := Ladung;
  Auftrag.lohn := Lohn;
  Auftrag.Nr := Nr;
end;

procedure TTestAuftrAnz.TestInitialisierung;
begin
  AuftrAnz(true);

  AssertEquals('Hinweistext muss korrekt gesetzt werden',
  'Bitte waehlen Sie einen Auftrag ...', ClientForm.M_Info.Text);
  AssertTrue('P_Auftrag muss visible sein', ClientForm.P_Auftrag.visible);
end;

procedure TTestAuftrAnz.TestEingabeEnterWAktivOk;
begin
  Bef := #$0d;
  AssertEquals('Die Funktion soll 1 zurueckgeben',
  1, AuftrAnz(false));
end;

procedure TTestAuftrAnz.TestEingabeEnterWAktivZuKlein;
begin
  Bef := #$0d;
  W_Aktiv := 0;
  AssertEquals('Die Funktion soll 0 zurueckgeben',
  0, AuftrAnz(false));
end;

procedure TTestAuftrAnz.TestEingabeEnterWAktivZuHoch;
begin
  Bef := #$0d;
  W_Aktiv := 5;
  AssertEquals('Die Funktion soll 0 zurueckgeben',
  0, AuftrAnz(false));
end;

procedure TTestAuftrAnz.TestEingabeLinksRand;
begin
  Bef := #$25;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll 1 sein',
  1, W_Aktiv);
end;

procedure TTestAuftrAnz.TestEingabeLinksNichtRand;
begin
  Bef := #$25;
  W_Aktiv := 3;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll 2 sein',
  2, W_Aktiv);
end;

procedure TTestAuftrAnz.TestEingabeRechtsRand;
begin
  Bef := #$27;
  W_Aktiv := 4;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll 4 sein',
  4, W_Aktiv);
end;

procedure TTestAuftrAnz.TestEingabeRechtsNichtRand;
begin
  Bef := #$27;
  W_Aktiv := 2;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll 3 sein',
  3, W_Aktiv);
end;

procedure TTestAuftrAnz.TestEingabeUngewoehnlich;
begin
  Bef := #$08;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll unveraendert (=1) sein',
  1, W_Aktiv);
end;

procedure TTestAuftrAnz.TestPruefungWAktivOk;
begin
  W_Aktiv := 2;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll unveraendert (=2) sein',
  2, W_Aktiv);
end;

procedure TTestAuftrAnz.TestPruefungsWAktivNull;
begin
  W_Aktiv := 0;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll auf 1 zurueckgesetzt sein',
  1, W_Aktiv);
end;

procedure TTestAuftrAnz.TestPruefungsWAktivZuHoch;
begin
  W_Aktiv := 5;
  AuftrAnz(false);
  AssertEquals('W_Aktiv soll auf 1 zurueckgesetzt sein',
  1, W_Aktiv);
end;

procedure TTestAuftrAnz.TestAnzeigeAuftragsInformationen;
begin
  AuftrAnz(false);

  AssertEquals('Kopfzeile soll richtigen Auftrag zeigen',
  'Auftrag 1 von 4', ClientForm.M_Auftrag.Lines[2]);

  AssertEquals('Richtige Auftragsnummer soll gezeigt werden',
  'Nr.: 1', ClientForm.M_Auftrag.Lines[4]);

  AssertEquals('Korrekte Fracht soll gezeigt werden',
  'Gold', ClientForm.M_Auftrag.Lines[5]);

  AssertEquals('Korrekter Startort und Startsektor sollen gezeigt werden',
  'Von Spaceport A in Sektor 10', ClientForm.M_Auftrag.Lines[6]);

  AssertEquals('Korrekter Zielort und Zielsektor sollen gezeigt werden',
  'Nach Spaceport B in Sektor 30', ClientForm.M_Auftrag.Lines[7]);

  AssertEquals('Korrekter Lohn soll gezeigt werden',
  '100 Credits', ClientForm.M_Auftrag.Lines[9]);
end;

procedure TTestAuftrAnz.TestAnzeigeAuftragAngenommen;
begin
  Bef := #$0d;
  AuftrAnz(false);

  AssertEquals('Caption Links soll ! zeigen',
  '!', ClientForm.L_Links.Caption);
  AssertEquals('Caption Rechts soll ! zeigen',
  '!', ClientForm.L_Rechts.Caption);
end;

procedure TTestAuftrAnz.TestAnzeigeIndikatorLinks;
begin
  W_Aktiv := 4;
  AuftrAnz(false);
  AssertEquals('Caption Links soll < zeigen',
  '<', ClientForm.L_Links.Caption);
end;

procedure TTestAuftrAnz.TestAnzeigeIndikatorRechts;
begin
  AuftrAnz(false);
  AssertEquals('Caption Rechts soll > zeigen',
  '>', ClientForm.L_Rechts.Caption);
end;

procedure TTestAuftrAnz.TestAnzeigeIndikatorBeide;
begin
  W_Aktiv := 2;
  AuftrAnz(false);
  AssertEquals('Caption Links soll < zeigen',
  '<', ClientForm.L_Links.Caption);
  AssertEquals('Caption Rechts soll > zeigen',
  '>', ClientForm.L_Rechts.Caption);
end;

procedure TTestAuftrAnz.TestAnzeigeIndikatorKeine;
begin
  W_Max := 1;
  AuftrAnz(false);
  AssertEquals('Caption Links soll nichts zeigen',
  ' ', ClientForm.L_Links.Caption);
  AssertEquals('Caption Rechts soll nichts zeigen',
  ' ', ClientForm.L_Rechts.Caption);
end;

initialization
  RegisterTest(TTestAuftrAnz);
end.
