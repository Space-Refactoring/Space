unit TestSchiffsWerft;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, SchiffsWerftCore;

type
  TTestSchiffsWerft = class(TTestCase)
  private
    procedure PrepareValidShip;
    procedure AssertOutputContains(const AText: string);
    procedure AssertOutputDoesNotContain(const AText: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RejectsShipTypeOtherThanOne;
    procedure RejectsInsufficientBalance;
    procedure AcceptsBalanceExactlyEqualToPrice;
    procedure AcceptsBalanceGreaterThanPrice;
    procedure RejectsLegalCargo;
    procedure RejectsIllegalCargo;
    procedure RejectsBothCargoTypes;
    procedure RejectsPendingLegalOrder;
    procedure RejectsPendingIllegalOrder;
    procedure ChecksBalanceBeforeCargo;
    procedure ChecksCargoBeforeOrders;
    procedure SuccessfulUpgradeDeductsPriceAndChangesType;
    procedure SuccessfulUpgradeKeepsOrderAndCargoFieldsEmpty;
    procedure SuccessfulUpgradePersistsExactlyOnce;
    procedure PersistenceFailureKeepsChangedShipAndReportsError;
    procedure ZeroPriceStillPerformsUpgrade;
    procedure ShowsCurrentStatusForTypeTwo;
    procedure AlwaysShowsFarewell;
  end;

implementation

var
  OutputLines: TStringList;
  TestShip: TUpgradeSchiff;
  PersistResult: Byte;
  PersistCalls: Integer;
  LastError: string;

procedure CaptureText(const AText: string; AReplace: Boolean);
begin
  if AReplace then
    OutputLines.Clear;
  OutputLines.Add(AText);
end;

function PersistShip: Byte;
begin
  Inc(PersistCalls);
  Result := PersistResult;
end;

procedure CaptureError(const AMessage: string);
begin
  LastError := AMessage;
end;

procedure TTestSchiffsWerft.SetUp;
begin
  inherited SetUp;
  OutputLines := TStringList.Create;
  PersistResult := 1;
  PersistCalls := 0;
  LastError := '';
end;

procedure TTestSchiffsWerft.TearDown;
begin
  FreeAndNil(OutputLines);
  inherited TearDown;
end;

procedure TTestSchiffsWerft.PrepareValidShip;
begin
  FillChar(TestShip, SizeOf(TestShip), 0);
  TestShip.Nr := 123;
  TestShip.Captain := 'Testcaptain';
  TestShip.Typ := '1';
  TestShip.Guthaben := 15000;
  TestShip.Legal := 0;
  TestShip.LadLegal := 'nein';
  TestShip.Illegal := 0;
  TestShip.LadIlleg := 'nein';
end;

procedure TTestSchiffsWerft.AssertOutputContains(const AText: string);
begin
  AssertTrue('Ausgabe enthält nicht: ' + AText,
    OutputLines.IndexOf(AText) >= 0);
end;

procedure TTestSchiffsWerft.AssertOutputDoesNotContain(const AText: string);
begin
  AssertEquals('Ausgabe enthält unerwartet: ' + AText,
    -1, OutputLines.IndexOf(AText));
end;

procedure TTestSchiffsWerft.RejectsShipTypeOtherThanOne;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Typ := '2';
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Ihr Schiff ist auf dem neuesten Stand');
  AssertEquals(15000, TestShip.Guthaben);
  AssertEquals('2', TestShip.Typ);
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.RejectsInsufficientBalance;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Guthaben := 9999;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Sie haben nicht genug Geld');
  AssertOutputContains('für diesen Auftrag');
  AssertEquals(9999, TestShip.Guthaben);
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.AcceptsBalanceExactlyEqualToPrice;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Guthaben := 10000;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertEquals(0, TestShip.Guthaben);
  AssertEquals('2', TestShip.Typ);
  AssertEquals(1, PersistCalls);
end;

procedure TTestSchiffsWerft.AcceptsBalanceGreaterThanPrice;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Guthaben := 12500;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertEquals(2500, TestShip.Guthaben);
  AssertEquals('2', TestShip.Typ);
  AssertEquals(1, PersistCalls);
end;

procedure TTestSchiffsWerft.RejectsLegalCargo;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.LadLegal := 'ja';
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Das Schiff muß leer sein');
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.RejectsIllegalCargo;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.LadIlleg := 'ja';
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Das Schiff muß leer sein');
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.RejectsBothCargoTypes;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.LadLegal := 'ja';
  TestShip.LadIlleg := 'ja';
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Das Schiff muß leer sein');
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.RejectsPendingLegalOrder;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Legal := 1;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Bitte erledigen Sie erst den Auftrag');
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.RejectsPendingIllegalOrder;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Illegal := 1;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Bitte erledigen Sie erst den Auftrag');
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.ChecksBalanceBeforeCargo;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Guthaben := 1;
  TestShip.LadLegal := 'ja';
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Sie haben nicht genug Geld');
  AssertOutputDoesNotContain('Das Schiff muß leer sein');
end;

procedure TTestSchiffsWerft.ChecksCargoBeforeOrders;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.LadIlleg := 'ja';
  TestShip.Legal := 1;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Das Schiff muß leer sein');
  AssertOutputDoesNotContain('Bitte erledigen Sie erst den Auftrag');
end;

procedure TTestSchiffsWerft.SuccessfulUpgradeDeductsPriceAndChangesType;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertEquals(5000, TestShip.Guthaben);
  AssertEquals('2', TestShip.Typ);
end;

procedure TTestSchiffsWerft.SuccessfulUpgradeKeepsOrderAndCargoFieldsEmpty;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  { These values are required by the existing preconditions and are also
    retained by the successful upgrade. }
  TestShip.Legal := 0;
  TestShip.Illegal := 0;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertEquals(0, TestShip.Legal);
  AssertEquals('nein', TestShip.LadLegal);
  AssertEquals(0, TestShip.Illegal);
  AssertEquals('nein', TestShip.LadIlleg);
end;

procedure TTestSchiffsWerft.SuccessfulUpgradePersistsExactlyOnce;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertEquals(1, PersistCalls);
  AssertOutputContains('Ihr Schiff wurde auf den Typ 2 erweitert');
end;

procedure TTestSchiffsWerft.PersistenceFailureKeepsChangedShipAndReportsError;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  PersistResult := $ff;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertEquals(1, PersistCalls);
  AssertEquals('2', TestShip.Typ);
  AssertEquals(5000, TestShip.Guthaben);
  AssertEquals('Netzwerkfehler: Mitarbeiter verständigen', LastError);
  AssertOutputDoesNotContain('Ihr Schiff wurde auf den Typ 2 erweitert');
end;

procedure TTestSchiffsWerft.ZeroPriceStillPerformsUpgrade;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 0, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertEquals(15000, TestShip.Guthaben);
  AssertEquals('2', TestShip.Typ);
  AssertEquals(1, PersistCalls);
end;

procedure TTestSchiffsWerft.ShowsCurrentStatusForTypeTwo;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Typ := '2';
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Ihr Schiff ist auf dem neuesten Stand');
  AssertEquals(0, PersistCalls);
end;

procedure TTestSchiffsWerft.AlwaysShowsFarewell;
var
  Zeit: Byte;
begin
  PrepareValidShip;
  TestShip.Typ := '2';
  Zeit := 0;
  UpgradeSchiffsWerft(TestShip, 10000, Zeit, @CaptureText, @PersistShip, @CaptureError, nil);
  AssertOutputContains('Danke für Ihren Besuch');
  AssertOutputContains('und guten Flug');
  AssertEquals(3, Zeit);
  AssertEquals('Guten Tag Captain Testcaptain', OutputLines[2]);
end;

initialization
  RegisterTest(TTestSchiffsWerft);

end.
