unit SchiffsWerftCore;

{$mode objfpc}{$H+}

interface

type
  TUpgradeSchiff = record
    Nr: LongInt;
    Captain: string[40];
    Typ: string[10];
    Guthaben: LongInt;
    Legal: Integer;
    LadLegal: string[10];
    Illegal: Integer;
    LadIlleg: string[10];
  end;

  TWerftTextProc = procedure(const AText: string; AReplace: Boolean);
  TWerftPersistFunc = function: Byte;
  TWerftActionProc = procedure;
  TWerftErrorProc = procedure(const AMessage: string);

procedure UpgradeSchiffsWerft(var ASchiff: TUpgradeSchiff;
  APreis: LongInt; var AZeit: Byte; AText: TWerftTextProc;
  APersist: TWerftPersistFunc; AShowError: TWerftErrorProc;
  AShowMemo: TWerftActionProc);

implementation

procedure UpgradeSchiffsWerft(var ASchiff: TUpgradeSchiff;
  APreis: LongInt; var AZeit: Byte; AText: TWerftTextProc;
  APersist: TWerftPersistFunc; AShowError: TWerftErrorProc;
  AShowMemo: TWerftActionProc);
var
  Erg: Byte;
begin
  if Assigned(AText) then
    AText('Schiffswerft Andromeda', True);
  if Assigned(AText) then
    AText('', False);
  AZeit := 3;
  if Assigned(AShowMemo) then
    AShowMemo();
  if Assigned(AText) then
    AText('Guten Tag Captain ' + ASchiff.Captain, False);
  if Assigned(AText) then
    AText('', False);

  if ASchiff.Typ = '1' then
  begin
    if ASchiff.Guthaben >= APreis then
    begin
      if (ASchiff.LadLegal = 'nein') and (ASchiff.LadIlleg = 'nein') then
      begin
        if (ASchiff.Legal = 0) and (ASchiff.Illegal = 0) then
        begin
          ASchiff.Guthaben := ASchiff.Guthaben - APreis;
          ASchiff.Typ := '2';
          ASchiff.Legal := 0;
          ASchiff.LadLegal := 'nein';
          ASchiff.Illegal := 0;
          ASchiff.LadIlleg := 'nein';
          Erg := $ff;
          if Assigned(APersist) then
            Erg := APersist();
          if Erg = 1 then
          begin
            if Assigned(AText) then
              AText('Ihr Schiff wurde auf den Typ 2 erweitert', False);
          end
          else if Assigned(AShowError) then
            AShowError('Netzwerkfehler: Mitarbeiter verständigen');
        end
        else if Assigned(AText) then
          AText('Bitte erledigen Sie erst den Auftrag', False);
      end
      else if Assigned(AText) then
        AText('Das Schiff muß leer sein', False);
    end
    else if Assigned(AText) then
    begin
      AText('Sie haben nicht genug Geld', False);
      AText('für diesen Auftrag', False);
    end;
  end
  else if Assigned(AText) then
    AText('Ihr Schiff ist auf dem neuesten Stand', False);

  if Assigned(AText) then
  begin
    AText('', False);
    AText('Danke für Ihren Besuch', False);
    AText('und guten Flug', False);
  end;
end;

end.
