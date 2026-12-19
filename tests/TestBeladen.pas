unit TestBeladen;

{$mode objfpc}{$H+}

interface

uses
  Classes, ExtCtrls, Forms, StdCtrls, SysUtils,
  fpcunit, testregistry, clientunit;

type
  TTestBeladen = class(TTestCase)
  private
    FTestDirectory: string;
    FPreviousServerPath: string;
    FPreviousSchiff: Dock;
    FPreviousLegalOrder: auftr;
    FPreviousIllegalOrder: auftr;
    FPreviousSektor: Byte;
    FPreviousPrgwo: Byte;
    FPreviousBServerDa: Boolean;
    FPreviousMessageBoxFunction: TMessageBoxFunction;
    procedure RunScenario (CurrentSector: Byte; const ShipType: string;
    IsStartSector: Boolean);
    procedure PrepScenario (CurrentSector: Byte; const ShipType: string;
    IsStartSector: Boolean);
    procedure IsStartScenario (CurrentSector: Byte; const ShipType: string);
    procedure NotStartScenario (CurrentSector: Byte; const ShipType: string);
    procedure AssertNotLoaded (const StartLocation: string;
    StartSector: Byte; StatusLine: Integer);
    procedure AssertLoaded (const Cargo, Destination: string;
    DestinationSector: Byte; StatusLine: Integer);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestBeladenLegalerSektorStartsektorSchifflevel1;
    procedure TestBeladenLegalerSektorStartsektorSchifflevel2;
    procedure TestBeladenLegalerSektorNichtStartsektorSchifflevel1;
    procedure TestBeladenLegalerSektorNichtStartsektorSchifflevel2;
    procedure TestBeladenIllegalerSektorStartsektorSchifflevel1;
    procedure TestBeladenIllegalerSektorStartsektorSchifflevel2;
    procedure TestBeladenIllegalerSektorNichtStartsektorSchifflevel1;
    procedure TestBeladenIllegalerSektorNichtStartsektorSchifflevel2;
    procedure TestBeladenFehlerBeiServerkommunikation;
  end;

implementation

var
  MessageBoxWasShown: Boolean;
  MessageBoxText: string;

function CaptureMessageBox (Text, Caption: PChar; Flags: LongInt): Integer;
begin
  MessageBoxWasShown := True;
  MessageBoxText := StrPas(Text);
  Result := 1;
end;

procedure TTestBeladen.SetUp;
var
  Guid: TGUID;
begin
  inherited SetUp;
  FPreviousServerPath := ServerPath;
  FPreviousSchiff := Schiff;
  FPreviousLegalOrder := A_Auftr[1];
  FPreviousIllegalOrder := B_Auftr[1];
  FPreviousSektor := Sektor;
  FPreviousPrgwo := prgwo;
  FPreviousBServerDa := BServerDa;
  FPreviousMessageBoxFunction := MessageBoxFunction;

  if CreateGUID(Guid) <> 0 then
    Fail('Konnte kein temporaeres Testverzeichnis erzeugen');
  FTestDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'BeladenTest_' + GUIDToString(Guid);
  if not ForceDirectories(FTestDirectory) then
    Fail('Konnte temporaeres Testverzeichnis nicht anlegen');
  ServerPath := FTestDirectory;
  BServerDa := False;

  ClientForm := TClientForm.CreateNew(nil);
  ClientForm.P_BeEntl := TPanel.Create(ClientForm);
  ClientForm.P_BeEntl.Parent := ClientForm;
  ClientForm.P_Schiff := TPanel.Create(ClientForm);
  ClientForm.P_Schiff.Parent := ClientForm;
  ClientForm.M_BeEntl := TMemo.Create(ClientForm);
  ClientForm.M_BeEntl.Parent := ClientForm.P_BeEntl;
  ClientForm.M_Schiff1 := TMemo.Create(ClientForm);
  ClientForm.M_Schiff1.Parent := ClientForm.P_Schiff;
  ClientForm.M_Schiff2 := TMemo.Create(ClientForm);
  ClientForm.M_Schiff2.Parent := ClientForm.P_Schiff;
  ClientForm.M_Info := TMemo.Create(ClientForm);
  ClientForm.M_Info.Parent := ClientForm;
end;

