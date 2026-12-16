unit clientunit;

{$MODE Delphi}

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ExtCtrls, StdCtrls;

type
  TClientForm1 = class(TForm)
    Image1: TImage;
    L_Sektor: TLabel;
    P_Name: TPanel;
    Label1: TLabel;
    E_Name: TEdit;
    M_Anz: TMemo;
    P_Schiff: TPanel;
    M_Schiff1: TMemo;
    M_Schiff2: TMemo;
    M_Info: TMemo;
    P_Auftrag: TPanel;
    L_Links: TLabel;
    M_Auftrag: TMemo;
    L_Rechts: TLabel;
    P_BeEntl: TPanel;
    M_BeEntl: TMemo;
    P_Code: TPanel;
    E_Code: TEdit;
    Timer1: TTimer;
    procedure FormCreate (Sender: TObject);
    procedure Button1Click (Sender: TObject);
    procedure FormKeyDown (Sender: TObject; var Key: Word;
    Shift: TShiftState);
    procedure Timer1Timer (Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  ClientForm1: TClientForm1;

type
  str10 = string[10];
  str20 = string[20];
  str40 = string[40];
  str80 = string[80];
  auftr = record                                                               //  Ein Auftrag
    startsek: byte;
    startort: str40;
    zielsek: byte;
    zielort: str40;
    ladung: str40;
    lohn: longint;
  end;
  wauftr = record                                                               //  Ein Auftrag
    nr: longint;
    startsek: byte;
    startort: str40;
    zielsek: byte;
    zielort: str40;
    ladung: str40;
    lohn: longint;
  end;
  ereign = record                                                               //  Ein Ereignis
    was: str40;
    defekt: str40;
    kosten: longint;
  end;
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
  BServerPath: string;                                                          //  Pfad des Serververzeichnisses
  BServerDa: boolean;                   //  2. Server da
  DiskPath: string;                                                             //  Pfad der Disk

  Sektor: byte;                         { Sektor des Rechners }
  IniSektor: byte;                         { Sektor aus der Ini-Datei }

  bef: char;
  prgwo: byte;                         { Wo ist das Programm:
                                            0 = Identifizieren
                                            1 = Auftrag suchen
                                            2 = Start quittieren
                                            3 = Ziel bearbeiten }

  //  uprg     :byte;                         { Ablaufmerker Teilprogramme }
  A_Auftr: array[1..1500] of auftr;    { A-Auftr�ge }
  A_Auftr_vb: integer;                    { Auftragsliste voll bis ... }
  B_Auftr: array[1..1500] of auftr;    { B-Auftr�ge }
  B_Auftr_vb: integer;                    { Auftragsliste voll bis ... }
  Ereignis: array[1..1000] of ereign;   { Ereignisliste }
  Ereign_vb: integer;                    { Ereignisliste voll bis ... }
  Ereig_Akt: integer;                    { aktives Ereignis }
  A_Code: array[1..500] of str10;     { Code f�r Schiff A }
  A_Code_vb: integer;                    { Codeliste voll bis ... }
  B_Code: array[1..500] of str10;     { Code f�r Schiff B }
  B_Code_vb: integer;                    { Codeliste voll bis ... }

  W_Auftr: array[1..4] of wauftr;      { Auftr�ge zur Auswahl}
  W_Aktiv: byte;                       { gew�hlter Auftrag }
  W_Max: byte;                       { maximale Auftragsanzahl }

  Schiff: Dock;                       { Schiff das angelegt hat }
  ACodeUse: array[1..500] of boolean;
  BCodeUse: array[1..500] of boolean;
  rfid: string;                     { Nr vom RFID }

function StrToIntDW (egstr: string): integer;
procedure UseLesen;
procedure AUseSchreiben;
procedure BUseSchreiben;
procedure AuftrSuchen;
function AuftrAnz (init: boolean): byte;
function datsc: byte;
function datle: byte;
function usrle: byte;
procedure EreignLesen;
procedure AuftrLesen;
procedure Bs_Update;
procedure IniLesen;
procedure SchiffAnz;
function CodeAnz (init: boolean): byte;
function Entladen (init: boolean): byte;
function beladen (init: boolean): byte;
procedure AuftrSchr;
procedure PrgPathLesen;
procedure SetSektor (egSektor: integer);
procedure Tastenaw (Key: Word);
function OLActiveCaption: string;
implementation

{$R *.lfm}

//******************************************************************************
function StrToIntDW (egstr: string): integer;
var
  erg: integer;
  i: integer;
  flg: boolean;
begin
  while (copy(egstr, length(egstr), 1) = ' ') do egstr := copy(egstr, 1, length(egstr) - 1);
  if (length(egstr) = 0) then erg := 9999 else begin
    flg := true;
    for i := 1 to length(egstr) do
    begin
      if (ord(egstr[i]) < ord('0')) then flg := false;
      if (ord(egstr[i]) > ord('9')) then flg := false;
    end;
    if (flg) then erg := StrToInt(egstr) else erg := 9999;
  end;
  StrToIntDW := erg;
end;
//******************************************************************************
procedure UseLesen;                                                             //  Use-Flags lesen
var
  egstr: string;
  nr: word;
begin
  if (sektor >= 5) and (sektor <= 7) then
  begin                                 //? Illegaler Sektor
    for nr := 1 to A_Code_vb do ACodeUse[nr] := false//S ... F�r alle Codes
    ;
    case sektor of                                                              //> Sektor
    5: assign(einf, ServerPath + '\5_CA_use.txt');//  Dateiname festlegen

    6: assign(einf, ServerPath + '\6_CA_use.txt');//  Dateiname festlegen

    7: assign(einf, ServerPath + '\7_CA_use.txt');//  Dateiname festlegen

    end;                                                                        //E case Sektor
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      nr := 1;
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        if (egstr = 'true') then ACodeUse[nr] := true//? Code benutzt
        ;
        inc(nr);
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
    for nr := 1 to B_Code_vb do BCodeUse[nr] := false//S ... F�r alle Codes
    ;
    case sektor of                                                              //> Sektor
    5: assign(einf, ServerPath + '\5_CB_use.txt');//  Dateiname festlegen

    6: assign(einf, ServerPath + '\6_CB_use.txt');//  Dateiname festlegen

    7: assign(einf, ServerPath + '\7_CB_use.txt');//  Dateiname festlegen

    end;                                                                        //E case Sektor
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      nr := 1;
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        if (egstr = 'true') then BCodeUse[nr] := true//? Code benutzt
        ;
        inc(nr);
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end;                                                                          //E if: Illegaler Sektro
end;
//******************************************************************************
procedure AUseSchreiben;                                                         //  Use-Flags schreiben
var
  nr: word;
begin
  if (sektor >= 5) and (sektor <= 7) then
  begin                                 //? Illegaler Sektor
    case sektor of                                                              //> Sektor
    5: assign(ausf, ServerPath + '\5_CA_use.txt');//  Dateiname festlegen

    6: assign(ausf, ServerPath + '\6_CA_use.txt');//  Dateiname festlegen

    7: assign(ausf, ServerPath + '\7_CA_use.txt');//  Dateiname festlegen

    end;                                                                        //E case Sektor
    {$I-}
    rewrite(ausf);                            {  Auftragsdatei schreiben }
    {$I+}
    if IOResult = 0 then
    begin                {? Datei vorhanden }
      for nr := 1 to A_Code_vb do
        if ACodeUse[nr] then writeln(ausf, 'true')//? Code benutzt
        else writeln(ausf, 'false')//S ... F�r alle Codes
      ;
      close(ausf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end;                                                                          //E if: Illegaler Sektro
  if BServerDa then
  begin                                                       //? Server B
    case sektor of                                                              //> Sektor
    5: assign(ausf, BServerPath + '\5_CA_use.txt');//  Dateiname festlegen

    6: assign(ausf, BServerPath + '\6_CA_use.txt');//  Dateiname festlegen

    7: assign(ausf, BServerPath + '\7_CA_use.txt');//  Dateiname festlegen

    end;                                                                        //E case Sektor
    {$I-}
    rewrite(ausf);                            {  Auftragsdatei schreiben }
    {$I+}
    if IOResult = 0 then
    begin                {? Datei vorhanden }
      for nr := 1 to A_Code_vb do
        if ACodeUse[nr] then writeln(ausf, 'true')//? Code benutzt
        else writeln(ausf, 'false')//S ... F�r alle Codes
      ;
      close(ausf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end;
end;
//******************************************************************************
procedure BUseSchreiben;                                                         //  Use-Flags schreiben
var
  nr: word;
begin
  if (sektor >= 5) and (sektor <= 7) then
  begin                                 //? Illegaler Sektor
    case sektor of                                                              //> Sektor
    5: assign(ausf, ServerPath + '\5_CB_use.txt');//  Dateiname festlegen

    6: assign(ausf, ServerPath + '\6_CB_use.txt');//  Dateiname festlegen

    7: assign(ausf, ServerPath + '\7_CB_use.txt');//  Dateiname festlegen

    end;                                                                        //E case Sektor
    {$I-}
    rewrite(ausf);                            {  Auftragsdatei schreiben }
    {$I+}
    if IOResult = 0 then
    begin                {? Datei vorhanden }
      for nr := 1 to B_Code_vb do
        if BCodeUse[nr] then writeln(ausf, 'true')//? Code benutzt
        else writeln(ausf, 'false')//S ... F�r alle Codes
      ;
      close(ausf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
    if BServerDa then
    begin                                                       //? Server B
      case sektor of                                                              //> Sektor
      5: assign(ausf, BServerPath + '\5_CB_use.txt');//  Dateiname festlegen

      6: assign(ausf, BServerPath + '\6_CB_use.txt');//  Dateiname festlegen

      7: assign(ausf, BServerPath + '\7_CB_use.txt');//  Dateiname festlegen

      end;                                                                        //E case Sektor
      {$I-}
      rewrite(ausf);                            {  Auftragsdatei schreiben }
      {$I+}
      if IOResult = 0 then
      begin                {? Datei vorhanden }
        for nr := 1 to B_Code_vb do
          if BCodeUse[nr] then writeln(ausf, 'true')//? Code benutzt
          else writeln(ausf, 'false')//S ... F�r alle Codes
        ;
        close(ausf);                            {  Datei schlie�en }
      end;                                      {E if: Datei vorhanden }
    end;                                                                          //E if: Illegaler Sektro
  end;
end;
//******************************************************************************
procedure AuftrSuchen;
var
  i: integer;
  nr: integer;
begin
  if (schiff.typ = '1') then
    for i := 1 to 4 do
    begin                                                      //S ... 4 mal
      repeat                                                                    //S ... bis Auftrag gefunden
        nr := random(A_Auftr_vb);                                                 //  Auftr�ge suchen
      until (nr > 0);                                                            //E S.: ... bis Auftrag
      W_Auftr[i].nr := nr;                                                 //  Auftrag �bertragen
      W_Auftr[i].startsek := A_Auftr[nr].startsek;                               //  Auftrag �bertragen
      W_Auftr[i].startort := A_Auftr[nr].startort;
      W_Auftr[i].zielsek := A_Auftr[nr].zielsek;
      W_Auftr[i].zielort := A_Auftr[nr].zielort;
      W_Auftr[i].ladung := A_Auftr[nr].ladung;
      W_Auftr[i].lohn := A_Auftr[nr].lohn;
    end//? Schiffstyp 1
  //E S.: ... 4 mal }
  else for i := 1 to 4 do
    begin                                                      //S ... 4 mal
      repeat                                                                    //S ... bis Auftrag gefunden
        nr := random(B_Auftr_vb);                                                 //  Auftr�ge suchen
      until (nr > 0);                                                            //E S.: ... bis Auftrag
      W_Auftr[i].nr := nr;                                                 //  Auftrag �bertragen
      W_Auftr[i].startsek := B_Auftr[nr].startsek;
      W_Auftr[i].startort := B_Auftr[nr].startort;
      W_Auftr[i].zielsek := B_Auftr[nr].zielsek;
      W_Auftr[i].zielort := B_Auftr[nr].zielort;
      W_Auftr[i].ladung := B_Auftr[nr].ladung;
      W_Auftr[i].lohn := B_Auftr[nr].lohn;
    end//E S.: ... 4 mal }
  ;
  W_Aktiv := 1;                                                                   //  Wir beginnen mit Auftrag 1
  W_Max := 4;                                                                     //  4 Auftr�ge zur Auswahl
end;
//******************************************************************************
function AuftrAnz (init: boolean): byte;                                       //  Auftr�ge anzeigen
var
  erg: byte;
begin
  erg := 0;                                                                       //  Kein Datensatz gew�hlt
  if init then
  begin                                                            //? Init Anzeige
    //ClientForm1.M_Info.Text:='abc';
    //ClientForm1.M_Info.Text:=AnsiToUTF8('Bitte waehlen Sie einen Auftrag ...');
    ClientForm1.M_Info.Text := 'Bitte waehlen Sie einen Auftrag ...';
    ClientForm1.P_Auftrag.Visible := true;
    ;
  end
  else if (ord(bef) = $0d) then
  begin                                              //? Cr
    if (W_Aktiv > 0) and (W_Aktiv <= W_Max) then erg := W_Aktiv//? Im Legalen Bereich
    //  Ergebnis melden
    ;
  end
  else if (ord(bef) = $25) then
  begin                                            //? Pfeil rechts
    if (W_Aktiv > 1) then dec(W_Aktiv)//? Noch ein Auftrag
    //  Auftrag - 1
    ;                                                                    //E if: Noch ein Auftrag
  end
  else if (ord(bef) = $27) then
    if (W_Aktiv < W_Max) then inc(W_Aktiv)//? Noch ein Auftrag
  //  Auftrag + 1
  //? Pfeil links
  //E if: Noch ein Auftrag
  //N Pfeil rechts
  //E if: Pfeil links
  //N Cr
  //E if: Pfeil rechts
  //N Init Anzeige
  //E if: Cr
  ;                                                                          //E if: Init Anzeige

  if (W_Aktiv = 0) or (W_Aktiv > W_Max) then W_Aktiv := 1//? Aktiver Auftrag nicht im Bereich
  //  Auftrag 1 setzen
  ;

  ClientForm1.M_Auftrag.Text := AnsiToUTF8('');
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Auftrag ' + IntToStr(W_Aktiv) + ' von ' + IntToStr(W_Max)));   //  Kopfzeile
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Nr.: ' + IntToStr(W_Auftr[W_Aktiv].nr)));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(W_Auftr[W_Aktiv].Ladung));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Von ' + W_Auftr[W_Aktiv].Startort + ' in Sektor ' + IntToStr(W_Auftr[W_Aktiv].StartSek)));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Nach ' + W_Auftr[W_Aktiv].Zielort + ' in Sektor ' + IntToStr(W_Auftr[W_Aktiv].ZielSek)));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
  ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(IntToStr(W_Auftr[W_Aktiv].Lohn) + ' Credits'));
  if (erg > 0) then
  begin                                                       //? Datensatz gew�hlt
    ClientForm1.L_Links.Caption := '!';                                                 //  gew�hlt
    ClientForm1.L_Rechts.Caption := '!';
  end
  else begin                                                                //N Datensatz gew�hlt
    if W_Aktiv = 1 then ClientForm1.L_Links.Caption := ' '//? Kein Datensatz links ?
    //  Pfeil l�schen
    else ClientForm1.L_Links.Caption := '<'//  Pfeil setzen
    ;
    if W_Aktiv >= W_Max then ClientForm1.L_Rechts.Caption := ' '//? Kein Datensatz rechts ?
    //  Pfeil l�schen
    else ClientForm1.L_Rechts.Caption := '>'//  Pfeil setzen
    ;
  end;                                                                          //E if: Datensatz gew�hlt
  AuftrAnz := erg;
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
    close(ausf);                            {  Datei schlie�en }

    assign(ausf, ServerPath + '\Log_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei schreiben }
    {$I-}
    append(ausf);                            {  Auftragsdatei schreiben }
    {$I+}
    if IOResult = 0 then
    begin                {? Datei vorhanden }
      writeln(ausf, '----- Sektor:' + inttostr(sektor) + ' ------');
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
      close(ausf);                            {  Datei schlie�en }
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
        close(ausf);                            {  Datei schlie�en }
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
      close(ausf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end
  else erg := $ff{N Datei vorhanden }{  Fehler setzen };                                      {E if: Datei vorhanden }
  if BServerDa then
  begin                                                       //? Server B
    assign(ausf, BServerPath + '\Dat_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei schreiben }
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
      close(ausf);                            {  Datei schlie�en }

      assign(ausf, BServerPath + '\Log_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei schreiben }
      {$I-}
      append(ausf);                            {  Auftragsdatei schreiben }
      {$I+}
      if IOResult = 0 then
      begin                {? Datei vorhanden }
        writeln(ausf, '----- Sektor:' + inttostr(sektor) + ' ------');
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
        close(ausf);                            {  Datei schlie�en }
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
          close(ausf);                            {  Datei schlie�en }
        end;                                      {E if: Datei vorhanden }
      end;                                      {E if: Datei vorhanden }
      //  Info erzeugen
      assign(ausf, BServerPath + '\info\Dat_' + inttostr(Schiff.Nr) + '.txt'); {  Handelsdatei schreiben }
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
        close(ausf);                            {  Datei schlie�en }
      end;                                      {E if: Datei vorhanden }
    end;                                      {E if: Datei vorhanden }
  end;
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
  reset(einf);                              {  Auftragsdatei �ffnen }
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
    close(einf);                            {  Datei schlie�en }
  end
  else erg := $ff{N Datei vorhanden }{  Fehler setzen };                                      {E if: Datei vorhanden }
  datle := erg;
end;
//******************************************************************************
function usrle: byte;                      {  Nutzernummer lesen }
var
  zws: string;
  erg: byte;                               { Ergebnis: 1 = OK; ff = Fehler }
  benutzer: byte;
begin
  erg := $ff;                                 {  Fehler }
  assign(einf, DiskPath + '\usrnr.txt');       {  Benutzernummer lesen }
  {$I-}
  reset(einf);                              {  Auftragsdatei �ffnen }
  {$I+}
  if IOResult = 0 then
  begin                {? Datei vorhanden }
    readln(einf, zws);                       {  Zeile 1 lesen }
    benutzer := strtoint(zws);                {  Benutzer festlegen }
    if (benutzer > 0) and                   {? Benutzer im legalen Bereich }
      (benutzer <= 99) then
    begin
      Schiff.Nr := benutzer;               {  Nutzer festlegen }
      erg := 1;                            {  Benutzer legal }
    end;
    close(einf);                            {  Datei schlie�en }
  end;                                      {E if: Datei vorhanden }
  usrle := erg;                               {  Ergebnis melden }
end;
//******************************************************************************
procedure EreignLesen;                                                          //  Auftrag lesen
var
  egstr: string;
  nr: word;
  zw: word;
begin
  assign(einf, ServerPath + '\Ereign.dat');                                        //  Dateiname festlegen
  {$I-}
  reset(einf);                                                                  //  Auftragsdatei �ffnen
  {$I+}
  if IOResult = 0 then
  begin                                                    //? Datei vorhanden
    nr := 1;                                                                      //  Bei Auftrag 1 beginnen
    Ereign_vb := 0;                                                               //  Noch kein Ereignis
    while not EOF(einf) do
    begin                                                //S ... bis Dateiende
      readln(einf, egstr);                                                       //  Eine Zeile lesen
      zw := StrToIntDW(egstr);                                                    //  Zahl extrahieren
      if (zw = nr) then
      begin                                                   //? Richtiger Datensatz
        Ereign_vb := nr;                                                          //  Ereignis gefunden
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        Ereignis[nr].was := egstr;                                              //  Was ist passiert
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        Ereignis[nr].defekt := egstr;                                           //  Was ist defekt
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        Ereignis[nr].kosten := StrToIntDW(egstr);                               //  Was kostet es
        inc(nr);                                                               //  Ein Datensatz mehr
      end;                                                                      //E if: Richtiger Datensatz
    end;                                                                        //E S.: ... bis Dateiende
    close(einf);                            {  Datei schlie�en }
  end;                                      {E if: Datei vorhanden }
end;
//******************************************************************************
procedure AuftrLesen;                                                           //  Auftrag lesen
var
  egstr: string;
  nr: word;
  zw: word;
begin
  if (Sektor <= 4) then
  begin                                                   //? Legaler Sektor
    assign(einf, ServerPath + '\LA_AUFTR.dat');                                    //  Dateiname festlegen
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      nr := 1;                                                                    //  Bei Auftrag 1 beginnen
      A_Auftr_vb := 0;                                                            //  Noch kein Auftrag
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        zw := StrToIntDW(egstr);                                                  //  Zahl extrahieren
        if (zw = nr) then
        begin                                                 //? Richtiger Datensatz
          A_Auftr_vb := nr;                                                       //  Auftrag gefunden
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].startsek := StrToIntDW(egstr);                            //  Startsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].zielsek := StrToIntDW(egstr);                             //  Zielsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].lohn := StrToIntDW(egstr);                                //  Lohn
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].ladung := egstr;                                          //  Ladung
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].startort := egstr;                                        //  Startort
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].zielort := egstr;                                         //  Zielort
          inc(nr);                                                             //  Ein Datensatz mehr
        end;                                                                    //E if: Richtiger Datensatz
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end
  else begin                                                                //N Legaler Sektor
    assign(einf, ServerPath + '\IA_AUFTR.dat');                                    //  Dateiname festlegen
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      nr := 1;                                                                    //  Bei Auftrag 1 beginnen
      A_Auftr_vb := 0;                                                            //  Noch kein Auftrag
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        zw := StrToIntDW(egstr);                                                  //  Zahl extrahieren
        if (zw = nr) then
        begin                                                 //? Richtiger Datensatz
          A_Auftr_vb := nr;                                                       //  Auftrag gefunden
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].ladung := egstr;                                          //  Ladung
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].startsek := StrToIntDW(egstr);                            //  Startsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].startort := egstr;                                        //  Startort
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].zielsek := StrToIntDW(egstr);                             //  Zielsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].zielort := egstr;                                         //  Zielort
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          A_Auftr[nr].lohn := StrToIntDW(egstr);                                //  Lohn
          inc(nr);                                                             //  Ein Datensatz mehr
        end;                                                                    //E if: Richtiger Datensatz
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end;                                                                          //E if: Legaler Sektor
  if (Sektor <= 4) then
  begin                                                   //? Legaler Sektor
    assign(einf, ServerPath + '\LB_AUFTR.dat');                                    //  Dateiname festlegen
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      nr := 1;                                                                    //  Bei Auftrag 1 beginnen
      B_Auftr_vb := 0;                                                            //  Noch kein Auftrag
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        zw := StrToIntDW(egstr);                                                  //  Zahl extrahieren
        if (zw = nr) then
        begin                                                 //? Richtiger Datensatz
          B_Auftr_vb := nr;                                                       //  Auftrag gefunden
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].startsek := StrToIntDW(egstr);                            //  Startsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].zielsek := StrToIntDW(egstr);                             //  Zielsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].lohn := StrToIntDW(egstr);                                //  Lohn
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].ladung := egstr;                                          //  Ladung
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].startort := egstr;                                        //  Startort
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].zielort := egstr;                                         //  Zielort
          inc(nr);                                                             //  Ein Datensatz mehr
        end;                                                                    //E if: Richtiger Datensatz
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end
  else begin                                                                //N Legaler Sektor
    assign(einf, ServerPath + '\IB_AUFTR.dat');                                    //  Dateiname festlegen
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      nr := 1;                                                                    //  Bei Auftrag 1 beginnen
      B_Auftr_vb := 0;                                                            //  Noch kein Auftrag
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        zw := StrToIntDW(egstr);                                                  //  Zahl extrahieren
        if (zw = nr) then
        begin                                                 //? Richtiger Datensatz
          B_Auftr_vb := nr;                                                       //  Auftrag gefunden
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].ladung := egstr;                                          //  Ladung
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].startsek := StrToIntDW(egstr);                            //  Startsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].startort := egstr;                                        //  Startort
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].zielsek := StrToIntDW(egstr);                             //  Zielsektor
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].zielort := egstr;                                         //  Zielort
          readln(einf, egstr);                                                   //  Eine Zeile lesen
          B_Auftr[nr].lohn := StrToIntDW(egstr);                                //  Lohn
          inc(nr);                                                             //  Ein Datensatz mehr
        end;                                                                    //E if: Richtiger Datensatz
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end;                                                                          //E if: Legaler Sektor
  if (sektor >= 5) then
  begin                                                   //? Illegaler Sektor
    case sektor of                                                              //> Sektor
    5: assign(einf, ServerPath + '\CODESS5A.dat');//  Dateiname festlegen

    6: assign(einf, ServerPath + '\CODESS6A.dat');//  Dateiname festlegen

    7: assign(einf, ServerPath + '\CODESS7A.dat');//  Dateiname festlegen

    end;                                                                        //E case Sektor
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      A_Code_vb := 0;                                                             //  Noch kein Code
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        inc(A_Code_vb);                                                         //  Ein Code mehr
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        A_Code[A_Code_vb] := copy(egstr, 1, 4);                                     //  Code in das Feld
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
    case sektor of                                                              //> Sektor
    5: assign(einf, ServerPath + '\CODESS5B.dat');//  Dateiname festlegen

    6: assign(einf, ServerPath + '\CODESS6B.dat');//  Dateiname festlegen

    7: assign(einf, ServerPath + '\CODESS7B.dat');//  Dateiname festlegen

    end;                                                                        //E case Sektor
    {$I-}
    reset(einf);                                                                //  Auftragsdatei �ffnen
    {$I+}
    if IOResult = 0 then
    begin                                                  //? Datei vorhanden
      B_Code_vb := 0;                                                             //  Noch kein Code
      while not EOF(einf) do
      begin                                              //S ... bis Dateiende
        inc(B_Code_vb);                                                         //  Ein Code mehr
        readln(einf, egstr);                                                     //  Eine Zeile lesen
        B_Code[B_Code_vb] := copy(egstr, 1, 4);                                     //  Code in das Feld
      end;                                                                      //E S.: ... bis Dateiende
      close(einf);                            {  Datei schlie�en }
    end;                                      {E if: Datei vorhanden }
  end
  else begin
    A_Code_vb := 0;
    B_Code_vb := 0;
  end;                                                                          //E if: Illegaler Sektro
  ClientForm1.M_Info.Text := AnsiToUTF8(IntToStr(A_Auftr_vb) + '  ' + IntToStr(B_Auftr_vb) + '  ' + IntToStr(A_Code_vb) + '  ' + IntToStr(B_Code_vb));
