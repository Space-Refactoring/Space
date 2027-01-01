program TestRunner;

{$mode objfpc}{$H+}

uses
  Interfaces,
  Forms,
  consoletestrunner,
  clientunit,
  polizeiunit,
  upgradeunit,
  auswertungunit,
  TestPolizei,
  DatleTest,
  TestPolizeiDatle;

var
  Application: TTestRunner;

begin
  Forms.Application.Initialize;
  Application := TTestRunner.Create(nil);
  try
    Application.Initialize;
    Application.Run;
  finally
    Application.Free;
  end;
end.
