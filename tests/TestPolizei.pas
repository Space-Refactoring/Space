unit TestPolizei;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, StdCtrls, fpcunit, testregistry;

type
  TTestPolizei = class(TTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestPolizeiMemo1ColorLegal;
    procedure TestPolizeiLabel1ColorLegal;
    procedure TestPolizeiEdit1ColorLegal;
    procedure TestPolizeiMemo1ColorIllegal;
    procedure TestPolizeiLabel1ColorIllegal;
    procedure TestPolizeiEdit1ColorIllegal;
    procedure TestPolizeiMemo1Lines0;
    procedure TestPolizeiMemo1Lines1;
    procedure TestPolizeiMemo1LinesNegative;
    procedure TestPolizeiMemo1LinesIntLimit;
  end;

implementation

uses
  polizeiunit;

procedure TTestPolizei.SetUp;
begin
  inherited SetUp;
  PolizeiForm1 := TPolizeiForm1.CreateNew(nil);
  PolizeiForm1.Label1 := TLabel.Create(PolizeiForm1);
  PolizeiForm1.Label1.Parent := PolizeiForm1;
  PolizeiForm1.Edit1 := TEdit.Create(PolizeiForm1);
  PolizeiForm1.Edit1.Parent := PolizeiForm1;
  PolizeiForm1.Memo1 := TMemo.Create(PolizeiForm1);
  PolizeiForm1.Memo1.Parent := PolizeiForm1;
end;

procedure TTestPolizei.TearDown;
begin
  PolizeiForm1.Free;
  PolizeiForm1 := nil;
  inherited TearDown;
end;

procedure TTestPolizei.TestPolizeiMemo1ColorLegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Memo1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiLabel1ColorLegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Label1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiEdit1ColorLegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Edit1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiMemo1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Memo1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiLabel1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Label1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiEdit1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Edit1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiMemo1Lines0;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: 0'));
end;

procedure TTestPolizei.TestPolizeiMemo1Lines1;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: 1'));
end;

procedure TTestPolizei.TestPolizeiMemo1LinesNegative;
begin
  polizeiunit.Schiff.Illegal := -1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: -1'));
end;

procedure TTestPolizei.TestPolizeiMemo1LinesIntLimit;
begin
  polizeiunit.Schiff.Illegal := 2147483647;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm1.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: 2147483647'));
end;

initialization
  RegisterTest(TTestPolizei);

end.
