unit Pixie.ElForm;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

uses
  Classes, SysUtils,
  Pixie.Types, Pixie.WebColor,
  Pixie.Element, Pixie.HtmlTag;

type
  TPixieElFieldSet = class(TPixieHtmlTag)
  end;

  TPixieElLegend = class(TPixieHtmlTag)
  end;

  TPixieElDataList = class(TPixieHtmlTag)
  end;

  TPixieElOptGroup = class(TPixieHtmlTag)
  end;

  TPixieElOption = class(TPixieHtmlTag)
  private
    FSelected: Boolean;
    FCapturedSelected: Boolean;
    FCapturedSelectedValid: Boolean;
    procedure SetSelected(AValue: Boolean);
  public
    constructor Create(ADoc: TObject);
    procedure ParseAttributes; override;
    procedure CaptureRuntimeState; override;
    procedure RestoreRuntimeState; override;
    function GetOptionValue: string;
    property Selected: Boolean read FSelected write SetSelected;
  end;

  TPixieElSelect = class(TPixieHtmlTag)
  private
    FCapturedValue: string;
    FCapturedValueValid: Boolean;
    function FirstEnabledOption: TPixieElOption;
    function SelectedOption: TPixieElOption;
  public
    function IsReplaced: Boolean; override;
    procedure ParseAttributes; override;
    procedure CaptureRuntimeState; override;
    procedure RestoreRuntimeState; override;
    procedure GetContentSize(var Sz: TPixieSize;
      MaxWidth: TPixiePixel); override;
    procedure Draw(Hdc: PtrUInt; X, Y: TPixiePixel;
      Clip: PPixiePosition; Ri: Pointer); override;
    function CreateRenderItem(ParentRi: Pointer): Pointer; override;
    function DumpGetName: string; override;
    function GetValue: string;
  end;

procedure CollectFormOptions(El: TPixieElement; List: TList);

function GetFormOptions(El: TPixieElement): TList;

function FormOptionLabel(Opt: TPixieElOption): string;

function FormOptionDisabled(Opt: TPixieElOption): Boolean;

implementation

uses
  Pixie.Utils,
  Pixie.Container, Pixie.Canvas, Pixie.NativeContainer,
  Pixie.RenderItem, Pixie.RenderInput;

