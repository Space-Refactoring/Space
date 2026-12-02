program TestRunner;

{$mode objfpc}{$H+}

uses
  consoletestrunner,
  TestDatle;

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
