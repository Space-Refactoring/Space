unit datenspeicherung;

{$MODE Delphi}

interface

type
  TCodeUse = array[1..500] of boolean;

var
  ausf: text;                         { filediskriptor        }
  ServerPath: string;                                                           //  Pfad des Serververzeichnisses
  BServerPath: string;                                                          //  Pfad des Serververzeichnisses
  BServerDa: boolean;                   //  2. Server da
  Sektor: byte;                         { Sektor des Rechners }
  A_Code_vb: integer;                    { Codeliste voll bis ... }
  B_Code_vb: integer;                    { Codeliste voll bis ... }
  ACodeUse: TCodeUse;
  BCodeUse: TCodeUse;

procedure AUseSchreiben;
procedure BUseSchreiben;

implementation

uses
  SysUtils;

procedure UseFlagsSchreiben(const CodeUse: TCodeUse; Anzahl: integer);
var
  nr: word;
begin
  {$I-}
  rewrite(ausf);
  {$I+}
  if IOResult = 0 then
  begin
    for nr := 1 to Anzahl do
      if CodeUse[nr] then
        writeln(ausf, 'true')
      else
        writeln(ausf, 'false');
    close(ausf);
  end;
end;

procedure AUseSchreiben;                                                         //  Use-Flags schreiben
var
  Dateiname: string;
  IllegalerSektor: boolean;
begin
  IllegalerSektor := (Sektor >= 5) and (Sektor <= 7);
  Dateiname := '\' + IntToStr(Sektor) + '_CA_use.txt';

  if IllegalerSektor then
  begin
    assign(ausf, ServerPath + Dateiname);
    UseFlagsSchreiben(ACodeUse, A_Code_vb);
  end;

  if BServerDa then
  begin
    if IllegalerSektor then
      assign(ausf, BServerPath + Dateiname);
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
    assign(ausf, ServerPath + Dateiname);
    UseFlagsSchreiben(BCodeUse, B_Code_vb);

    if BServerDa then
    begin
      assign(ausf, BServerPath + Dateiname);
      UseFlagsSchreiben(BCodeUse, B_Code_vb);
    end;
  end;
end;

end.
