unit ClientEntladenTest;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Forms, StdCtrls, ExtCtrls, fpcunit, testregistry, clientunit;

type
  TEntladenTest = class(TTestCase)
  private
    FTestDirectory: string;
    FPreviousServerPath: string;
    FPreviousSchiff: Dock;
    FPreviousSektor: Byte;
    FPreviousEreignVB: Integer;
    FPreviousEreigAkt: Integer;
    FPreviousEreign1: ereign;
    FPreviousEreign2: ereign;
    FPreviousBServerDa: Boolean;
    FPreviousRandSeed: LongInt;
    FPreviousClientForm: TClientForm;
    FPreviousAAuftrag: auftr;
    FPreviousBAuftrag: auftr;
    FTestForm: TClientForm;
    procedure PrepareOrder(const ShipType: string; const LegalOrder: Boolean;
      const TargetSector: Byte; const Wage: LongInt; const Cost: LongInt);
    procedure RunUnload;
    function DataFileName: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestInitFalseReturnsOneWithoutChangingShip;
    procedure TestLegalOrderTypeOneUnloadsAtDestination;
    procedure TestLegalOrderOtherTypeUnloadsAtDestination;
    procedure TestIllegalOrderTypeOneUnloadsAtDestination;
    procedure TestIllegalOrderOtherTypeUnloadsAtDestination;
    procedure TestLegalOrderAtWrongSectorKeepsCargoAndBalance;
    procedure TestIllegalOrderAtWrongSectorKeepsCargoAndBalance;
    procedure TestEventCostEqualToWageCreditsDoNotChange;
    procedure TestEventCostGreaterThanWageReducesCredits;
  end;

implementation

procedure TEntladenTest.SetUp;
var
  Guid: TGUID;
begin
  inherited SetUp;
  FPreviousServerPath := ServerPath;
  FPreviousSchiff := Schiff;
  FPreviousSektor := Sektor;
  FPreviousEreignVB := Ereign_vb;
  FPreviousEreigAkt := Ereig_Akt;
  FPreviousEreign1 := Ereignis[1];
  FPreviousEreign2 := Ereignis[2];
  FPreviousBServerDa := BServerDa;
  FPreviousRandSeed := RandSeed;
  FPreviousClientForm := ClientForm;
  FPreviousAAuftrag := A_Auftr[1];
  FPreviousBAuftrag := B_Auftr[1];

  if CreateGUID(Guid) <> 0 then
    Fail('Could not create a temporary test directory');
  FTestDirectory := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'EntladenTest_' + GUIDToString(Guid);
  if not ForceDirectories(FTestDirectory + PathDelim + 'info') then
    Fail('Could not create the temporary test directory');

  ServerPath := FTestDirectory;
  BServerDa := False;
  Sektor := 2;
  Ereign_vb := 2;
  Ereig_Akt := 0;
  RandSeed := 424242;
  Ereignis[1].was := 'Testereignis';
  Ereignis[1].defekt := 'Kein Defekt';
  Ereignis[1].kosten := 20;
  Ereignis[2].was := 'Nicht ausgewaehlt';
  Ereignis[2].defekt := 'Nicht ausgewaehlt';
  Ereignis[2].kosten := 999;

  FillChar(Schiff, SizeOf(Schiff), 0);
  Schiff.Nr := 142;
  Schiff.Captain := 'Testpilot';
  Schiff.Typ := '1';
  Schiff.Guthaben := 1000;
  Schiff.Legal := 1;
  Schiff.LadLegal := 'ja';
  Schiff.Illegal := 1;
  Schiff.LadIlleg := 'ja';
  A_Auftr[1].Zielsek := 2;
  A_Auftr[1].Zielort := 'Ziel A';
  A_Auftr[1].Lohn := 100;
  B_Auftr[1].Zielsek := 2;
  B_Auftr[1].Zielort := 'Ziel B';
  B_Auftr[1].Lohn := 100;

  FTestForm := TClientForm.CreateNew(nil);
  FTestForm.M_BeEntl := TMemo.Create(FTestForm);
  FTestForm.M_Info := TMemo.Create(FTestForm);
  FTestForm.M_Schiff1 := TMemo.Create(FTestForm);
  FTestForm.M_Schiff2 := TMemo.Create(FTestForm);
  FTestForm.P_BeEntl := TPanel.Create(FTestForm);
  FTestForm.P_Schiff := TPanel.Create(FTestForm);
  ClientForm := FTestForm;
