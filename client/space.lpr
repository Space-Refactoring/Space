program space;

{$MODE Delphi}

uses
  Forms,
  clientunit, Interfaces {ClientForm1};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TClientForm1, ClientForm1);
  Application.Run;
end.
