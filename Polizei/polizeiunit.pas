unit polizeiunit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ExtCtrls;

type

  { TPolizeiForm1 }

  TPolizeiForm1 = class(TForm)
    Edit1: TEdit;
    Image1: TImage;
    Label1: TLabel;
    Memo1: TMemo;
    Memo2: TMemo;
    procedure Edit1KeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormCreate (Sender: TObject);
    procedure FormKeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyPress (Sender: TObject; var Key: char);
    procedure GroupBox1Click (Sender: TObject);
    procedure Memo1Change (Sender: TObject);
    procedure Memo1KeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Memo2KeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Timer1Timer (Sender: TObject);
  private
    { private declarations }
  public
    { public declarations }
  end;

var
  PolizeiForm1: TPolizeiForm1;

type
  str10 = string[10];
  str20 = string[20];
  str40 = string[40];
  str80 = string[80];
  Dock = record                                                                 //  Angedocktes Schiff
    Nr: longint;
    Captain: str40;
    Typ: str10;
    Guthaben: longint;
    Legal: integer;
    LadLegal: str10;
    Illegal: integer;
    LadIlleg: str10;
  end;
var
  einn: string[30];                   { name der eingabedatei }
  einf: text;                         { filediskriptor        }
  ausn: string[30];                   { name der eingabedatei }
  ausf: text;                         { filediskriptor        }

  ProgrammPath: string;                                                         //  Pfad des Programm's
  ServerPath: string;                                                           //  Pfad des Serververzeichnisses
  Schiff: Dock;                       { Schiff das angelegt hat }
  bef: char;
  rfid: string;                     { Nr vom RFID }
  Strafe: longint;

procedure PrgPathLesen;
function datsc: byte;
function datle: byte;
procedure IniLesen;
procedure polizei;
procedure Tastenaw (Key: Word);

implementation

{$R *.lfm}

//******************************************************************************
procedure PrgPathLesen;
var  i, j: integer;
begin
  i := 0;                                                                    //  Anfang Programmname = 0
  ProgrammPath := ParamStr(0);                                               //  Pfad der programm EXE ermitteln
  for j := 1 to length(ProgrammPath) do
    if ProgrammPath[j] = '\' then i := j//? Anfang Dateiname
  //  Position im String merken
  //S Für alle Zeichen des Aufrufstrings
  //E Anfang Dateiname
  ;                                                                       //E S.: Für alle Zeichen des Aufrufstrings
  ProgrammPath := copy(ProgrammPath, 1, i);                                    //  Pfad ermitteln
end;
//******************************************************************************
function datsc: byte;                      {  Daten in Datei schreiben }
var
  erg: byte;                               { Ergebnis: 1 = OK; ff = Fehler }