end;
//******************************************************************************
procedure Bs_Update;
begin
  case Sektor of                                                                //> Sektor
  0: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\sektor0.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor';
  end;
  1: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\Sektor1.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor 1';
  end;
  2: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\Sektor2.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor 2';
  end;
  3: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\Sektor3.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor 3';
  end;
  4: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\Sektor4.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor 4';
  end;
  5: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\Sektor5.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor 5';
  end;
  6: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\Sektor6.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor 6';
  end;
  7: begin
    ClientForm1.Image1.Picture.LoadFromFile(ServerPath + '\Sektor7.bmp');
    ClientForm1.L_Sektor.Caption := 'Raumsektor 7';
  end;
  end;
  ClientForm1.Image1.Left := 0;
  ClientForm1.Image1.Top := 0;
  if (ClientForm1.Image1.Width > ClientForm1.ClientWidth) then ClientForm1.Image1.Width := ClientForm1.ClientWidth;
  if (ClientForm1.Image1.Height > ClientForm1.ClientHeight) then ClientForm1.Image1.Height := ClientForm1.ClientHeight - 100;
  if (ClientForm1.ClientHeight > (ClientForm1.Image1.Height + 2)) then ClientForm1.Image1.Top := (ClientForm1.ClientHeight - ClientForm1.Image1.Height) div 2;
  if (ClientForm1.ClientWidth > (ClientForm1.Image1.Width + 2)) then ClientForm1.Image1.Left := (ClientForm1.ClientWidth - ClientForm1.Image1.Width) div 2;
  if (ClientForm1.ClientWidth > (ClientForm1.L_Sektor.Width + 2)) then ClientForm1.L_Sektor.Left := (ClientForm1.ClientWidth - ClientForm1.L_Sektor.Width) div 2;
  ClientForm1.M_Info.Top := ClientForm1.ClientHeight - ClientForm1.M_Info.Height;
  if (ClientForm1.ClientWidth > (ClientForm1.M_Info.Width + 2)) then ClientForm1.M_Info.Left := (ClientForm1.ClientWidth - ClientForm1.M_Info.Width) div 2;
  ClientForm1.M_Anz.Top := ClientForm1.ClientHeight - ClientForm1.M_Anz.Height;
  ClientForm1.M_Anz.Left := 760;
  ClientForm1.P_Schiff.Top := ClientForm1.L_Sektor.Height + 20;
  if (ClientForm1.ClientWidth > (ClientForm1.P_Schiff.Width + 2)) then ClientForm1.P_Schiff.Left := (ClientForm1.ClientWidth - ClientForm1.P_Schiff.Width) div 2;
  ClientForm1.P_Name.Visible := false;
  ClientForm1.P_Schiff.Visible := false;
  ClientForm1.P_Auftrag.Visible := false;
  ClientForm1.P_Auftrag.Top := 255;
  if (ClientForm1.ClientWidth > (ClientForm1.P_Auftrag.Width + 2)) then ClientForm1.P_Auftrag.Left := (ClientForm1.ClientWidth - ClientForm1.P_Auftrag.Width) div 2;
  ClientForm1.P_BeEntl.Visible := false;
  ClientForm1.P_BeEntl.Top := 255;
  if (ClientForm1.ClientWidth > (ClientForm1.P_BeEntl.Width + 2)) then ClientForm1.P_BeEntl.Left := (ClientForm1.ClientWidth - ClientForm1.P_BeEntl.Width) div 2;
  ClientForm1.P_Code.Visible := false;
  ClientForm1.P_Code.Top := 300;
  if (ClientForm1.ClientWidth > (ClientForm1.P_Code.Width + 2)) then ClientForm1.P_Code.Left := (ClientForm1.ClientWidth - ClientForm1.P_Code.Width) div 2;
  ClientForm1.Width := 800;
  ClientForm1.Height := 600;
