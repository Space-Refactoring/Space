unit TestFormCreate;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, SysUtils, fpcunit, testregistry, Unit1;

type
  TTestFormCreate = class(TTestCase)
  published
    procedure EnablesKeyPreview;
  end;

implementation

procedure TTestFormCreate.EnablesKeyPreview;
var
  ConfigFile: string;
  Config: TStringList;
  PreviousConfig: TMemoryStream;
  ConfigExisted: Boolean;
  ProgramPath: string;
  I: Integer;
  J: Integer;
begin
  ProgramPath := ParamStr(0);
  I := 0;
  for J := 1 to Length(ProgramPath) do
    if ProgramPath[J] = '\' then
      I := J;
  ProgramPath := Copy(ProgramPath, 1, I);
  ConfigFile := ProgramPath + 'space.ini';
  ConfigExisted := FileExists(ConfigFile);
  PreviousConfig := TMemoryStream.Create;
  try
    if ConfigExisted then
      PreviousConfig.LoadFromFile(ConfigFile);

    Config := TStringList.Create;
    try
      Config.Add('Sektor');
      Config.Add('0');
      Config.Add('Disk');
      Config.Add('a:\');
      Config.Add('Server');
      Config.Add(GetCurrentDir + '\Server');
      Config.Add('BServer');
      Config.Add('');
      Config.SaveToFile(ConfigFile);
    finally
      Config.Free;
    end;

    Forms.Application.ShowMainForm := False;
    Forms.Application.CreateForm(TForm1, Form1);
    try
      AssertTrue(Form1.KeyPreview);
    finally
      Form1.Free;
      Form1 := nil;
    end;
  finally
    if ConfigExisted then
      PreviousConfig.SaveToFile(ConfigFile)
    else
      DeleteFile(ConfigFile);
    PreviousConfig.Free;
  end;
end;

initialization
  RegisterTest(TTestFormCreate);

end.