procedure TTestBeladen.TearDown;
begin
  MessageBoxFunction := FPreviousMessageBoxFunction;
  ClientForm.Free;
  ClientForm := nil;
  SysUtils.DeleteFile(FTestDirectory + '\Dat_88.txt');
  SysUtils.DeleteFile(FTestDirectory + '\Log_88.txt');
  if DirectoryExists(FTestDirectory) then
    RemoveDir(FTestDirectory);

  ServerPath := FPreviousServerPath;
  Schiff := FPreviousSchiff;
  A_Auftr[1] := FPreviousLegalOrder;
  B_Auftr[1] := FPreviousIllegalOrder;
  Sektor := FPreviousSektor;
  prgwo := FPreviousPrgwo;
  BServerDa := FPreviousBServerDa;
  inherited TearDown;
end;

procedure TTestBeladen.RunScenario (CurrentSector: Byte;
const ShipType: string; IsStartSector: Boolean);
begin
  PrepScenario(CurrentSector, ShipType, IsStartSector);

  AssertEquals('Beladen-Rueckgabewert', 1, beladen(True));
  AssertTrue('Beladeanzeige ist sichtbar', ClientForm.P_BeEntl.Visible);

  if IsStartSector then
    IsStartScenario(CurrentSector, ShipType)
  else
    NotStartScenario(CurrentSector, ShipType);
end;

procedure TTestBeladen.PrepScenario (CurrentSector: Byte;
const ShipType: string; IsStartSector: Boolean);
var
  StartSector: Byte;
begin
  Sektor := CurrentSector;
  Schiff.Nr := 88;
  Schiff.Captain := 'Testkapitaen';
  Schiff.Typ := ShipType;
  Schiff.Guthaben := 100;
  Schiff.Legal := 1;
  Schiff.LadLegal := 'nein';
  Schiff.Illegal := 1;
  Schiff.LadIlleg := 'nein';

  StartSector := CurrentSector + 1;
  if IsStartSector then
    StartSector := CurrentSector;

  A_Auftr[1].startsek := StartSector;
  A_Auftr[1].startort := 'Legaler Start';
  A_Auftr[1].zielsek := 3;
  A_Auftr[1].zielort := 'Legales Ziel';
  A_Auftr[1].ladung := 'Legale Fracht';
  B_Auftr[1].startsek := StartSector;
  B_Auftr[1].startort := 'Illegaler Start';
  B_Auftr[1].zielsek := 7;
  B_Auftr[1].zielort := 'Illegales Ziel';
  B_Auftr[1].ladung := 'Illegale Fracht';
end;

procedure TTestBeladen.IsStartScenario (CurrentSector: Byte;
const ShipType: string);
begin
  if CurrentSector <= 4 then
  begin
    AssertEquals('Legaler Auftrag ist geladen', 'ja', Schiff.LadLegal);
    AssertEquals('Illegaler Auftrag bleibt unveraendert', 'nein',
    Schiff.LadIlleg);
    if ShipType = '1' then
      AssertLoaded(A_Auftr[1].ladung, A_Auftr[1].zielort,
      A_Auftr[1].zielsek, 1)
    else
      AssertLoaded(B_Auftr[1].ladung, B_Auftr[1].zielort,
      B_Auftr[1].zielsek, 1);
  end
  else begin
    AssertEquals('Illegaler Auftrag ist geladen', 'ja', Schiff.LadIlleg);
    AssertEquals('Legaler Auftrag bleibt unveraendert', 'nein',
    Schiff.LadLegal);
    if ShipType = '1' then
      AssertLoaded(A_Auftr[1].ladung, A_Auftr[1].zielort,
      A_Auftr[1].zielsek, 4)
    else
      AssertLoaded(B_Auftr[1].ladung, B_Auftr[1].zielort,
      B_Auftr[1].zielsek, 4);
  end;
end;

procedure TTestBeladen.NotStartScenario (CurrentSector: Byte;
const ShipType: string);
begin
  if CurrentSector <= 4 then
  begin
    AssertEquals('Legaler Auftrag bleibt unveraendert', 'nein',
    Schiff.LadLegal);
    if ShipType = '1' then
      AssertNotLoaded(A_Auftr[1].startort, A_Auftr[1].startsek, 1)
    else
      AssertNotLoaded(B_Auftr[1].startort, B_Auftr[1].startsek, 1);
  end
  else begin
    AssertEquals('Illegaler Auftrag bleibt unveraendert', 'nein',
    Schiff.LadIlleg);
    if ShipType = '1' then
      AssertNotLoaded(A_Auftr[1].startort, A_Auftr[1].startsek, 4)
    else
      AssertNotLoaded(B_Auftr[1].startort, B_Auftr[1].startsek, 4);
  end;
end;