end;
//******************************************************************************
procedure IniLesen;                                                             //  Ini-Datei lesen
var
  egstr: string;
begin
  Sektor := 0;                                                                    //  Sektor w�hlbar
  DiskPath := 'a:\';                                                              //  Pfad zur Disk auf Standart
  ServerPath := 'd:\';                                                            //  Pfad zum Server auf Standart
  BServerDa := false;
  assign(einf, ProgrammPath + 'space.ini');                                        //  Dateiname festlegen
  {$I-}
  reset(einf);                              {  Auftragsdatei �ffnen }
  {$I+}
  if IOResult = 0 then
  begin                {? Datei vorhanden }
    readln(einf, egstr);                     {  Zeile 1 lesen }
    if (egstr = 'Sektor') then
    begin        {? Sektor }
      readln(einf, Sektor);                  {  lesen }
      IniSektor := Sektor;                    {  IniSektor setzen }
    end;                                    {E if: Disk }
    readln(einf, egstr);                     {  Zeile 1 lesen }
    if (egstr = 'Disk') then readln(einf, DiskPath){? Disk }{  lesen };                                    {E if: Disk }
    readln(einf, egstr);                     {  Zeile 1 lesen }
    if (egstr = 'Server') then readln(einf, ServerPath){? Server }{  lesen };                                    {E if: Server }
    readln(einf, egstr);                     {  Zeile 1 lesen }
    if (egstr = 'BServer') then
    begin       {? Server B }
      readln(einf, BServerPath);             {  lesen }
      BServerDa := true;
    end;                                    {E if: Server B }
    close(einf);                            {  Datei schlie�en }
  end;                                      {E if: Datei vorhanden }
