unit Datenspeicherung;

{$MODE Delphi}

interface

type
  TCodeUse = array[1..500] of Boolean;

var
  Ausf: Text;                         { filediskriptor        }
  ServerPath: string;                                                           //  Pfad des Serververzeichnisses
  BServerPath: string;                                                          //  Pfad des Serververzeichnisses
  BServerDa: Boolean;                   //  2. Server da
  Sektor: Byte;                         { Sektor des Rechners }
  A_Code_vb: Integer;                    { Codeliste voll bis ... }
  B_Code_vb: Integer;                    { Codeliste voll bis ... }
  ACodeUse: TCodeUse;
  BCodeUse: TCodeUse;

procedure AUseSchreiben;
procedure BUseSchreiben;

implementation

uses
  SysUtils;

procedure UseFlagsSchreiben(const CodeUse: TCodeUse; Anzahl: Integer);
var
  CodeIndex: Word;
begin
  {$I-}
  Rewrite(Ausf);
  {$I+}
  if IOResult = 0 then
  begin
    for CodeIndex := 1 to Anzahl do
      if CodeUse[CodeIndex] then
        WriteLn(Ausf, 'true')
      else
        WriteLn(Ausf, 'false');
    Close(Ausf);
  end;
end;

procedure AUseSchreiben;                                                         //  Use-Flags schreiben
var
  Dateiname: string;
  IllegalerSektor: Boolean;
begin
  IllegalerSektor := (Sektor >= 5) and (Sektor <= 7);
  Dateiname := '\' + IntToStr(Sektor) + '_CA_use.txt';

  if IllegalerSektor then
  begin
    Assign(Ausf, ServerPath + Dateiname);
    UseFlagsSchreiben(ACodeUse, A_Code_vb);
  end;

  if BServerDa then
  begin
    if IllegalerSektor then
      Assign(Ausf, BServerPath + Dateiname);
    UseFlagsSchreiben(ACodeUse, A_Code_vb);
  end;
end;

procedure BUseSchreiben;                                                         //  Use-Flags schreiben
var
  Dateiname: string;
begin
  if (Sektor >= 5) and (Sektor <= 7) then
  begin
    Dateiname := '\' + IntToStr(Sektor) + '_CB_use.txt';
    Assign(Ausf, ServerPath + Dateiname);
    UseFlagsSchreiben(BCodeUse, B_Code_vb);

    if BServerDa then
    begin
      Assign(Ausf, BServerPath + Dateiname);
      UseFlagsSchreiben(BCodeUse, B_Code_vb);
    end;
  end;
end;

end.
