program TestRunner;

{$mode objfpc}{$H+}

uses
  Interfaces,
  Forms,
  consoletestrunner,
  TestPolizei,
  DatleTest,
  TestAUseSchreiben;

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