end;
//******************************************************************************
procedure SchiffAnz;
begin
  ClientForm1.M_Schiff1.Clear;
  ClientForm1.M_Schiff1.Lines.Add(AnsiToUTF8('Captain: ' + Schiff.Captain));
  ClientForm1.M_Schiff1.Lines.Add(AnsiToUTF8(''));
  ClientForm1.M_Schiff1.Lines.Add(AnsiToUTF8('Raumschiff: Space Car ' + Schiff.Typ));
  ClientForm1.M_Schiff1.Lines.Add(AnsiToUTF8(''));
  ClientForm1.M_Schiff1.Lines.Add(AnsiToUTF8('Credits: ' + inttostr(Schiff.Guthaben)));

  ClientForm1.M_Schiff2.Clear;
  ClientForm1.M_Schiff2.Lines.Add(AnsiToUTF8('Legaler Auftrag: ' + inttostr(Schiff.Legal)));
  ClientForm1.M_Schiff2.Lines.Add(AnsiToUTF8('Geladen: ' + Schiff.LadLegal));
  ClientForm1.M_Schiff2.Lines.Add(AnsiToUTF8(''));
  ClientForm1.M_Schiff2.Lines.Add(AnsiToUTF8('Illegaler Auftrag: ' + inttostr(Schiff.Illegal)));
  ClientForm1.M_Schiff2.Lines.Add(AnsiToUTF8('Geladen: ' + Schiff.LadIlleg));

  ClientForm1.P_Schiff.Visible := true;