end;

procedure TEntladenTest.TearDown;
var
  FileName: string;
begin
  FileName := DataFileName;
  if FileExists(FileName) then DeleteFile(FileName);
  FileName := FTestDirectory + PathDelim + 'Log_142.txt';
  if FileExists(FileName) then DeleteFile(FileName);
  FileName := FTestDirectory + PathDelim + 'info' + PathDelim + 'Dat_142.txt';
  if FileExists(FileName) then DeleteFile(FileName);
  RemoveDir(FTestDirectory + PathDelim + 'info');
  RemoveDir(FTestDirectory);

  ServerPath := FPreviousServerPath;
  Schiff := FPreviousSchiff;
  Sektor := FPreviousSektor;
  Ereign_vb := FPreviousEreignVB;
  Ereig_Akt := FPreviousEreigAkt;
  Ereignis[1] := FPreviousEreign1;
  Ereignis[2] := FPreviousEreign2;
  BServerDa := FPreviousBServerDa;
  RandSeed := FPreviousRandSeed;
  A_Auftr[1] := FPreviousAAuftrag;
  B_Auftr[1] := FPreviousBAuftrag;
  ClientForm := FPreviousClientForm;
  FreeAndNil(FTestForm);
  inherited TearDown;
end;

function TEntladenTest.DataFileName: string;
begin
  Result := FTestDirectory + PathDelim + 'Dat_142.txt';
end;

procedure TEntladenTest.PrepareOrder(const ShipType: string;
  const LegalOrder: Boolean; const TargetSector: Byte; const Wage: LongInt;
  const Cost: LongInt);
begin
  Schiff.Typ := ShipType;
  Schiff.Guthaben := 1000;
  Schiff.Legal := 1;
  Schiff.Illegal := 1;
  Schiff.LadLegal := 'ja';
  Schiff.LadIlleg := 'ja';
  if LegalOrder then
    Sektor := 2
  else
    Sektor := 5;

  if ShipType = '1' then
  begin
    A_Auftr[1].Zielsek := TargetSector;
    A_Auftr[1].Lohn := Wage;
  end
  else
  begin
    B_Auftr[1].Zielsek := TargetSector;
    B_Auftr[1].Lohn := Wage;
  end;
  Ereignis[1].kosten := Cost;
end;

procedure TEntladenTest.RunUnload;
begin
  AssertEquals('Entladen returns success', 1, Entladen(True));
end;

procedure TEntladenTest.TestInitFalseReturnsOneWithoutChangingShip;
begin
  Schiff.Guthaben := 4321;
  AssertEquals('Return value', 1, Entladen(False));
  AssertEquals('Credits remain unchanged', 4321, Schiff.Guthaben);
  AssertEquals('Legal order remains unchanged', 1, Schiff.Legal);
  AssertEquals('Illegal order remains unchanged', 1, Schiff.Illegal);
end;

procedure TEntladenTest.TestLegalOrderTypeOneUnloadsAtDestination;
begin
  PrepareOrder('1', True, 2, 100, 20);
  RunUnload;
  AssertEquals('Credits include wage minus event cost', 1080, Schiff.Guthaben);
  AssertEquals('Legal order is cleared', 0, Schiff.Legal);
  AssertEquals('Legal cargo is cleared', 'nein', Schiff.LadLegal);
  AssertEquals('Illegal order is cleared too', 0, Schiff.Illegal);
  AssertEquals('Illegal cargo is cleared too', 'nein', Schiff.LadIlleg);
  AssertTrue('Updated ship file is written', FileExists(DataFileName));
  AssertEquals('Destination is displayed', AnsiToUTF8('Willkommen in Ziel A'),
    ClientForm.M_BeEntl.Lines[0]);
