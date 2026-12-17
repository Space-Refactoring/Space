program space;

{$MODE Delphi}

uses
  Forms,
  clientunit, Interfaces {ClientForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TClientForm, ClientForm);
  Application.Run;
end.
