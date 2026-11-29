unit TestUsrle;

{$mode objfpc}{$H+}

interface

uses
  Classes, fpcunit, testregistry, Unit1;

type
  TTestUsrle = class(TTestCase)
  published
    procedure TestUsrle;
  end;

implementation

procedure TTestUsrle.TestUsrle;
begin
  AssertEquals('Hello World', 'Hello World');
end;

initialization
  RegisterTest(TTestUsrle);
end.