begin
  erg := 1;                                   {  Noch kein Fehler }
  assign(ausf, ServerPath + '\Dat_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei schreiben }
  {$I-}
  rewrite(ausf);                            {  Auftragsdatei schreiben }
  {$I+}
  if IOResult = 0 then
  begin                {? Datei vorhanden }
    writeln(ausf, 'Captain');                {  Captain setzen }
    writeln(ausf, Schiff.Captain);
    writeln(ausf, 'Raumschiff');             {  Raumschiff setzen }
    writeln(ausf, Schiff.Typ);
    writeln(ausf, 'Guthaben');               {  Guthaben setzen }
    writeln(ausf, Schiff.Guthaben);
    writeln(ausf, 'Legaler Auftrag');        {  legalen Auftrag setzen }
    writeln(ausf, Schiff.Legal);
    writeln(ausf, 'Geladen?');               {  Geladen? }
    writeln(ausf, Schiff.LadLegal);
    writeln(ausf, 'Illegaler Auftrag');      {  ilegalen Auftrag setzen }
    writeln(ausf, Schiff.Illegal);
    writeln(ausf, 'Geladen?');               {  Geladen? }
    writeln(ausf, Schiff.LadIlleg);
    close(ausf);                            {  Datei schlieáen }

    assign(ausf, ServerPath + '\Log_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei schreiben }
    {$I-}
    append(ausf);                            {  Auftragsdatei schreiben }
    {$I+}
    if IOResult = 0 then
    begin                {? Datei vorhanden }
      writeln(ausf, '----- Polizei ------');
      writeln(ausf, 'Captain');                {  Captain setzen }
      writeln(ausf, Schiff.Captain);
      writeln(ausf, 'Raumschiff');             {  Raumschiff setzen }
      writeln(ausf, Schiff.Typ);
      writeln(ausf, 'Guthaben');               {  Guthaben setzen }
      writeln(ausf, Schiff.Guthaben);
      writeln(ausf, 'Legaler Auftrag');        {  legalen Auftrag setzen }
      writeln(ausf, Schiff.Legal);
      writeln(ausf, 'Geladen?');               {  Geladen? }
      writeln(ausf, Schiff.LadLegal);
      writeln(ausf, 'Illegaler Auftrag');      {  ilegalen Auftrag setzen }
      writeln(ausf, Schiff.Illegal);
      writeln(ausf, 'Geladen?');               {  Geladen? }
      writeln(ausf, Schiff.LadIlleg);
      close(ausf);                            {  Datei schlieáen }
    end
    else begin                            {N Datei vorhanden }
      {$I-}
      rewrite(ausf);                            {  Auftragsdatei schreiben }
      {$I+}
      if IOResult = 0 then
      begin                {? Datei vorhanden }
        writeln(ausf, '----------------------');
        writeln(ausf, 'Captain');                {  Captain setzen }
        writeln(ausf, Schiff.Captain);
        writeln(ausf, 'Raumschiff');             {  Raumschiff setzen }
        writeln(ausf, Schiff.Typ);
        writeln(ausf, 'Guthaben');               {  Guthaben setzen }
        writeln(ausf, Schiff.Guthaben);
        writeln(ausf, 'Legaler Auftrag');        {  legalen Auftrag setzen }
        writeln(ausf, Schiff.Legal);
        writeln(ausf, 'Geladen?');               {  Geladen? }
        writeln(ausf, Schiff.LadLegal);
        writeln(ausf, 'Illegaler Auftrag');      {  ilegalen Auftrag setzen }
        writeln(ausf, Schiff.Illegal);
        writeln(ausf, 'Geladen?');               {  Geladen? }
        writeln(ausf, Schiff.LadIlleg);
        close(ausf);                            {  Datei schlieáen }
      end
      else erg := $ff{N Datei vorhanden }{  Fehler setzen };                                      {E if: Datei vorhanden }
    end;                                      {E if: Datei vorhanden }
    //  Info erzeugen
    assign(ausf, ServerPath + '\info\Dat_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei schreiben }
    {$I-}
    rewrite(ausf);                            {  Auftragsdatei schreiben }
    {$I+}
    if IOResult = 0 then
    begin                {? Datei vorhanden }
      writeln(ausf, 'Captain');                {  Captain setzen }
      writeln(ausf, Schiff.Captain);
      writeln(ausf, 'Raumschiff');             {  Raumschiff setzen }
      writeln(ausf, Schiff.Typ);
      writeln(ausf, 'Guthaben');               {  Guthaben setzen }
      writeln(ausf, Schiff.Guthaben);
      writeln(ausf, 'Legaler Auftrag');        {  legalen Auftrag setzen }
      writeln(ausf, Schiff.Legal);
      writeln(ausf, 'Geladen?');               {  Geladen? }
      writeln(ausf, Schiff.LadLegal);
      writeln(ausf, 'Illegaler Auftrag');      {  ilegalen Auftrag setzen }
      writeln(ausf, Schiff.Illegal);
      writeln(ausf, 'Geladen?');               {  Geladen? }
      writeln(ausf, Schiff.LadIlleg);
      close(ausf);                            {  Datei schlieáen }
    end;                                      {E if: Datei vorhanden }
  end
  else erg := $ff{N Datei vorhanden }{  Fehler setzen };                                      {E if: Datei vorhanden }
  datsc := erg;
end;
//******************************************************************************
function datle: byte;                      {  Daten aus Datei lesen }
var
  egstr: string;
  erg: byte;                               { Ergebnis: 1 = OK; ff = Fehler }
begin
  erg := 1;                                   {  Noch kein Fehler }
  assign(einf, ServerPath + '\Dat_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei lesen }
  {$I-}
  reset(einf);                              {  Auftragsdatei ”ffnen }
  {$I+}
  if IOResult = 0 then
  begin                {? Datei vorhanden }
    readln(einf, egstr);                     {  Zeile 1 lesen }
    if (egstr = 'Captain') then readln(einf, Schiff.Captain){? Captain }{  lesen } else begin                          {N Captain}
      erg := $ff;                             {  Fehler setzen }
    end;                                    {E if: Captain }
    readln(einf, egstr);                     {  Zeile esen }
    if (egstr = 'Raumschiff') then readln(einf, Schiff.Typ){? Raumschiff }{  lesen } else begin                          {N Raumschiff }
      erg := $ff;                             {  Fehler setzen }
    end;                                    {E if: Raumschiff }
    readln(einf, egstr);                     {  Zeile esen }
    if (egstr = 'Guthaben') then readln(einf, Schiff.Guthaben){? Guthaben }{  lesen } else begin                          {N Guthaben}
      erg := $ff;                             {  Fehler setzen }
    end;                                    {E if: Guthaben }
    readln(einf, egstr);                     {  Zeile esen }
    if (egstr = 'Legaler Auftrag') then readln(einf, Schiff.Legal){? legaler Auftrag }{  lesen } else begin                          {N legaler Auftrag}
      erg := $ff;                             {  Fehler setzen }
    end;                                    {E if: legaler Auftrag }
    readln(einf, egstr);                     {  Zeile esen }
    if (egstr = 'Geladen?') then readln(einf, Schiff.LadLegal){? Was geladen ? }{  lesen } else begin                          {N Guthaben}
      erg := $ff;                             {  Fehler setzen }
    end;                                    {E if: Guthaben }
    readln(einf, egstr);                     {  Zeile esen }
    if (egstr = 'Illegaler Auftrag') then readln(einf, Schiff.Illegal){? ilegaler Auftrag }{  lesen } else begin                          {N ilegaler Auftrag}
      erg := $ff;                             {  Fehler setzen }
    end;                                    {E if: ilegaler Auftrag }
    readln(einf, egstr);                     {  Zeile esen }
    if (egstr = 'Geladen?') then readln(einf, Schiff.LadIlleg){? Was geladen ? }{  lesen } else begin                          {N Guthaben}
      erg := $ff;                             {  Fehler setzen }
    end;                                    {E if: Guthaben }
    close(einf);                            {  Datei schlieáen }
  end
  else erg := $ff{N Datei vorhanden }{  Fehler setzen };                                      {E if: Datei vorhanden }
  datle := erg;
end;
//******************************************************************************
procedure IniLesen;                                                             //  Ini-Datei lesen
var
  egstr: string;
begin
  ServerPath := 'd:\';                                                            //  Pfad zum Server auf Standart
  assign(einf, ProgrammPath + 'polizei.ini');                                        //  Dateiname festlegen
  {$I-}
  reset(einf);                              {  Auftragsdatei ”ffnen }
  {$I+}
  if IOResult = 0 then
  begin                {? Datei vorhanden }
    readln(einf, egstr);                     {  Zeile 1 lesen }
    if (egstr = 'Server') then readln(einf, ServerPath){? Raumschiff }{  lesen };                                    {E if: Raumschiff }
    close(einf);                            {  Datei schlieáen }
  end;                                      {E if: Datei vorhanden }
end;
//******************************************************************************
procedure polizei;
var
  erg: byte;
  i: integer;
begin
  erg := 0;
  PolizeiForm1.Label1.Visible := false;
  PolizeiForm1.Edit1.Visible := false;
  PolizeiForm1.Edit1.Text := '';;
  PolizeiForm1.Memo1.Clear;
  PolizeiForm1.Memo1.Text := 'Polizei';
  PolizeiForm1.Memo1.Color := clBlack;
  PolizeiForm1.Memo1.Visible := true;
  PolizeiForm1.Memo1.Lines.Add('');
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8('Captain: ' + Schiff.Captain));
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8('Raumschiff: Space Car ' + Schiff.Typ));
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8(''));
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8('Credits: ' + inttostr(Schiff.Guthaben)));

  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8('Legaler Auftrag: ' + inttostr(Schiff.Legal)));
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8('Geladen: ' + Schiff.LadLegal));
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8(''));
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8('Illegaler Auftrag: ' + inttostr(Schiff.Illegal)));
  PolizeiForm1.Memo1.Lines.Add(AnsiToUTF8('Geladen: ' + Schiff.LadIlleg));

  if (Schiff.Illegal > 0) then
  begin
    PolizeiForm1.Memo1.Color := clRed;
    PolizeiForm1.Label1.Color := clRed;
    PolizeiForm1.Edit1.Color := clRed;
    PolizeiForm1.Label1.Visible := true;
    PolizeiForm1.Edit1.Visible := true;
    if PolizeiForm1.Visible then PolizeiForm1.Edit1.SetFocus;
  end
  else begin
    PolizeiForm1.Memo1.Color := clGreen;
    PolizeiForm1.Label1.Color := clGreen;
    PolizeiForm1.Edit1.Color := clGreen;
    PolizeiForm1.Label1.Visible := true;
    PolizeiForm1.Edit1.Visible := true;
    if PolizeiForm1.Visible then PolizeiForm1.Edit1.SetFocus;
  end;