end;
//******************************************************************************
function CodeAnz (init: boolean): byte;
var
  i: integer;
  nr: integer;
  erg: byte;
begin
  erg := 0;
  if (init) then
  begin
    ClientForm1.E_Code.Text := AnsiToUTF8('');
    //ClientForm1.P_Code.Top:=300;
    //ClientForm1.P_Code.Left:=200;
    ClientForm1.P_Code.Visible := true;
    ClientForm1.E_Code.SetFocus;
    ClientForm1.M_Info.Text := AnsiToUTF8('');
    ClientForm1.M_Info.Lines.Add(AnsiToUTF8('Bitte geben Sie den Code ein'));
  end
  else if (ord(bef) = 13) then
  begin                                    //? Cr
    if (schiff.typ = '1') then
    begin                                            //? Schiffstyp 1
      nr := 0;
      for i := 1 to A_Code_vb do
        if (ClientForm1.E_Code.Text = A_Code[i]) then nr := i//S ... F�r alle Codes
      ;
      if (nr > 0) then
      begin
        if (ACodeUse[nr]) then
        begin
          nr := 0;
          erg := $ff;
          ;
        end
        else begin
          W_Auftr[1].nr := nr;                                                 //  Auftrag �bertragen
          W_Auftr[1].startsek := A_Auftr[nr].startsek;                               //  Auftrag �bertragen
          W_Auftr[1].startort := A_Auftr[nr].startort;
          W_Auftr[1].zielsek := A_Auftr[nr].zielsek;
          W_Auftr[1].zielort := A_Auftr[nr].zielort;
          W_Auftr[1].ladung := A_Auftr[nr].ladung;
          W_Auftr[1].lohn := A_Auftr[nr].lohn;
          W_Aktiv := 1;
          W_Max := 1;
          erg := 1;
          ACodeUse[nr] := true;
        end;
        AUseSchreiben;                                                         //  Datei schreiben
      end
      else begin
        erg := $ff;
      end;
    end
    else begin                                                              //N Schiffstyp 1
      nr := 0;
      for i := 1 to B_Code_vb do
        if (ClientForm1.E_Code.Text = B_Code[i]) then nr := i//S ... F�r alle Codes
      ;
      if (nr > 0) then
      begin
        if (BCodeUse[nr]) then
        begin
          nr := 0;
          erg := $ff;
          ;
        end
        else begin
          W_Auftr[1].nr := nr;                                                 //  Auftrag �bertragen
          W_Auftr[1].startsek := B_Auftr[nr].startsek;                               //  Auftrag �bertragen
          W_Auftr[1].startort := B_Auftr[nr].startort;
          W_Auftr[1].zielsek := B_Auftr[nr].zielsek;
          W_Auftr[1].zielort := B_Auftr[nr].zielort;
          W_Auftr[1].ladung := B_Auftr[nr].ladung;
          W_Auftr[1].lohn := B_Auftr[nr].lohn;
          W_Aktiv := 1;
          W_Max := 1;
          erg := 1;
          BCodeUse[nr] := true;
        end;
      end
      else erg := $ff;
      BUseSchreiben;                                                         //  Datei schreiben
    end;
    ClientForm1.P_Code.Visible := false;
    if (erg = 1) then
    begin
      ClientForm1.M_Auftrag.Text := AnsiToUTF8('');
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Auftrag ' + IntToStr(W_Aktiv) + ' von ' + IntToStr(W_Max)));   //  Kopfzeile
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Nr.: ' + IntToStr(W_Auftr[W_Aktiv].nr)));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(W_Auftr[W_Aktiv].Ladung));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Von ' + W_Auftr[W_Aktiv].Startort + ' in Sektor ' + IntToStr(W_Auftr[W_Aktiv].StartSek)));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8('Nach ' + W_Auftr[W_Aktiv].Zielort + ' in Sektor ' + IntToStr(W_Auftr[W_Aktiv].ZielSek)));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(''));
      ClientForm1.M_Auftrag.Lines.Add(AnsiToUTF8(IntToStr(W_Auftr[W_Aktiv].Lohn) + ' Credits'));
      ClientForm1.L_Links.Caption := '!';                                                 //  gew�hlt
      ClientForm1.L_Rechts.Caption := '!';
      ClientForm1.P_Auftrag.visible := true;
      ClientForm1.M_Info.Text := AnsiToUTF8('Bitte bestaetigen Sie den Auftrag');
      ClientForm1.M_Info.Lines.Add(AnsiToUTF8('mit der Enter-Taste'));
    end;
  end;
  CodeAnz := erg;
end;
//******************************************************************************
function Entladen (init: boolean): byte;
var
  erg: byte;
  i: integer;