procedure TTestBeladen.AssertNotLoaded (const StartLocation: string;
StartSector: Byte; StatusLine: Integer);
begin
  AssertEquals('Erster Hinweis auf den Startort',
  AnsiToUTF8('Bitte fliegen Sie zum Beladen nach ' + StartLocation),
  ClientForm.M_BeEntl.Lines[0]);
  AssertEquals('Hinweis auf den Startsektor',
  AnsiToUTF8('im Sektor ' + IntToStr(StartSector)),
  ClientForm.M_BeEntl.Lines[1]);
  AssertEquals('Schiffsdaten zeigen keine geladene Fracht',
  'Geladen: nein', ClientForm.M_Schiff2.Lines[StatusLine]);
end;

procedure TTestBeladen.AssertLoaded (const Cargo, Destination: string;
DestinationSector: Byte; StatusLine: Integer);
var
  I: Integer;
  FoundCargo: Boolean;
  FoundDestination: Boolean;
begin
  FoundCargo := False;
  FoundDestination := False;
  for I := 0 to ClientForm.M_BeEntl.Lines.Count - 1 do
  begin
    if Pos(AnsiToUTF8(Cargo), ClientForm.M_BeEntl.Lines[I]) > 0 then
      FoundCargo := True;
    if Pos(AnsiToUTF8(Destination + ' im Sektor ' +
    IntToStr(DestinationSector)), ClientForm.M_BeEntl.Lines[I]) > 0 then
      FoundDestination := True;
  end;
  AssertTrue('Beladeanzeige nennt die richtige Fracht', FoundCargo);
  AssertTrue('Beladeanzeige nennt den Zielort', FoundDestination);
  AssertEquals('Schiffsdaten zeigen geladene Fracht', 'Geladen: ja',
  ClientForm.M_Schiff2.Lines[StatusLine]);
end;

procedure TTestBeladen.TestBeladenLegalerSektorStartsektorSchifflevel1;
begin
  RunScenario(2, '1', True);
end;

procedure TTestBeladen.TestBeladenLegalerSektorStartsektorSchifflevel2;
begin
  RunScenario(2, '2', True);
end;

procedure TTestBeladen.TestBeladenLegalerSektorNichtStartsektorSchifflevel1;
begin
  RunScenario(2, '1', False);
end;

procedure TTestBeladen.TestBeladenLegalerSektorNichtStartsektorSchifflevel2;
begin
  RunScenario(2, '2', False);
end;

procedure TTestBeladen.TestBeladenIllegalerSektorStartsektorSchifflevel1;
begin
  RunScenario(5, '1', True);
end;

procedure TTestBeladen.TestBeladenIllegalerSektorStartsektorSchifflevel2;
begin
  RunScenario(5, '2', True);
end;

procedure TTestBeladen.TestBeladenIllegalerSektorNichtStartsektorSchifflevel1;
begin
  RunScenario(5, '1', False);
end;

procedure TTestBeladen.TestBeladenIllegalerSektorNichtStartsektorSchifflevel2;
begin
  RunScenario(5, '2', False);
end;

procedure TTestBeladen.TestBeladenFehlerBeiServerkommunikation;
var
  Ergebnis: Byte;
begin
  Sektor := 5;
  Schiff.Nr := 88;
  Schiff.Captain := 'Testkapitaen';
  Schiff.Typ := '2';
  Schiff.Guthaben := 100;
  Schiff.Illegal := 1;
  Schiff.Legal := 0;
  Schiff.LadIlleg := 'nein';
  Schiff.LadLegal := 'nein';
  B_Auftr[1].startsek := Sektor;
  B_Auftr[1].zielsek := 7;
  B_Auftr[1].zielort := 'Illegales Ziel';
  B_Auftr[1].ladung := 'Illegale Fracht';
  ServerPath := FTestDirectory + '\nicht_vorhanden';
  prgwo := 2;

  MessageBoxWasShown := False;
  MessageBoxText := '';
  MessageBoxFunction := @CaptureMessageBox;
  Ergebnis := beladen(True);

  AssertEquals('Rueckgabewert bei fehlgeschlagener Serverkommunikation',
  0, Ergebnis);
  AssertEquals('Programmablauf wird zurueckgesetzt', 0, prgwo);
  AssertEquals('Frachtstatus wird vor dem Schreibfehler gesetzt', 'ja',
  Schiff.LadIlleg);
  AssertTrue('Fehlermeldung wird angezeigt', MessageBoxWasShown);
  AssertEquals('Text der Fehlermeldung',
  'Netzwerkfehler: Mitarbeiter verstaendigen', MessageBoxText);
end;

initialization
  RegisterTest(TTestBeladen);

end.