end;
//******************************************************************************
procedure Tastenaw (Key: Word);
var
  erg: byte;
  // $0d = Enter
  // $25 = Pfeil rechts
  // $26 = Pfeil auf
  // $27 = Pfeil links
  // $28 = Pfeil ab
  // $70 = F1
  // $71 = F2
  // $72 = F3
  // $73 = F4
  // $74 = F5
  // $75 = F6
  // $76 = F7
  // $77 = F8
  // $78 = F9
  // $79 = F10
begin
  case key of                                                                   //> Taste
  $1b: ;//C ESC

  $0c: ;//C ?

  // $25: begin                                                                  //C Pfeil links
  //     end;
  // $26: begin                                                                  //C Pfeil auf
  //     end;
  // $27: begin                                                                  //C Pfeil rechts
  //     end;
  // $28: begin                                                                  //C Pfeil abw.
  //     end;
  $70: ;//C F1

  $71: ;//C F2

  $72: ;//C F3

  $73: ;//C F4

  $74: ;//C F5

  $75: ;//C F6

  $76: ;//C F7

  $77: ;//C F8

  $78: ;//C F9

  $79: ;//C F10

  else
  begin
    bef := char(key);
    if (key >= $30) and (key <= $39) then
    begin                              //? Nummer
      rfid := rfid + bef;
      if (length(rfid) > 10) then rfid := copy(rfid, 2, 11);
    end
    else begin                                                         //N Nummer
      if (key >= 13) and (key <= ord('z')) then
      begin                     //? Tastertureingabe
        PolizeiForm1.Memo1.Visible := false;
        if (length(rfid) = 10) then
        begin
          erg := 1;
          Schiff.Nr := StrToInt(rfid);
          rfid := '';                                                 //  Neuer Chip notwendig
        end
        else erg := 0;
        if (erg = 1) then
        begin                                     //? OK
          erg := datle;                                                 //  Serverdatei lesen
          if (erg = 1) then Polizei//? OK
          ;
        end;
      end;                                                                   //E if: Tastertureingabe
      rfid := '';                                                              //  Neuer Chip notwendig
    end;                                                                     //E Nummer
  end;                                                                       //E case: Taste, else
  end;                                                                          //E case: Taste