begin
  if (init) then
  begin
    repeat                                  {S ... bis Auftrag gefunden }
      i := random(Ereign_vb);                 {  Ereignis suchen }
    until (i > 0);                           {E S.: ... bis Auftrag }
    Ereig_akt := i;                         {  Ereignis lesen }
    if (Sektor <= 4) then
    begin                                                   //? Legaler Sektor
      if (schiff.typ = '1') then
      begin                                            //? Schiffstyp 1
        if (A_Auftr[schiff.Legal].Zielsek = Sektor) then
        begin                    //? Im richtigen Sektor
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Willkommen in ' + A_Auftr[schiff.Legal].ZielOrt);
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Raumschiff wird gerade entladen'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Lohn betraegt ' + IntToStr(A_Auftr[schiff.Legal].Lohn) + ' Credits'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ereignis: ' + Ereignis[Ereig_akt].was));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Folgen  : ' + Ereignis[Ereig_akt].defekt));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Kosten  : ' + IntToStr(Ereignis[Ereig_akt].kosten) + ' Credits'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          i := A_Auftr[schiff.Legal].Lohn - Ereignis[Ereig_Akt].kosten;
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Sie haben somit einen Verdienst von ' + IntToStr(i) + ' Credits'));
          ;
          Schiff.Guthaben := Schiff.Guthaben + i;
          Schiff.Legal := 0;
          Schiff.LadLegal := 'nein';
          Schiff.Illegal := 0;
          Schiff.LadIlleg := 'nein';
          ;
          erg := datsc;                                                                   //  Serverdatei schreiben
          if (erg = 1) then //? OK
          else begin                                              //N OK
            Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
            prgwo := 0;                                                 //  Ablauf von vorn
          end;                                                        //E if: ok
          ;
        end
        else begin                                                            //N Im richtigen Sektor
          if (schiff.Legal > 0) then
          begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen nach ' + A_Auftr[schiff.Legal].Zielort);
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(A_Auftr[schiff.Legal].Zielsek)));
          end
          else begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen');
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem illegalen Sektor'));
          end;
          erg := 1;                                                                       //  Ok
        end;                                                                      //E if: Im richtigen Sektor
      end
      else begin                                                              //N Schiffstyp 1
        if (B_Auftr[schiff.Legal].Zielsek = Sektor) then
        begin                    //? Im richtigen Sektor
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Willkommen in ' + B_Auftr[schiff.Legal].ZielOrt);
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Raumschiff wird gerade entladen'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Lohn betraegt ' + IntToStr(B_Auftr[schiff.Legal].Lohn) + ' Credits'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ereignis: ' + Ereignis[Ereig_akt].was));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Folgen  : ' + Ereignis[Ereig_akt].defekt));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Kosten  : ' + IntToStr(Ereignis[Ereig_akt].kosten) + ' Credits'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          i := B_Auftr[schiff.Legal].Lohn - Ereignis[Ereig_Akt].kosten;
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Sie haben somit einen Verdienst von ' + IntToStr(i) + ' Credits'));
          ;
          Schiff.Guthaben := Schiff.Guthaben + i;
          Schiff.Legal := 0;
          Schiff.LadLegal := 'nein';
          Schiff.Illegal := 0;
          Schiff.LadIlleg := 'nein';
          ;
          erg := datsc;                                                                   //  Serverdatei schreiben
          if (erg = 1) then //? OK
          else begin                                              //N OK
            Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
            prgwo := 0;                                                 //  Ablauf von vorn
          end;                                                        //E if: ok
          ;
        end
        else begin                                                            //N Im richtigen Sektor
          if (schiff.Legal > 0) then
          begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen nach ' + B_Auftr[schiff.Legal].Zielort);
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(B_Auftr[schiff.Legal].Zielsek)));
          end
          else begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen');
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem illegalen Sektor'));
          end;
          erg := 1;                                                                       //  Ok
        end;                                                                      //E if: Im richtigen Sektor
      end;
    end
    else begin                                                                //N Legaler Sektor
      if (schiff.typ = '1') then
      begin                                            //? Schiffstyp 1
        if (A_Auftr[schiff.Illegal].Zielsek = Sektor) then
        begin                    //? Im richtigen Sektor
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Willkommen in ' + A_Auftr[schiff.Illegal].ZielOrt);
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Raumschiff wird gerade entladen'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Lohn betraegt ' + IntToStr(A_Auftr[schiff.Illegal].Lohn) + ' Credits'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ereignis: ' + Ereignis[Ereig_akt].was));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Folgen  : ' + Ereignis[Ereig_akt].defekt));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Kosten  : ' + IntToStr(Ereignis[Ereig_akt].kosten) + ' Credits'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          i := A_Auftr[schiff.Illegal].Lohn - Ereignis[Ereig_Akt].kosten;
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Sie haben somit einen Verdienst von ' + IntToStr(i) + ' Credits'));
          ;
          Schiff.Guthaben := Schiff.Guthaben + i;
          Schiff.Legal := 0;
          Schiff.ladLegal := 'nein';
          Schiff.Illegal := 0;
          Schiff.LadIlleg := 'nein';
          ;
          erg := datsc;                                                                   //  Serverdatei schreiben
          if (erg = 1) then //? OK
          else begin                                              //N OK
            Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
            prgwo := 0;                                                 //  Ablauf von vorn
          end;                                                        //E if: ok
          ;
        end
        else begin                                                            //N Im richtigen Sektor
          if (schiff.Illegal > 0) then
          begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen nach ' + A_Auftr[schiff.Illegal].Zielort);
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(A_Auftr[schiff.Illegal].Zielsek)));
          end
          else begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen');
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem legalen Sektor'));
          end;
          erg := 1;                                                                       //  Ok
        end;                                                                      //E if: Im richtigen Sektor
      end
      else if (B_Auftr[schiff.Illegal].Zielsek = Sektor) then
      begin                    //? Im richtigen Sektor
        ClientForm1.M_BeEntl.Text := AnsiToUTF8('Willkommen in ' + B_Auftr[schiff.Illegal].ZielOrt);
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Raumschiff wird gerade entladen'));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Lohn betraegt ' + IntToStr(B_Auftr[schiff.Illegal].Lohn) + ' Credits'));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ereignis: ' + Ereignis[Ereig_akt].was));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Folgen  : ' + Ereignis[Ereig_akt].defekt));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Kosten  : ' + IntToStr(Ereignis[Ereig_akt].kosten) + ' Credits'));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
        i := B_Auftr[schiff.Illegal].Lohn - Ereignis[Ereig_Akt].kosten;
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Sie haben somit einen Verdienst von ' + IntToStr(i) + ' Credits'));
        ;
        Schiff.Guthaben := Schiff.Guthaben + i;
        Schiff.Legal := 0;
        Schiff.Ladlegal := 'nein';
        Schiff.Illegal := 0;
        Schiff.LadIlleg := 'nein';
        ;
        erg := datsc;                                                                   //  Serverdatei schreiben
        if (erg = 1) then //? OK
        else begin                                              //N OK
          Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
          prgwo := 0;                                                 //  Ablauf von vorn
        end;                                                        //E if: ok
        ;
      end
      else begin                                                            //N Im richtigen Sektor
        if (schiff.Illegal > 0) then
        begin
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen nach ' + B_Auftr[schiff.Illegal].Zielort);
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(B_Auftr[schiff.Illegal].Zielsek)));
        end
        else begin
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Entladen');
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem legalen Sektor'));
        end;
        erg := 1;                                                                       //  Ok
      end//N Schiffstyp 1
      //E if: Im richtigen Sektor
      ;                                                                        //E if: Schiffstyp 1
    end;                                                                          //E if: Legaler Sektor
    ClientForm1.M_Info.Text := AnsiToUTF8('');
    ClientForm1.M_Info.Lines.Add(AnsiToUTF8(''));
    ClientForm1.M_Info.Lines.Add(AnsiToUTF8('         xxxxxxxxxxxxx               Taste...'));
    ClientForm1.P_BeEntl.Visible := true;
    Schiffanz;
  end
  else erg := 1//  Ok
  ;
  Entladen := erg;
end;
//******************************************************************************
function beladen (init: boolean): byte;
var
  erg: byte;
begin
  if (init) then
  begin
    if (Sektor <= 4) then
    begin                                                   //? Legaler Sektor
      if (schiff.typ = '1') then
      begin                                            //? Schiffstyp 1
        if (A_Auftr[schiff.Legal].startsek = Sektor) then
        begin                   //? Im richtigen Sektor
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('');
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Ihr Schiff wurde gerade mit'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(A_Auftr[schiff.Legal].ladung));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('beladen.'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Fliegen Sie bitte zum Entladen nach'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(A_Auftr[schiff.Legal].zielort + ' im Sektor ' + IntToStr(A_Auftr[schiff.Legal].zielsek)));
          ;
          Schiff.LadLegal := 'ja';
          ;
          erg := datsc;                                                                   //  Serverdatei schreiben
          if (erg = 1) then //? OK
          else begin                                              //N OK
            Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
            prgwo := 0;                                                 //  Ablauf von vorn
          end;                                                        //E if: ok
          ;
        end
        else begin                                                            //N Im richtigen Sektor
          if (schiff.Legal > 0) then
          begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen nach ' + A_Auftr[schiff.Legal].startort);
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(A_Auftr[schiff.Legal].startsek)));
          end
          else begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen');
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem illegalen Sektor'));
          end;
          erg := 1;                                                                       //  Ok
        end;                                                                      //E if: Im richtigen Sektor
      end
      else begin                                                              //N Schiffstyp 1
        if (B_Auftr[schiff.Legal].startsek = Sektor) then
        begin                   //? Im richtigen Sektor
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Ihr Schiff wurde gerade mit');
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(B_Auftr[schiff.Legal].ladung));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('beladen.'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Fliegen Sie bitte zum Entladen nach'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(B_Auftr[schiff.Legal].zielort + ' im Sektor ' + IntToStr(B_Auftr[schiff.Legal].zielsek)));
          ;
          Schiff.LadLegal := 'ja';
          ;
          erg := datsc;                                                                   //  Serverdatei schreiben
          if (erg = 1) then //? OK
          else begin                                              //N OK
            Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
            prgwo := 0;                                                 //  Ablauf von vorn
            erg := 0;
          end;                                                        //E if: ok
          ;
        end
        else begin                                                            //N Im richtigen Sektor
          if (schiff.Legal > 0) then
          begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen nach ' + B_Auftr[schiff.Legal].startort);
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(B_Auftr[schiff.Legal].startsek)));
          end
          else begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen');
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem illegalen Sektor'));
          end;
          erg := 1;                                                                       //  Ok
        end;                                                                      //E if: Im richtigen Sektor
      end;                                                                        //E if: Schiffstyp 1
    end
    else begin                                                                //N Legaler Sektor
      if (schiff.typ = '1') then
      begin                                            //? Schiffstyp 1
        if (A_Auftr[schiff.Illegal].startsek = Sektor) then
        begin                   //? Im richtigen Sektor
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Ihr Schiff wurde gerade mit');
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(A_Auftr[schiff.Illegal].ladung));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('beladen.'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Fliegen Sie bitte zum Entladen nach'));
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(A_Auftr[schiff.Illegal].zielort + ' im Sektor ' + IntToStr(A_Auftr[schiff.Illegal].zielsek)));
          ;
          Schiff.LadIlleg := 'ja';
          ;
          erg := datsc;                                                                   //  Serverdatei schreiben
          if (erg = 1) then //? OK
          else begin                                              //N OK
            Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
            prgwo := 0;                                                 //  Ablauf von vorn
            erg := 0;
          end;                                                        //E if: ok
          ;
        end
        else begin                                                            //N Im richtigen Sektor
          if (schiff.Illegal > 0) then
          begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen nach ' + A_Auftr[schiff.Illegal].startort);
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(A_Auftr[schiff.Illegal].startsek)));
          end
          else begin
            ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen');
            ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem legalen Sektor'));
          end;
          erg := 1;                                                                       //  Ok
        end;                                                                      //E if: Im richtigen Sektor
      end
      else if (B_Auftr[schiff.Illegal].startsek = Sektor) then
      begin                   //? Im richtigen Sektor
        ClientForm1.M_BeEntl.Text := AnsiToUTF8('Ihr Schiff wurde gerade mit');
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(''));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(B_Auftr[schiff.Illegal].ladung));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('beladen.'));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('Fliegen Sie bitte zum Entladen nach'));
        ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8(B_Auftr[schiff.Illegal].zielort + ' im Sektor ' + IntToStr(B_Auftr[schiff.Illegal].zielsek)));
        ;
        Schiff.LadIlleg := 'ja';
        ;
        erg := datsc;                                                                   //  Serverdatei schreiben
        if (erg = 1) then //? OK
        else begin                                              //N OK
          Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
          prgwo := 0;                                                 //  Ablauf von vorn
          erg := 0;
        end;                                                        //E if: ok
        ;
      end
      else begin                                                            //N Im richtigen Sektor
        if (schiff.Illegal > 0) then
        begin
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen nach ' + B_Auftr[schiff.Illegal].startort);
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('im Sektor ' + IntToStr(B_Auftr[schiff.Illegal].startsek)));
        end
        else begin
          ClientForm1.M_BeEntl.Text := AnsiToUTF8('Bitte fliegen Sie zum Beladen');
          ClientForm1.M_BeEntl.Lines.Add(AnsiToUTF8('zu einem legalen Sektor'));
        end;
        erg := 1;                                                                       //  Ok
      end//N Schiffstyp 1
      //E if: Im richtigen Sektor
      ;                                                                        //E if: Schiffstyp 1
    end;                                                                          //E if: Legaler Sektor
    ClientForm1.M_Info.Text := AnsiToUTF8('');
    ClientForm1.M_Info.Lines.Add(AnsiToUTF8(''));
    ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                              ... bitte Taste'));
    ClientForm1.P_BeEntl.Visible := true;
    Schiffanz;
  end
  else erg := 1//  Ok
  ;
  beladen := erg;
