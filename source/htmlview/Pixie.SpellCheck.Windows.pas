unit Pixie.SpellCheck.Windows;

{$IFDEF MSWINDOWS}

interface

uses
  Pixie.SpellCheck, Winapi.SpellCheck;

type
  TPixieWindowsSpellChecker = class(TInterfacedObject, IPixieSpellChecker)
  private
    FChecker: ISpellChecker;
    FLanguage: string;
    function DefaultLanguage: string;
  public
    constructor Create(const ALanguage: string = '');
    function Check(const AText: string;
      out Errors: TPixieSpellingErrors): Boolean;
    function Suggest(const AWord: string;
      out Suggestions: TPixieStringArray): Boolean;
    procedure Add(const AWord: string);
    procedure Ignore(const AWord: string);
  end;

implementation

uses
  SysUtils, System.Win.ComObj, Winapi.Windows, Winapi.ActiveX; //, Winapi.SpellCheck;

const
  IID_ISpellCheckerFactoryLocal: TGUID =
    '{8E018A9D-2415-4677-BF08-794EA61F94BB}';

constructor TPixieWindowsSpellChecker.Create(const ALanguage: string);
var
  Factory: ISpellCheckerFactory;
  Supported: BOOL;
  Lang: string;
begin
  inherited Create;
  Supported := False;
  try
    OleCheck(CoCreateInstance(CLSID_SpellCheckerFactory, nil,
      CLSCTX_INPROC_SERVER, IID_ISpellCheckerFactoryLocal, Factory));
    FLanguage := ALanguage;
    if FLanguage = '' then
      FLanguage := DefaultLanguage;
    Lang := FLanguage;
    if (Factory.IsSupported(PWideChar(Lang), Supported) <> 0) or
       (not Supported) then
    begin
      FLanguage := 'en-US';
      Lang := FLanguage;
    end;
    OleCheck(Factory.CreateSpellChecker(PWideChar(Lang), FChecker));
  except
    FChecker := nil;
  end;
end;

function TPixieWindowsSpellChecker.DefaultLanguage: string;
var
  Buf: array[0..84] of WideChar;
  Len, I: Integer;
begin
  Result := 'en-US';
  Len := GetUserDefaultLocaleName(@Buf[0], Length(Buf));
  if Len <= 1 then
    Exit;
  Result := '';
  for I := 0 to Len - 2 do
    Result := Result + Buf[I];
end;

function TPixieWindowsSpellChecker.Check(const AText: string;
  out Errors: TPixieSpellingErrors): Boolean;
var
  Enum: IEnumSpellingError;
  SpellErr: ISpellingError;
  TextW: string;
  StartIndex, ErrLen: Cardinal;
  Replacement: PWSTR;
  Word, Rep, SuggestionText: string;
  Sugg: TPixieStringArray;
  Action: CORRECTIVE_ACTION;
  N, SIdx: Integer;
begin
  Result := False;
  SetLength(Errors, 0);
  if FChecker = nil then
    Exit;
  TextW := AText;
  Enum := nil;
  if FChecker.ComprehensiveCheck(PWideChar(TextW), Enum) <> 0 then
  begin
    Enum := nil;
    if FChecker.Check(PWideChar(TextW), Enum) <> 0 then
      Exit;
  end;
  while True do
  begin
    SpellErr := nil;
    if Enum.Next(SpellErr) <> 0 then
      Break;
    if SpellErr.get_StartIndex(StartIndex) <> 0 then
      Continue;
    if SpellErr.get_Length(ErrLen) <> 0 then
      Continue;
    if (ErrLen = 0) or (StartIndex >= Cardinal(Length(AText))) then
      Continue;
    Action := CORRECTIVE_ACTION_GET_SUGGESTIONS;
    if (SpellErr.get_CorrectiveAction(Action) = 0) and
       (Action in [CORRECTIVE_ACTION_NONE, CORRECTIVE_ACTION_DELETE]) then
      Continue;
    Word := Copy(AText, Integer(StartIndex) + 1, Integer(ErrLen));
    SetLength(Sugg, 0);
    SuggestionText := '';
    Replacement := nil;
    if SpellErr.get_Replacement(Replacement) = 0 then
    begin
      if Replacement <> nil then
      try
        Rep := string(Replacement);
        if Rep <> '' then
          SuggestionText := Rep;
      finally
        CoTaskMemFree(Replacement);
      end;
    end;
    if SuggestionText = '' then
    begin
      Suggest(Word, Sugg);
      for SIdx := 0 to High(Sugg) do
      begin
        if SuggestionText <> '' then
          SuggestionText := SuggestionText + #10;
        SuggestionText := SuggestionText + Sugg[SIdx];
      end;
    end;
    N := Length(Errors);
    SetLength(Errors, N + 1);
    Errors[N].Start := Integer(StartIndex) + 1;
    Errors[N].Length := Integer(ErrLen);
    Errors[N].Line := -1;
    Errors[N].Word := Word;
    Errors[N].Suggestions := SuggestionText;
  end;
  Result := True;
end;

function TPixieWindowsSpellChecker.Suggest(const AWord: string;
  out Suggestions: TPixieStringArray): Boolean;
var
  Enum: IEnumString;
  WordW: string;
  Item: PWideChar;
  Fetched: LongInt;
  N: Integer;
begin
  Result := False;
  SetLength(Suggestions, 0);
  if (FChecker = nil) or (AWord = '') then
    Exit;
  WordW := AWord;
  if FChecker.Suggest(PWideChar(WordW), Enum) <> 0 then
    Exit;
  while True do
  begin
    Item := nil;
    Fetched := 0;
    if Enum.Next(1, Item, @Fetched) <> 0 then
      Break;
    if Item = nil then
      Break;
    N := Length(Suggestions);
    SetLength(Suggestions, N + 1);
    Suggestions[N] := string(Item);
    CoTaskMemFree(Item);
    if Fetched <= 0 then
      Break;
  end;
  Result := True;
end;

procedure TPixieWindowsSpellChecker.Add(const AWord: string);
var
  W: string;
begin
  if (FChecker = nil) or (AWord = '') then
    Exit;
  W := AWord;
  FChecker.Add(PWideChar(W));
end;

procedure TPixieWindowsSpellChecker.Ignore(const AWord: string);
var
  W: string;
begin
  if (FChecker = nil) or (AWord = '') then
    Exit;
  W := AWord;
  FChecker.Ignore(PWideChar(W));
end;

{$ENDIF}

end.
