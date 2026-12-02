program space;

{$MODE Delphi}

uses
  Forms,
  clientunit, Interfaces {Form1};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