end;
//******************************************************************************
procedure AuftrSchr;
var
  erg: byte;
begin
  if (Sektor <= 4) then
  begin                                                   //? Legaler Sektor
    Schiff.Legal := W_Auftr[W_Aktiv].nr;                                          //  Beladen
    Schiff.LadLegal := 'nein';
    Schiff.Illegal := 0;                                                          //  Kein Illegaler Auftrag
    Schiff.LadIlleg := 'nein';
  end
  else begin                                                                //N Legaler Sektor
    Schiff.Illegal := W_Auftr[W_Aktiv].nr;                                         //  Beladen
    Schiff.LadIlleg := 'nein';
    Schiff.Legal := 0;                                                            //  Kein legaler Auftrag
    Schiff.LadLegal := 'nein';
  end;                                                                          //E if: Legaler Sektor
  erg := datsc;                                                                   //  Serverdatei schreiben
  if (erg = 1) then ClientForm1.M_Info.Text := AnsiToUTF8('Gute Reise zum Sektor')//? OK
  else Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0)//N OK
  //  Anzeige
  ;                                                        //E if: ok
end;
//******************************************************************************
procedure PrgPathLesen;
var  i, j: integer;
begin
  i := 0;                                                                    //  Anfang Programmname = 0
  ProgrammPath := ParamStr(0);                                               //  Pfad der programm EXE ermitteln
  for j := 1 to length(ProgrammPath) do
    if ProgrammPath[j] = '\' then i := j//? Anfang Dateiname
  //  Position im String merken
  //S F�r alle Zeichen des Aufrufstrings
  //E Anfang Dateiname
  ;                                                                       //E S.: F�r alle Zeichen des Aufrufstrings
  ProgrammPath := copy(ProgrammPath, 1, i);                                    //  Pfad ermitteln