end;                                                                            //E procedure

{ TPolizeiForm1 }

procedure TPolizeiForm1.FormCreate (Sender: TObject);
begin
  PrgPathLesen;                                                                 //  Startpfad lesen
  IniLesen;                                                                     //  Ini-File lesen
  PolizeiForm1.Image1.Picture.LoadFromFile(ProgrammPath + '\Polizei.bmp');
end;

procedure TPolizeiForm1.Edit1KeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
var
  s: string;
  zahl: boolean;
  i: word;
begin
  case key of                                                                   //> Taste
  $1b: begin                                                                  //C ESC
    PolizeiForm1.Label1.Visible := false;
    PolizeiForm1.Edit1.Visible := false;
    PolizeiForm1.Memo1.Visible := false;
    PolizeiForm1.Edit1.Text := '';;
    PolizeiForm1.Memo1.Clear;
    Memo2.Visible := false;
    memo2.Clear;
    PolizeiForm1.SetFocus;
  end;
  $0d: begin                                                                  //C Enter
    s := Edit1.Text;
    Strafe := 0;
    zahl := false;
    if (length(s) < 10) and (length(s) >= 1) and (s[1] <> chr($0d)) then
    begin
      zahl := true;
      for i := 1 to Length(s) do
        case s[i] of
          '+': if (i <> 1) then zahl := false;
          '-': if (i <> 1) then zahl := false;
          '0': ;
          '1': ;
          '2': ;
          '3': ;
          '4': ;
          '5': ;
          '6': ;
          '7': ;
          '8': ;
          '9': ;
          else
            zahl := false;
        end;
    end;
    if zahl then
    begin
      Strafe := StrToInt(s);
      Schiff.Guthaben := Schiff.Guthaben + Strafe;
      Memo2.Lines.Add(IntToStr(Strafe));
      Memo2.Lines.Add(IntToStr(Schiff.Guthaben));
      Memo2.Visible := true;
      Edit1.SetFocus;
      datsc;
    end
    else Strafe := 0;
  end;
  end;
end;

procedure TPolizeiForm1.FormKeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Tastenaw(Key);                                                                     //  Tasten auswerten
end;

procedure TPolizeiForm1.FormKeyPress (Sender: TObject; var Key: char);
begin

end;

procedure TPolizeiForm1.GroupBox1Click (Sender: TObject);
begin

end;

procedure TPolizeiForm1.Memo1Change (Sender: TObject);
begin

end;

procedure TPolizeiForm1.Memo1KeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  PolizeiForm1.Memo1.Visible := true;
end;

procedure TPolizeiForm1.Memo2KeyDown (Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Edit1.SetFocus;
end;

procedure TPolizeiForm1.Timer1Timer (Sender: TObject);
begin
end;


end.