end;

procedure TEntladenTest.TestLegalOrderOtherTypeUnloadsAtDestination;
begin
  PrepareOrder('2', True, 2, 100, 20);
  RunUnload;
  AssertEquals('Credits include wage minus event cost', 1080, Schiff.Guthaben);
  AssertEquals('Legal order is cleared', 0, Schiff.Legal);
  AssertEquals('Destination uses B order', AnsiToUTF8('Willkommen in Ziel B'),
    ClientForm.M_BeEntl.Lines[0]);
end;

procedure TEntladenTest.TestIllegalOrderTypeOneUnloadsAtDestination;
begin
  PrepareOrder('1', False, 5, 100, 20);
  RunUnload;
  AssertEquals('Credits include wage minus event cost', 1080, Schiff.Guthaben);
  AssertEquals('Illegal order is cleared', 0, Schiff.Illegal);
  AssertEquals('Illegal cargo is cleared', 'nein', Schiff.LadIlleg);
  AssertEquals('Destination is displayed', AnsiToUTF8('Willkommen in Ziel A'),
    ClientForm.M_BeEntl.Lines[0]);
end;

procedure TEntladenTest.TestIllegalOrderOtherTypeUnloadsAtDestination;
begin
  PrepareOrder('2', False, 5, 100, 20);
  RunUnload;
  AssertEquals('Credits include wage minus event cost', 1080, Schiff.Guthaben);
  AssertEquals('Illegal order is cleared', 0, Schiff.Illegal);
  AssertEquals('Destination uses B order', AnsiToUTF8('Willkommen in Ziel B'),
    ClientForm.M_BeEntl.Lines[0]);
end;

procedure TEntladenTest.TestLegalOrderAtWrongSectorKeepsCargoAndBalance;
begin
  PrepareOrder('1', True, 3, 100, 20);
  RunUnload;
  AssertEquals('Credits are unchanged', 1000, Schiff.Guthaben);
  AssertEquals('Order is unchanged', 1, Schiff.Legal);
  AssertEquals('Message names the destination',
    AnsiToUTF8('Bitte fliegen Sie zum Entladen nach Ziel A'),
    ClientForm.M_BeEntl.Lines[0]);
  AssertEquals('Destination sector is displayed', AnsiToUTF8('im Sektor 3'),
    ClientForm.M_BeEntl.Lines[1]);
end;

procedure TEntladenTest.TestIllegalOrderAtWrongSectorKeepsCargoAndBalance;
begin
  PrepareOrder('1', False, 6, 100, 20);
  RunUnload;
  AssertEquals('Credits are unchanged', 1000, Schiff.Guthaben);
  AssertEquals('Order is unchanged', 1, Schiff.Illegal);
  AssertEquals('Message names the destination',
    AnsiToUTF8('Bitte fliegen Sie zum Entladen nach Ziel A'),
    ClientForm.M_BeEntl.Lines[0]);
  AssertEquals('Destination sector is displayed', AnsiToUTF8('im Sektor 6'),
    ClientForm.M_BeEntl.Lines[1]);
end;

procedure TEntladenTest.TestEventCostEqualToWageCreditsDoNotChange;
begin
  PrepareOrder('1', True, 2, 100, 100);
  RunUnload;
  AssertEquals('Zero net wage leaves credits unchanged', 1000, Schiff.Guthaben);
  AssertEquals('Order is cleared', 0, Schiff.Legal);
end;

procedure TEntladenTest.TestEventCostGreaterThanWageReducesCredits;
begin
  PrepareOrder('1', True, 2, 100, 120);
  RunUnload;
  AssertEquals('Negative net wage reduces credits', 980, Schiff.Guthaben);
  AssertEquals('Order is cleared', 0, Schiff.Legal);
end;

initialization
  RegisterTest(TEntladenTest);

end.

