program TestRunner;

{$mode objfpc}{$H+}

uses
  Interfaces,
  consoletestrunner,
  UseLesenTest;

var
  Application: TTestRunner;

begin
  Application := TTestRunner.Create(nil);
  try
    Application.Initialize;
    Application.Run;
  finally
    Application.Free;
  end;
end.
