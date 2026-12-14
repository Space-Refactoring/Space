
unit TestSchiffsWerft;

{$mode objfpc}{$H+}

interface

uses
  fpcunit;

type
  TTestSchiffsWerft = class(TTestCase)
  private
    FServerPath: string;
    procedure SchiffVorbereiten;
    function MemoText: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure UpgradeBeiGueltigenVoraussetzungen;
    procedure UpgradeZiehtDenPreisAb;
    procedure UpgradeSetztAuftragsUndLadefelderZurueck;
    procedure UpgradeMitExaktAusreichendemGuthaben;
    procedure KeinUpgradeBeiZuWenigGuthaben;
    procedure KeinUpgradeWennLegalGeladen;
    procedure KeinUpgradeWennIllegalGeladen;
    procedure KeinUpgradeBeiLegalemAuftrag;
    procedure KeinUpgradeBeiIllegalemAuftrag;
    procedure KeinUpgradeBeiNichtLeeremSchiff;
    procedure SchiffTypZweiIstBereitsAktuell;
    procedure UnbekannterSchiffstypGiltAlsAktuell;
    procedure ErfolgreichesUpgradeSchreibtSchiffsdaten;
  end;

implementation

uses
  Classes, SysUtils, Forms, StdCtrls, testregistry, upgradeunit;

procedure TTestSchiffsWerft.SetUp;
begin
  inherited SetUp;
  Form1 := TForm1.CreateNew(nil);
  Form1.Memo1 := TMemo.Create(Form1);
  Form1.Memo1.Parent := Form1;
  Form1.Memo1.Visible := False;

  FServerPath := GetTempDir(False) + 'fpcunit_schiffswerft_' +
    IntToStr(GetTickCount64);

  ForceDirectories(FServerPath);
  ForceDirectories(FServerPath + '\info');

  ServerPath := FServerPath;
  Preis := 10000;
  Zeit := 0;
  SchiffVorbereiten;
end;

procedure TTestSchiffsWerft.TearDown;
begin
  DeleteFile(FServerPath + '\Dat_123.txt');
  DeleteFile(FServerPath + '\Log_123.txt');
  DeleteFile(FServerPath + '\info\Dat_123.txt');
  RemoveDir(FServerPath + '\info');
  RemoveDir(FServerPath);
  Form1.Free;
  Form1 := nil;
  inherited TearDown;
end;

procedure TTestSchiffsWerft.SchiffVorbereiten;
begin
  Schiff.Nr := 123;
  Schiff.Captain := 'TestCaptain';
  Schiff.Typ := '1';
  Schiff.Guthaben := 20000;
  Schiff.Legal := 0;
  Schiff.LadLegal := 'nein';
  Schiff.Illegal := 0;
  Schiff.LadIlleg := 'nein';
end;

function TTestSchiffsWerft.MemoText: string;
begin
  Result := Form1.Memo1.Lines.Text;
end;

procedure TTestSchiffsWerft.UpgradeBeiGueltigenVoraussetzungen;
begin
  SchiffsWerft;
  AssertEquals('Schiff wird Typ 2', '2', Schiff.Typ);
  AssertTrue('Erfolgsmeldung wird angezeigt',
    Pos('Ihr Schiff wurde auf den Typ 2 erweitert', MemoText) > 0);
end;

procedure TTestSchiffsWerft.UpgradeZiehtDenPreisAb;
begin
  SchiffsWerft;
  AssertEquals('Guthaben nach Upgrade', 10000, Schiff.Guthaben);
end;

procedure TTestSchiffsWerft.UpgradeSetztAuftragsUndLadefelderZurueck;
begin
  SchiffsWerft;
  AssertEquals('Legaler Auftrag bleibt/ist null', 0, Schiff.Legal);
  AssertEquals('Illegaler Auftrag bleibt/ist null', 0, Schiff.Illegal);
  AssertEquals('Legal-Ladeflag ist nein', 'nein', Schiff.LadLegal);
  AssertEquals('Illegal-Ladeflag ist nein', 'nein', Schiff.LadIlleg);
end;

procedure TTestSchiffsWerft.UpgradeMitExaktAusreichendemGuthaben;
begin
  Schiff.Guthaben := Preis;
  SchiffsWerft;
  AssertEquals('Typ 2 bei exakt passendem Guthaben', '2', Schiff.Typ);
  AssertEquals('Guthaben wird auf null reduziert', 0, Schiff.Guthaben);
end;

