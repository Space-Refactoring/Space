program TestRunner;

{$mode objfpc}{$H+}

uses
  Interfaces,
  Forms,
  consoletestrunner,
  TestHelloWorld,
  TestPolizei,
  TestPrgPathLesen;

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
