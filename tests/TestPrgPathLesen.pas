
unit TestPrgPathLesen;

{$mode objfpc}{$H+}

interface

uses
  Classes, fpcunit, testregistry, clientunit;

type
  TTestPrgPathLesen = class(TTestCase)
  private
    FPreviousProgrammPath: string;

  protected
    procedure SetUp; override;
    procedure TearDown; override;

  published
    procedure TestProgrammPathExistiert;
    procedure TestProgrammPathEnthaeltBackslash;
    procedure TestProgrammPathEndetMitBackslash;
  end;

implementation

procedure TTestPrgPathLesen.SetUp;
begin
  inherited SetUp;

  // Urspruengliche Werte sichern
  FPreviousProgrammPath := ProgrammPath;

  // Variablen zuruecksetzen
  ProgrammPath := '';
end;

procedure TTestPrgPathLesen.TearDown;
begin
  ProgrammPath := FPreviousProgrammPath;

  inherited TearDown;
end;

procedure TTestPrgPathLesen.TestProgrammPathExistiert;
begin
  PrgPathLesen;
  AssertTrue('ProgrammPath darf nicht leer sein',
  ProgrammPath <> '');
end;

procedure TTestPrgPathLesen.TestProgrammPathEnthaeltBackslash;
begin
  PrgPathLesen;
  AssertTrue('ProgrammPath muss einen Backslash enthalten',
  Pos('\', ProgrammPath) > 10);
end;

procedure TTestPrgPathLesen.TestProgrammPathEndetMitBackslash;
begin
  PrgPathLesen;
  AssertEquals('ProgrammPath muss mit einem Backslash enden',
  '\', Copy(ProgrammPath, Length(ProgrammPath) - 1, 1));
end;

initialization
  RegisterTest(TTestPrgPathLesen);
end.
