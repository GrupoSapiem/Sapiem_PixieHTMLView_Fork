unit Pixie.SpellCheck;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

uses
  SysUtils, Classes
  {$IFNDEF FPC}, IOUtils{$ENDIF};

type
  TPixieStringArray = array of string;

  TPixieSpellingError = record
    Start: Integer;
    Length: Integer;
    Line: Integer;
    Word: string;
    Suggestions: string;
  end;

  TPixieSpellingErrors = array of TPixieSpellingError;

  IPixieSpellChecker = interface
    ['{7E4A2F58-9C31-4B6D-8A7E-2D5F1B9C3E40}']
    function Check(const AText: string;
      out Errors: TPixieSpellingErrors): Boolean;
    function Suggest(const AWord: string;
      out Suggestions: TPixieStringArray): Boolean;
    procedure Add(const AWord: string);
    procedure Ignore(const AWord: string);
  end;

  IPixieAutoCorrect = interface
    ['{0C7F4B8E-7A6D-4B2C-9F51-8D3A6E2B4C10}']
    function Lookup(const AWord: string; out ACorrection: string): Boolean;
    procedure AddPair(const AMisspelled, ACorrected: string);
    procedure SetFileName(const AFileName: string);
  end;

  TPixieAutoCorrectDictionary = class(TInterfacedObject, IPixieAutoCorrect)
  private
    FEntries: TStringList;
    FFileName: string;
    FFileAge: Double;
    procedure ReloadIfNeeded;
    procedure PutPair(const AMisspelled, ACorrected: string);
  public
    constructor Create;
    destructor Destroy; override;
    function Lookup(const AWord: string; out ACorrection: string): Boolean;
    procedure AddPair(const AMisspelled, ACorrected: string);
    procedure SetFileName(const AFileName: string);
    function LoadFromFile(const AFileName: string): Boolean;
    function SaveToFile(const AFileName: string): Boolean;
  end;

function NormalizePixieDictionaryName(const AName: string): string;
function PixieDictionaryFileName(const AName: string): string;

implementation

function NormalizePixieDictionaryName(const AName: string): string;
var
  I, P: Integer;
