unit TestPolizei;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, fpcunit, testregistry, polizeiunit;

type
  TTestPolizei = class(TTestCase)
  published
    procedure TestPolizeiMemo1ColorNotIllegal;
  end;

implementation

procedure TTestPolizei.TestPolizeiMemo1ColorNotIllegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  assertEquals(Form1.Memo1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiLabel1ColorNotIllegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  assertEquals(Form1.Label1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiEdit1ColorNotIllegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  assertEquals(Form1.Edit1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiMemo1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  assertEquals(Form1.Memo1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiLabel1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  assertEquals(Form1.Label1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiEdit1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  assertEquals(Form1.Edit1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiMemo1Lines0;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  assertEquals(Form1.Memo1.Lines[9], AnsiToUTF8("Illegaler Auftrag: 0"));
end;

procedure TTestPolizei.TestPolizeiMemo1Lines1;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  assertEquals(Form1.Memo1.Lines[9], AnsiToUTF8("Illegaler Auftrag: 1"));
end;

procedure TTestPolizei.TestPolizeiMemo1Lines1Negative;
begin
  polizeiunit.Schiff.Illegal := -1;
  polizeiunit.polizei;
  assertEquals(Form1.Memo1.Lines[9], AnsiToUTF8("Illegaler Auftrag: -1"));
end;

procedure TTestPolizei.TestPolizeiMemo1Lines1;
begin
  polizeiunit.Schiff.Illegal := 2147483647;
  polizeiunit.polizei;
  assertEquals(Form1.Memo1.Lines[9], AnsiToUTF8("Illegaler Auftrag: 2147483647"));
end;

initialization
  RegisterTest(TTestPolizei);

end.