end;
//******************************************************************************
procedure SetSektor (egSektor: integer);
begin
  case egSektor of
  1: if IniSektor = 0 then
    begin                                            {? �ndern m�glich }
      sektor := 1;                                                           {  Sektor 1 }
      ClientForm1.L_Sektor.Caption := 'Raumsektor 1';
    end;{E if: �ndern m�glich }
  2: if IniSektor = 0 then
    begin                                            {? �ndern m�glich }
      sektor := 2;                                                           {  Sektor 1 }
      ClientForm1.L_Sektor.Caption := 'Raumsektor 2';
    end;{E if: �ndern m�glich }
  3: if IniSektor = 0 then
    begin                                            {? �ndern m�glich }
      sektor := 3;                                                           {  Sektor 1 }
      ClientForm1.L_Sektor.Caption := 'Raumsektor 3';
    end;{E if: �ndern m�glich }
  4: if IniSektor = 0 then
    begin                                            {? �ndern m�glich }
      sektor := 4;                                                           {  Sektor 1 }
      ClientForm1.L_Sektor.Caption := 'Raumsektor 4';
    end;{E if: �ndern m�glich }
  5: if IniSektor = 0 then
    begin                                            {? �ndern m�glich }
      sektor := 5;                                                           {  Sektor 1 }
      UseLesen;
      ClientForm1.L_Sektor.Caption := 'Raumsektor 5';
    end;{E if: �ndern m�glich }
  6: if IniSektor = 0 then
    begin                                            {? �ndern m�glich }
      sektor := 6;                                                           {  Sektor 1 }
      UseLesen;
      ClientForm1.L_Sektor.Caption := 'Raumsektor 6';
    end;{E if: �ndern m�glich }
  7: if IniSektor = 0 then
    begin                                            {? �ndern m�glich }
      sektor := 7;                                                           {  Sektor 1 }
      UseLesen;
      ClientForm1.L_Sektor.Caption := 'Raumsektor 7';
    end;{E if: �ndern m�glich }
  end;
  AuftrLesen;
  Bs_Update;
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
  $1b: begin                                                                  //C ESC
    prgwo := 0;                                                            //  Anfang Programm
    Bs_Update;                                                           //  Bildschirm-Update
    ClientForm1.M_Info.Text := AnsiToUTF8('Bitte identifizieren Sie sich');
    ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                                 1.. Taste'));
  end;
  $0c: ;//C ?

  // $25: begin                                                                  //C Pfeil links
  //     end;
  // $26: begin                                                                  //C Pfeil auf
  //     end;
  // $27: begin                                                                  //C Pfeil rechts
  //     end;
  // $28: begin                                                                  //C Pfeil abw.
  //     end;
  $70: SetSektor(1);//C F1
  //  Sektor setzen

  $71: SetSektor(2);//C F2
  //  Sektor setzen

  $72: SetSektor(3);//C F3
  //  Sektor setzen

  $73: SetSektor(4);//C F4
  //  Sektor setzen

  $74: SetSektor(5);//C F5
  //  Sektor setzen

  $75: SetSektor(6);//C F6
  //  Sektor setzen

  $76: SetSektor(7);//C F7
  //  Sektor setzen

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
        case prgwo of                                                      //> Ablauf
          $00: begin                                                         //C Diskette lesen
            ClientForm1.m_Anz.Text := AnsiToUTF8('');                           //  Memo l�schen
            ClientForm1.M_Anz.SetFocus;                                       //  Tasteneingaben hierher
            if (length(rfid) = 10) then
            begin
              erg := 1;
              Schiff.Nr := StrToInt(rfid);
              rfid := '';                                                 //  Neuer Chip notwendig
            end
            else erg := 0;
            //erg:=usrle;                                                 //  Benutzer lesen
            if (erg = 1) then
            begin                                     //? OK
              erg := datle;                                                 //  Serverdatei lesen
              if (erg = 1) then
              begin                                     //? OK
                Schiffanz;                                              //  Schiff anzeigen
                if (Schiff.Legal > 0) or (Schiff.Illegal > 0) then
                begin    //? Auftrag vorhanden
                  if (Schiff.LadLegal = 'ja')                           //? Schiff beladen
                    or (Schiff.LadIlleg = 'ja') then
                  begin
                    erg := Entladen(true);                              //  Entladen
                    prgwo := $40;
                  end
                  else begin                                        //N Schiff beladen
                    erg := Beladen(true);                                 //  Beladen
                    prgwo := $30;
                  end;
                end
                else begin                                          //N Auftrag vorhanden
                  if (sektor <= 4) then
                  begin                           //? Legaler Sektor
                    AuftrSuchen;                                        //  Auftr�ge
                    erg := AuftrAnz(true);                                //  Auftr�ge anzeigen
                    prgwo := $10;                                         //  Auftrag w�hlen
                  end
                  else begin
                    erg := CodeAnz(true);                                 //  Codeabfrage anzeigen
                    prgwo := $20;                                         //  Codeeingabe
                  end;
                end;
              end
              else begin                                              //N OK
                inc(prgwo);                                               //  Ablauf weiter
                ClientForm1.E_Name.Text := AnsiToUTF8('');
                ClientForm1.P_Name.Top := 200;
                ClientForm1.P_Name.Left := 200;
                ClientForm1.P_Name.Visible := true;
                ClientForm1.E_Name.SetFocus;
              end;                                                        //E if: ok
            end;                                                        //E if: OK
          end;
          $01: if (key = 13) then
              if (length(ClientForm1.E_Name.Text) = 0) then
              begin             //? Noch kein Name
                ClientForm1.E_Name.Text := AnsiToUTF8('');
                ClientForm1.P_Name.Visible := true;
                ClientForm1.E_Name.SetFocus;
              end
              else begin                                            //N Noch kein Name
                if length(ClientForm1.E_Name.Text) > 40 then ClientForm1.E_Name.Text := AnsiToUTF8(copy(ClientForm1.E_Name.Text, 1, 39))//? Text zu lang
                //  Text begrenzen
                ;                                                    //E if: Text zu lang
                Schiff.Captain := ClientForm1.E_Name.Text;                      //  Captain festlegen
                Schiff.Typ := '1';                                        //  Neues Schiff erzeugen
                Schiff.Guthaben := 100000;
                Schiff.Legal := 0;
                Schiff.LadLegal := 'nein';
                Schiff.Illegal := 0;
                Schiff.LadIlleg := 'nein';
                inc(prgwo);                                             //  Ablauf weiter
                ClientForm1.m_Anz.Text := AnsiToUTF8('1');                                  //  Memo l�schen
                ClientForm1.M_Anz.SetFocus;                                   //  Tasteneingaben hierher
                ClientForm1.P_Name.Visible := false;
                erg := datsc;                                             //  Serverdatei lesen
                if (erg = 1) then
                begin                                 //? OK
                  Schiffanz;                                            //  Schiff anzeigen
                  if (Schiff.Legal > 0) or (Schiff.Illegal > 0) then
                  begin    //? Auftrag vorhanden
                    if (Schiff.LadLegal = 'ja')                           //? Schiff beladen
                      or (Schiff.LadIlleg = 'ja') then
                    begin
                      erg := Entladen(true);                              //  Entladen
                      prgwo := $40;
                    end
                    else begin                                        //N Schiff beladen
                      erg := Beladen(true);                                 //  Beladen
                      prgwo := $30;
                    end;
                  end
                  else begin                                          //N Auftrag vorhanden
                    if (sektor <= 4) then
                    begin                           //? Legaler Sektor
                      AuftrSuchen;                                        //  Auftr�ge
                      erg := AuftrAnz(true);                                //  Auftr�ge anzeigen
                      prgwo := $10;                                         //  Auftrag w�hlen
                    end
                    else begin
                      erg := CodeAnz(true);                                 //  Codeabfrage anzeigen
                      prgwo := $20;                                         //  Codeeingabe
                    end;
                  end;
                end
                else begin                                              //N OK
                  Application.MessageBox('Netzwerkfehler: Mitarbeiter verstaendigen', '', 0);     //  Anzeige
                  prgwo := 0;                                                 //  Ablauf von vorn
                end;                                                        //E if: ok
              end//? Cr
            //E if: Noch kein Name
            ;//C Captain abfragen
          //E if: Cr

          $10: begin                                                         //C Legalen Auftrag suchen
            erg := Auftranz(false);
            if (erg > 0) then
            begin                                     //? Auftrag gew�hlt
              AuftrSchr;                                                //  Schiff beladen
              prgwo := 0;                                                            //  Anfang Programm
              Bs_Update;                                                           //  Bildschirm-Update
              ClientForm1.M_Info.Text := AnsiToUTF8('Bitte identifizieren Sie sich');
              ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                               ... Ausweis'));
            end;
          end;
          $20: begin                                                         //C Illegalen Auftrag suchen
            erg := CodeAnz(false);
            if (erg = 1) then inc(prgwo)//? Auftrag gew�hlt
            else if (erg = $ff) then
            begin
              prgwo := 0;                                                            //  Anfang Programm
              Bs_Update;                                                           //  Bildschirm-Update
              ClientForm1.M_Info.Text := AnsiToUTF8('Bitte identifizieren Sie sich');
              ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                                 3.. Taste'));
            end;
          end;
          $21: if key = 13 then
            begin
              AuftrSchr;                                                //  Schiff beladen
              prgwo := 0;                                                            //  Anfang Programm
              Bs_Update;                                                           //  Bildschirm-Update
              ClientForm1.M_Info.Text := AnsiToUTF8('Bitte identifizieren Sie sich');
              ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                                 4.. Taste'));
            end;//C Illegalen Auftrag suchen

          $30: begin                                                         //C Beladen
            erg := Beladen(false);
            prgwo := 0;                                                            //  Anfang Programm
            Bs_Update;                                                           //  Bildschirm-Update
            ClientForm1.M_Info.Text := AnsiToUTF8('Bitte identifizieren Sie sich');
            ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                               ... Ausweis'));
          end;
          $40: begin                                                         //C Entladen
            erg := Entladen(false);
            prgwo := 0;                                                            //  Anfang Programm
            Bs_Update;                                                           //  Bildschirm-Update
            ClientForm1.M_Info.Text := AnsiToUTF8('Bitte identifizieren Sie sich');
            ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                               ... Ausweis'));
          end;
          else
          begin
            prgwo := 0;
            Bs_Update;                                                           //  Bildschirm-Update
            ClientForm1.M_Info.Text := AnsiToUTF8('Bitte identifizieren Sie sich');
            ClientForm1.M_Info.Lines.Add(AnsiToUTF8('                                 7.. Taste'));
          end;
        end//? Tastertureingabe
      //E case prgwo
      ;                                                                   //E if: Tastertureingabe
      rfid := '';                                                              //  Neuer Chip notwendig
    end;                                                                     //E Nummer
  end;                                                                       //E case: Taste, else
  end;                                                                          //E case: Taste
end;                                                                            //E procedure
//******************************************************************************
function OLActiveCaption: string;
var
  Handle: THandle;
  Len: LongInt;
  Title: string;
begin
  Handle := GetForegroundWindow;
  Len := GetWindowTextLength(Handle) + 1;
  SetLength(Title, Len);
  GetWindowText(Handle, PChar(Title), Len);
  OLActiveCaption := TrimRight(Title);
end;
//******************************************************************************
procedure TClientForm1.FormCreate (Sender: TObject);
var
  h: THandle;
begin
  Randomize;
  keypreview := true;
  h := GetSystemMenu(Handle, False);
  if h <> 0 then
  begin
    DeleteMenu(h, SC_CLOSE, MF_BYCOMMAND);
    DrawMenuBar(Handle);
  end;
  //Fehler:=$0000;                                                                //  Kein Fehler
  PrgPathLesen;                                                                 //  Startpfad lesen
  IniLesen;                                                                     //  Ini-File lesen
  AuftrLesen;
  EreignLesen;
  UseLesen;                                                                     //  Benutzte Codes lesen
  Bs_Update;                                                                    //  Bildschirm-Update
end;

procedure TClientForm1.Button1Click (Sender: TObject);
begin
  Application.MessageBox('Netzwerkfehler', '', 0);
end;

procedure TClientForm1.FormKeyDown (Sender: TObject; var Key: Word;
Shift: TShiftState);
begin
  Tastenaw(Key);                                                                     //  Tasten auswerten
end;

procedure TClientForm1.Timer1Timer (Sender: TObject);
begin
  random(10000);
end;

end.