function HasDisabledAttr(Tag: TPixieHtmlTag): Boolean;
begin
  Result := Tag.GetAttr('disabled', #1) <> #1;
end;

function IsOptionDisabled(Opt: TPixieElOption): Boolean;
var
  P: TPixieElement;
begin
  Result := False;
  if Opt = nil then Exit;
  if HasDisabledAttr(Opt) then
    Exit(True);
  P := Opt.Parent;
  while P <> nil do
  begin
    if (P is TPixieElOptGroup) and HasDisabledAttr(TPixieHtmlTag(P)) then
      Exit(True);
    P := P.Parent;
  end;
end;

function OptionLabel(Opt: TPixieElOption): string;
var
  S: string;
begin
  Result := '';
  if Opt = nil then Exit;
  Result := Opt.GetAttr('label', '');
  if Result = '' then
  begin
    S := '';
    Opt.GetText(S);
    Result := PixieTrim(S);
  end;
end;

function FormOptionLabel(Opt: TPixieElOption): string;
begin
  Result := OptionLabel(Opt);
end;

function FormOptionDisabled(Opt: TPixieElOption): Boolean;
begin
  Result := IsOptionDisabled(Opt);
end;

procedure CollectFormOptions(El: TPixieElement; List: TList);
var
  I: Integer;
  Ch: TPixieElement;
begin
  if El = nil then Exit;
  if El is TPixieElOption then
  begin
    List.Add(El);
    Exit;
  end;
  for I := 0 to El.Children.Count - 1 do
  begin
    Ch := El.Children[I];
    if (Ch is TPixieElOption) or (Ch is TPixieElOptGroup) or (Ch is TPixieHtmlTag) then
      CollectFormOptions(Ch, List);
  end;
end;

function GetFormOptions(El: TPixieElement): TList;
begin
  Result := TList.Create;
  CollectFormOptions(El, Result);
end;

function GetOptions(Select: TPixieElSelect): TList;
begin
  Result := GetFormOptions(Select);
end;

{ TPixieElOption }

constructor TPixieElOption.Create(ADoc: TObject);
begin
  inherited Create(ADoc);
  FSelected := False;
  FCapturedSelected := False;
  FCapturedSelectedValid := False;
end;

procedure TPixieElOption.SetSelected(AValue: Boolean);
begin
  if FSelected = AValue then Exit;
  FSelected := AValue;
  if FSelected then
    SetAttr('selected', '')
  else
    FAttrs.Remove('selected');
end;

procedure TPixieElOption.ParseAttributes;
begin
  FSelected := GetAttr('selected', #1) <> #1;
  inherited ParseAttributes;
end;

procedure TPixieElOption.CaptureRuntimeState;
begin
  inherited CaptureRuntimeState;
  FCapturedSelected := FSelected;
  FCapturedSelectedValid := True;
end;

procedure TPixieElOption.RestoreRuntimeState;
begin
  inherited RestoreRuntimeState;
  if FCapturedSelectedValid then
    SetSelected(FCapturedSelected);
end;

function TPixieElOption.GetOptionValue: string;
begin
  if GetAttr('value', #1) <> #1 then
    Result := GetAttr('value', '')
  else
    Result := OptionLabel(Self);
end;

{ TPixieElSelect }

function TPixieElSelect.FirstEnabledOption: TPixieElOption;
var
  Opts: TList;
  I: Integer;
  Opt: TPixieElOption;
begin
  Result := nil;
  Opts := GetOptions(Self);
  try
    for I := 0 to Opts.Count - 1 do
    begin
      Opt := TPixieElOption(Opts[I]);
      if not IsOptionDisabled(Opt) then
        Exit(Opt);
    end;
    if Opts.Count > 0 then
      Result := TPixieElOption(Opts[0]);
  finally
    Opts.Free;
  end;
end;

function TPixieElSelect.SelectedOption: TPixieElOption;
var
  Opts: TList;
  I: Integer;
  Opt: TPixieElOption;
begin
  Result := nil;
  Opts := GetOptions(Self);
  try
    for I := 0 to Opts.Count - 1 do
    begin
      Opt := TPixieElOption(Opts[I]);
      if Opt.Selected then
        Exit(Opt);
    end;
  finally
    Opts.Free;
  end;
end;

function TPixieElSelect.IsReplaced: Boolean;
begin
  Result := True;
end;

procedure TPixieElSelect.ParseAttributes;
var
  Opts: TList;
  I: Integer;
  Opt, First: TPixieElOption;
  HasSelected: Boolean;
begin
  inherited ParseAttributes;
  Opts := GetOptions(Self);
  try
    HasSelected := False;
    for I := 0 to Opts.Count - 1 do
    begin
      Opt := TPixieElOption(Opts[I]);
      if Opt.Selected then
      begin
        HasSelected := True;
        Break;
      end;
    end;
    if (not HasSelected) and (GetAttr('multiple', #1) = #1) then
    begin
      First := FirstEnabledOption;
      if First <> nil then
        First.Selected := True;
    end;
  finally
    Opts.Free;
  end;
end;

procedure TPixieElSelect.CaptureRuntimeState;
var
  Opt: TPixieElOption;
begin
  inherited CaptureRuntimeState;
  Opt := SelectedOption;
  if Opt <> nil then
    FCapturedValue := Opt.GetOptionValue
  else
    FCapturedValue := '';
  FCapturedValueValid := True;
end;

procedure TPixieElSelect.RestoreRuntimeState;
var
  Opts: TList;
  I: Integer;
  Opt: TPixieElOption;
  Matched: Boolean;
  Multiple: Boolean;
begin
  inherited RestoreRuntimeState;
  if not FCapturedValueValid then Exit;
  Multiple := GetAttr('multiple', #1) <> #1;
  Opts := GetOptions(Self);
  try
    Matched := False;
    for I := 0 to Opts.Count - 1 do
    begin
      Opt := TPixieElOption(Opts[I]);
      if Opt.GetOptionValue = FCapturedValue then
      begin
        Opt.Selected := True;
        Matched := True;
        if not Multiple then
          Break;
      end
      else if not Multiple then
        Opt.Selected := False;
    end;
    if (not Matched) and (not Multiple) then
      ParseAttributes;
  finally
    Opts.Free;
  end;
end;

procedure TPixieElSelect.GetContentSize(var Sz: TPixieSize;
  MaxWidth: TPixiePixel);
var
  S: string;
begin
  S := GetValue;
  if S = '' then S := ' ';
  Sz.Width := 120;
  Sz.Height := 22;
  if Length(S) * 7 + 28 > Sz.Width then
    Sz.Width := Length(S) * 7 + 28;
end;

procedure TPixieElSelect.Draw(Hdc: PtrUInt; X, Y: TPixiePixel;
  Clip: PPixiePosition; Ri: Pointer);
var
  P: TPixiePosition;
  Cv: TPixieCanvas;
  Cont: TPixieContainer;
  S: string;
  TextY, ArrowX: Single;
  TextColor: TPixieWebColor;
begin
  inherited Draw(Hdc, X, Y, Clip, Ri);
  if Ri = nil then Exit;
  P := TPixieRenderItem(Ri).Pos;
  P.X := P.X + X;
  P.Y := P.Y + Y;
  if (Clip <> nil) and (not P.DoesIntersect(Clip^)) then Exit;
  Cont := GetDocContainer;
  if (Cont = nil) or not (Cont is TPixieNativeContainer) then Exit;
  Cv := TPixieNativeContainer(Cont).Canvas;
  if Cv = nil then Exit;

  Cv.FillRoundedRect(P.X, P.Y, P.Width, P.Height, 3, TPixieWebColor.Create(255, 255, 255));
  Cv.StrokePath(TPixieWebColor.Create(118, 118, 118), 1);
  Cv.BeginPath;
  Cv.MoveTo(P.X + 3, P.Y);
  Cv.LineTo(P.X + P.Width - 3, P.Y);
  Cv.CurveTo(P.X + P.Width, P.Y, P.X + P.Width, P.Y, P.X + P.Width, P.Y + 3);
  Cv.LineTo(P.X + P.Width, P.Y + P.Height - 3);
  Cv.CurveTo(P.X + P.Width, P.Y + P.Height, P.X + P.Width, P.Y + P.Height, P.X + P.Width - 3, P.Y + P.Height);
  Cv.LineTo(P.X + 3, P.Y + P.Height);
  Cv.CurveTo(P.X, P.Y + P.Height, P.X, P.Y + P.Height, P.X, P.Y + P.Height - 3);
  Cv.LineTo(P.X, P.Y + 3);
  Cv.CurveTo(P.X, P.Y, P.X, P.Y, P.X + 3, P.Y);
  Cv.ClosePath;
  Cv.StrokePath(TPixieWebColor.Create(118, 118, 118), 1);

  S := GetValue;
  TextColor := TPixieWebColor.Create(0, 0, 0);
  TextY := P.Y + (P.Height - FCss.FontMetrics.Height) / 2;
  Cv.DrawText(S, FCss.Font, TextColor, P.X + 6, TextY, P.Width - 24, P.Height);

  ArrowX := P.X + P.Width - 14;
  Cv.BeginPath;
  Cv.MoveTo(ArrowX, P.Y + P.Height * 0.4);
  Cv.LineTo(ArrowX + 4, P.Y + P.Height * 0.6);
  Cv.LineTo(ArrowX + 8, P.Y + P.Height * 0.4);
  Cv.StrokePath(TPixieWebColor.Create(80, 80, 80), 1);
end;

function TPixieElSelect.CreateRenderItem(ParentRi: Pointer): Pointer;
var
  Ret: TPixieRenderInput;
begin
  Ret := TPixieRenderInput.Create(Self);
  Ret.SetParent(TPixieRenderItem(ParentRi));
  Result := Ret;
end;

function TPixieElSelect.DumpGetName: string;
begin
  Result := 'select';
end;

function TPixieElSelect.GetValue: string;
var
  Opt: TPixieElOption;
begin
  Opt := SelectedOption;
  if Opt <> nil then
    Result := OptionLabel(Opt)
  else
    Result := '';
end;

end.
