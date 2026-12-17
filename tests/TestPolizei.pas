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
  PolizeiForm := TPolizeiForm.CreateNew(nil);
  PolizeiForm.Label1 := TLabel.Create(PolizeiForm);
  PolizeiForm.Label1.Parent := PolizeiForm;
  PolizeiForm.Edit1 := TEdit.Create(PolizeiForm);
  PolizeiForm.Edit1.Parent := PolizeiForm;
  PolizeiForm.Memo1 := TMemo.Create(PolizeiForm);
  PolizeiForm.Memo1.Parent := PolizeiForm;
end;

procedure TTestPolizei.TearDown;
begin
  PolizeiForm.Free;
  PolizeiForm := nil;
  inherited TearDown;
end;

procedure TTestPolizei.TestPolizeiMemo1ColorLegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Memo1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiLabel1ColorLegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Label1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiEdit1ColorLegal;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Edit1.Color, clGreen);
end;

procedure TTestPolizei.TestPolizeiMemo1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Memo1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiLabel1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Label1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiEdit1ColorIllegal;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Edit1.Color, clRed);
end;

procedure TTestPolizei.TestPolizeiMemo1Lines0;
begin
  polizeiunit.Schiff.Illegal := 0;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: 0'));
end;

procedure TTestPolizei.TestPolizeiMemo1Lines1;
begin
  polizeiunit.Schiff.Illegal := 1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: 1'));
end;

procedure TTestPolizei.TestPolizeiMemo1LinesNegative;
begin
  polizeiunit.Schiff.Illegal := -1;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: -1'));
end;

procedure TTestPolizei.TestPolizeiMemo1LinesIntLimit;
begin
  polizeiunit.Schiff.Illegal := 2147483647;
  polizeiunit.polizei;
  AssertEquals(PolizeiForm.Memo1.Lines[9], AnsiToUTF8('Illegaler Auftrag: 2147483647'));
end;

initialization
  RegisterTest(TTestPolizei);

end.