procedure TTestSchiffsWerft.KeinUpgradeBeiZuWenigGuthaben;
begin
  Schiff.Guthaben := Preis - 1;
  SchiffsWerft;
  AssertEquals('Typ bleibt 1', '1', Schiff.Typ);
  AssertEquals('Guthaben bleibt unverändert', Preis - 1, Schiff.Guthaben);
  AssertTrue('Geldmangel wird gemeldet',
    Pos('Sie haben nicht genug Geld', MemoText) > 0);
end;

procedure TTestSchiffsWerft.KeinUpgradeWennLegalGeladen;
begin
  Schiff.LadLegal := 'ja';
  SchiffsWerft;
  AssertEquals('Typ bleibt 1', '1', Schiff.Typ);
  AssertTrue('Leeres Schiff wird verlangt',
    Pos('Das Schiff muß leer sein', MemoText) > 0);
end;

procedure TTestSchiffsWerft.KeinUpgradeWennIllegalGeladen;
begin
  Schiff.LadIlleg := 'ja';
  SchiffsWerft;
  AssertEquals('Typ bleibt 1', '1', Schiff.Typ);
  AssertTrue('Leeres Schiff wird verlangt',
    Pos('Das Schiff muß leer sein', MemoText) > 0);
end;

procedure TTestSchiffsWerft.KeinUpgradeBeiLegalemAuftrag;
begin
  Schiff.Legal := 1;
  SchiffsWerft;
  AssertEquals('Typ bleibt 1', '1', Schiff.Typ);
  AssertTrue('Auftrag wird als Hindernis angezeigt',
    Pos('Bitte erledigen Sie erst den Auftrag', MemoText) > 0);
end;

procedure TTestSchiffsWerft.KeinUpgradeBeiIllegalemAuftrag;
begin
  Schiff.Illegal := 1;
  SchiffsWerft;
  AssertEquals('Typ bleibt 1', '1', Schiff.Typ);
  AssertTrue('Auftrag wird als Hindernis angezeigt',
    Pos('Bitte erledigen Sie erst den Auftrag', MemoText) > 0);
end;

procedure TTestSchiffsWerft.KeinUpgradeBeiNichtLeeremSchiff;
begin
  Schiff.LadLegal := 'ja';
  Schiff.Legal := 1;
  SchiffsWerft;
  AssertEquals('Typ bleibt 1', '1', Schiff.Typ);
  AssertTrue('Ladezustand hat Vorrang vor Auftrag',
    Pos('Das Schiff muß leer sein', MemoText) > 0);
  AssertTrue('Auftragsmeldung wird nicht ausgegeben',
    Pos('Bitte erledigen Sie erst den Auftrag', MemoText) = 0);
end;

procedure TTestSchiffsWerft.SchiffTypZweiIstBereitsAktuell;
begin
  Schiff.Typ := '2';
  SchiffsWerft;
  AssertEquals('Typ bleibt 2', '2', Schiff.Typ);
  AssertTrue('Aktueller Stand wird angezeigt',
    Pos('Ihr Schiff ist auf dem neuesten Stand', MemoText) > 0);
end;

procedure TTestSchiffsWerft.UnbekannterSchiffstypGiltAlsAktuell;
begin
  Schiff.Typ := 'X';
  SchiffsWerft;
  AssertEquals('Typ wird nicht verändert', 'X', Schiff.Typ);
  AssertTrue('Aktueller Stand wird angezeigt',
    Pos('Ihr Schiff ist auf dem neuesten Stand', MemoText) > 0);
end;

procedure TTestSchiffsWerft.ErfolgreichesUpgradeSchreibtSchiffsdaten;
var
  DataFile: TextFile;
  DataLine: string;
begin
  SchiffsWerft;
  AssertTrue('Datendatei wurde angelegt',
    FileExists(FServerPath + '\Dat_123.txt'));
  AssignFile(DataFile, FServerPath + '\Dat_123.txt');
  Reset(DataFile);
  try
    ReadLn(DataFile, DataLine);
    AssertEquals('Erster Datensatz ist Captain-Label', 'Captain', DataLine);
    ReadLn(DataFile, DataLine);
    AssertEquals('Captain wird gespeichert', 'TestCaptain', DataLine);
    ReadLn(DataFile, DataLine);
    AssertEquals('Schiffstyp-Label', 'Raumschiff', DataLine);
    ReadLn(DataFile, DataLine);
    AssertEquals('Neuer Typ wird gespeichert', '2', DataLine);
  finally
    CloseFile(DataFile);
  end;
end;

initialization
  RegisterTest(TTestSchiffsWerft);

end.