begin
  Result := Trim(AName);
  P := LastDelimiter('\/', Result);
  if P > 0 then
    Delete(Result, 1, P);
  for I := 1 to Length(Result) do
    if (Result[I] = '<') or (Result[I] = '>') or (Result[I] = '/') or
       (Result[I] = '\') or (Result[I] = ':') or (Result[I] = '*') or
       (Result[I] = '?') or (Result[I] = '"') or (Result[I] = '|') then
      Result[I] := '_';
  Result := ChangeFileExt(Result, '');
  Result := Trim(Result);
  if Result = '' then
    Result := 'pixie-autocorrect';
end;

function PixieDictionaryFileName(const AName: string): string;
var
  Dir: string;
begin
  Dir := ExtractFilePath(ParamStr(0));
  if Dir <> '' then
    Dir := IncludeTrailingPathDelimiter(Dir);
  Result := Dir + NormalizePixieDictionaryName(AName) + '.pdict';
end;

function AutoCorrectFileStamp(const AFileName: string): Double;
begin
  if AFileName = '' then
    Exit(-1);
  {$IFDEF FPC}
  if not FileExists(AFileName) then
    Exit(-1);
  Result := FileAge(AFileName);
  {$ELSE}
  if not TFile.Exists(AFileName) then
    Exit(-1);
  Result := TFile.GetLastWriteTime(AFileName);
  {$ENDIF}
end;

function EncodeAutoCorrectPart(const S: string): string;
begin
  Result := StringReplace(S, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, '=', '\=', [rfReplaceAll]);
  Result := StringReplace(Result, #10, '\n', [rfReplaceAll]);
  Result := StringReplace(Result, #13, '\r', [rfReplaceAll]);
  Result := StringReplace(Result, #9, '\t', [rfReplaceAll]);
end;

function DecodeAutoCorrectPart(const S: string): string;
var
  I: Integer;
begin
  Result := '';
  I := 1;
  while I <= Length(S) do
  begin
    if (S[I] = '\') and (I < Length(S)) then
    begin
      Inc(I);
      case S[I] of
        'n': Result := Result + #10;
        'r': Result := Result + #13;
        't': Result := Result + #9;
      else
        Result := Result + S[I];
      end;
    end
    else
      Result := Result + S[I];
    Inc(I);
  end;
end;

function SplitAutoCorrectLine(const Line: string;
  out AKey, AValue: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  AKey := '';
  AValue := '';
  I := 1;
  while I <= Length(Line) do
  begin
    if (Line[I] = '\') and (I < Length(Line)) then
      Inc(I, 2)
    else if Line[I] = '=' then
    begin
      AKey := Copy(Line, 1, I - 1);
      AValue := Copy(Line, I + 1, Length(Line) - I);
      Result := True;
      Exit;
    end
    else
      Inc(I);
  end;
end;

constructor TPixieAutoCorrectDictionary.Create;
begin
  inherited Create;
  FEntries := TStringList.Create;
  FEntries.Sorted := True;
  FEntries.Duplicates := dupIgnore;
  FEntries.CaseSensitive := False;
  FEntries.NameValueSeparator := '=';
  FFileAge := -2;
end;

destructor TPixieAutoCorrectDictionary.Destroy;
begin
  FEntries.Free;
  inherited Destroy;
end;

procedure TPixieAutoCorrectDictionary.ReloadIfNeeded;
var
  Age: Double;
begin
  if FFileName = '' then
    Exit;
  Age := AutoCorrectFileStamp(FFileName);
  if Age = FFileAge then
    Exit;
  FEntries.Clear;
  if Age <> -1 then
    LoadFromFile(FFileName);
  FFileAge := Age;
end;

procedure TPixieAutoCorrectDictionary.PutPair(const AMisspelled,
  ACorrected: string);
var
  Key, Correction, EncodedKey, Line: string;
  Index: Integer;
begin
  Key := AnsiLowerCase(Trim(AMisspelled));
  Correction := Trim(ACorrected);
  if (Key = '') or (Correction = '') or SameText(Key, Correction) then
    Exit;
  EncodedKey := EncodeAutoCorrectPart(Key);
  Line := EncodedKey + FEntries.NameValueSeparator +
    EncodeAutoCorrectPart(Correction);
  Index := FEntries.IndexOfName(EncodedKey);
  if Index >= 0 then
  begin
    if FEntries[Index] = Line then
      Exit;
    FEntries.Delete(Index);
  end;
  FEntries.Add(Line);
end;

function TPixieAutoCorrectDictionary.Lookup(const AWord: string;
  out ACorrection: string): Boolean;
var
  Key: string;
  Index: Integer;
begin
  ACorrection := '';
  ReloadIfNeeded;
  Key := AnsiLowerCase(Trim(AWord));
  if Key = '' then
    Exit(False);
  Index := FEntries.IndexOfName(EncodeAutoCorrectPart(Key));
  if Index < 0 then
    Exit(False);
  ACorrection := DecodeAutoCorrectPart(FEntries.ValueFromIndex[Index]);
  Result := ACorrection <> '';
end;

procedure TPixieAutoCorrectDictionary.AddPair(const AMisspelled,
  ACorrected: string);
begin
  ReloadIfNeeded;
  PutPair(AMisspelled, ACorrected);
  if FFileName <> '' then
    SaveToFile(FFileName);
end;

procedure TPixieAutoCorrectDictionary.SetFileName(const AFileName: string);
begin
  FFileName := AFileName;
  FFileAge := -2;
  ReloadIfNeeded;
end;

function TPixieAutoCorrectDictionary.LoadFromFile(
  const AFileName: string): Boolean;
var
  Lines: TStringList;
  I: Integer;
  EncodedKey, EncodedValue, Key, Value: string;
begin
  Result := False;
  if not FileExists(AFileName) then
    Exit;
  Lines := TStringList.Create;
  try
    {$IFDEF FPC}
    Lines.LoadFromFile(AFileName);
    {$ELSE}
    Lines.LoadFromFile(AFileName, TEncoding.UTF8);
    {$ENDIF}
    FEntries.Clear;
    for I := 0 to Lines.Count - 1 do
    begin
      if Trim(Lines[I]) = '' then
        Continue;
      if Copy(Trim(Lines[I]), 1, 1) = '#' then
        Continue;
      if not SplitAutoCorrectLine(Lines[I], EncodedKey, EncodedValue) then
        Continue;
      Key := DecodeAutoCorrectPart(Trim(EncodedKey));
      Value := DecodeAutoCorrectPart(Trim(EncodedValue));
      PutPair(Key, Value);
    end;
    FFileName := AFileName;
    FFileAge := AutoCorrectFileStamp(AFileName);
    Result := True;
  finally
    Lines.Free;
  end;
end;

function TPixieAutoCorrectDictionary.SaveToFile(
  const AFileName: string): Boolean;
var
  Lines: TStringList;
  Dir: string;
  I: Integer;
begin
  Result := False;
  if AFileName = '' then
    Exit;
  Dir := ExtractFilePath(AFileName);
  if (Dir <> '') and (not DirectoryExists(Dir)) then
    ForceDirectories(Dir);
  Lines := TStringList.Create;
  try
    for I := 0 to FEntries.Count - 1 do
      Lines.Add(FEntries[I]);
    {$IFDEF FPC}
    Lines.SaveToFile(AFileName);
    {$ELSE}
    Lines.SaveToFile(AFileName, TEncoding.UTF8);
    {$ENDIF}
    FFileName := AFileName;
    FFileAge := AutoCorrectFileStamp(AFileName);
    Result := True;
  finally
    Lines.Free;
  end;
end;

end.
