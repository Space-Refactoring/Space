unit TestPolizei;

{$mode objfpc}{$H+}

interface

uses
  Classes, fpcunit, testregistry, PolizeiUnit1;

type
  TTestPolizei = class(TTestCase)
  published
    procedure TestPolizeixxx;
  end;

implementation

procedure TTestPolizei.TestPolizeixxx;
begin
end;

initialization
  RegisterTest(TTestPolizei);

end.
