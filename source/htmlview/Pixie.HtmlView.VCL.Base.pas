unit Pixie.HtmlView.VCL.Base;

// TPixieHtmlViewBase  abstract Delphi VCL visual control wrapping the
// Pixie HTML rendering engine. Content-source-agnostic: provides paint,
// scrolling, mouse, keyboard, IME, and property forwarding, but exposes
// no public content loaders. Concrete subclasses (TPixieHtmlView,
// TPixieMarkdownView) decide which loaders to expose.

interface

uses
  SysUtils, Classes, Math, Windows, Messages,
  Vcl.Controls, Vcl.Graphics, Vcl.Forms, Vcl.ExtCtrls, Vcl.Menus,
  Pixie.Types, Pixie.WebColor, Pixie.Document, Pixie.Element,
  Pixie.Canvas, Pixie.NativeContainer,
  Pixie.CustomControl.VCL,
  Pixie.SpellCheck, Pixie.SpellCheck.Windows,
  Pixie.HtmlView.Core, Pixie.HtmlTag, Pixie.ElTextInput, Pixie.ElForm;

type
  { TPixieHtmlViewBase }

  TPixieHtmlViewBase = class(TPixieVclCustomControl)
  private
    FCore: TPixieHtmlViewCore;
    FCaretTimer: TTimer;
    FBorderStyle: TBorderStyle;
    FSpellCheckEnabled: Boolean;
    FSpellLanguage: string;
    FSpellChecker: IPixieSpellChecker;
    FSpellCheckerCustom: Boolean;
    FSpellPopup: TPopupMenu;
    FSpellPopupElement: TPixieElTextBase;
    FSpellPopupErrorIndex: Integer;
    FSpellPopupWord: string;
    FSpellPopupSuggestions: TStringList;
    FSpellAddToDictionaryCaption: string;
    FSpellIgnoreAllCaption: string;
    FAutoCorrect: IPixieAutoCorrect;
    FSpellAutoCorrectEnabled: Boolean;
    FSpellAutoCorrectName: string;
    FSpellAutoCorrectFile: string;
    FSpellAutoCorrectCaption: string;

    procedure DoCaretTimer(Sender: TObject);
    procedure SetBorderStyle(Value: TBorderStyle);
    procedure CMShowingChanged(var Msg: TMessage); message CM_SHOWINGCHANGED;
    procedure WMGetDlgCode(var Msg: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure WMIMEStartComposition(var Msg: TMessage); message WM_IME_STARTCOMPOSITION;
    procedure UpdateIMEPosition;
    procedure CreateDefaultSpellChecker;
    function ShowSpellingPopup(X, Y: Integer): Boolean;
    procedure SpellingMenuClick(Sender: TObject);

    procedure HostInvalidate;
    procedure HostInvalidateRect(const R: TPixiePosition);
    procedure HostSetCursor(ACursor: TPixieCursorKind);
    procedure HostSetFocus;
    function HostGetViewWidth: TPixiePixel;
    function HostGetViewHeight: TPixiePixel;
    function HostGetScaleFactor: Single;
    function HostGetBackgroundColor: TPixieWebColor;
    procedure HostCopyToClipboard(const Text: string);
    function HostGetTickCount: UInt64;
    procedure HostResetCaret;
    procedure HostUpdateIME;
    function HostPickDateTime(const InputType, CurrentValue: string; const Anchor: TPixiePosition; out NewValue: string): Boolean;

    function GetDocument: TPixieDocument;
    function GetContentHeight: TPixiePixel;
    function GetScrollY: TPixiePixel;
    procedure SetScrollY(Value: TPixiePixel);
    function GetLines: TStrings;
    procedure SetLines(const Value: TStrings);
    function GetBaseUrl: string;
    procedure SetBaseUrl(const Value: string);
    function GetUserCss: string;
    procedure SetUserCss(const Value: string);
    function GetFocusedElement: TPixieElement;
    function GetCaretVisible: Boolean;
    function GetZoom: Double;
    procedure SetZoom(const Value: Double);
    function GetAllowSelection: Boolean;
    procedure SetAllowSelection(Value: Boolean);
    function GetScrollbar: TPixieScrollbarSettings;
    function GetAutoScrollSpeed: Integer;
    procedure SetAutoScrollSpeed(Value: Integer);
    function GetAutoScrollEdge: Integer;
    procedure SetAutoScrollEdge(Value: Integer);
    function GetAutoScrollAccelThreshold: Integer;
    procedure SetAutoScrollAccelThreshold(Value: Integer);
    function GetAutoScrollAccelMax: Integer;
    procedure SetAutoScrollAccelMax(Value: Integer);
    function GetOnAnchorClick: TPixieAnchorClickEvent;
    procedure SetOnAnchorClick(Value: TPixieAnchorClickEvent);
    function GetOnElementClick: TPixieElementClickEvent;
    procedure SetOnElementClick(Value: TPixieElementClickEvent);
    function GetOnChange: TPixieElementChangeEvent;
    procedure SetOnChange(Value: TPixieElementChangeEvent);
    function GetOnFetchUrl: TPixieFetchUrlEvent;
    procedure SetOnFetchUrl(Value: TPixieFetchUrlEvent);
    function GetOnBeforeParse: TNotifyEvent;
    procedure SetOnBeforeParse(Value: TNotifyEvent);
    function GetOnAfterParse: TNotifyEvent;
    procedure SetOnAfterParse(Value: TNotifyEvent);
    function GetOnBeforePaint: TNotifyEvent;
    procedure SetOnBeforePaint(Value: TNotifyEvent);
    function GetOnAfterPaint: TNotifyEvent;
    procedure SetOnAfterPaint(Value: TNotifyEvent);
    function GetOnScrollChanged: TNotifyEvent;
    procedure SetOnScrollChanged(Value: TNotifyEvent);
    function GetSpellCheckEnabled: Boolean;
    procedure SetSpellCheckEnabled(Value: Boolean);
    function GetSpellLanguage: string;
    procedure SetSpellLanguage(const Value: string);
    function GetSpellChecker: IPixieSpellChecker;
    procedure SetSpellChecker(const Value: IPixieSpellChecker);
    function GetSpellAutoCorrectEnabled: Boolean;
    procedure SetSpellAutoCorrectEnabled(Value: Boolean);
    function GetSpellAutoCorrectName: string;
    procedure SetSpellAutoCorrectName(const Value: string);
    function GetSpellAutoCorrectFile: string;
    procedure SetSpellAutoCorrectFile(const Value: string);
    procedure UpdateAutoCorrectStore(const AFileName: string);

  protected
    procedure DoPaint; override;
    procedure DoMouseLeave; override;
    procedure Loaded; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;

    procedure CoreLoadFromString(const AHtml: string; const ABaseUrl: string = '');
    procedure CoreLoadFromFile(const AFileName: string; const ABaseUrl: string = '');
    procedure CoreLoadFromStream(AStream: TStream; const ABaseUrl: string = '');
    procedure CoreSaveAsPng(const FileName: string; Width, Height: Integer); overload;
    procedure CoreSaveAsPng(Stream: TStream; Width, Height: Integer); overload;
    procedure CoreSaveAsBmp(const FileName: string; Width, Height: Integer); overload;
    procedure CoreSaveAsBmp(Stream: TStream; Width, Height: Integer); overload;
    procedure RegisterImage(const Name: string; Stream: TStream);
    procedure UnregisterImage(const Name: string);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetFocus; override;

    property Document: TPixieDocument read GetDocument;
    property ContentHeight: TPixiePixel read GetContentHeight;
    property ScrollY: TPixiePixel read GetScrollY write SetScrollY;
    property Lines: TStrings read GetLines write SetLines;
    property BaseUrl: string read GetBaseUrl write SetBaseUrl;
    property UserCss: string read GetUserCss write SetUserCss;
    property FocusedElement: TPixieElement read GetFocusedElement;
    property CaretVisible: Boolean read GetCaretVisible;
    property Zoom: Double read GetZoom write SetZoom;
    property AllowSelection: Boolean read GetAllowSelection write SetAllowSelection default True;
    property Scrollbar: TPixieScrollbarSettings read GetScrollbar;
    property AutoScrollSpeed: Integer read GetAutoScrollSpeed write SetAutoScrollSpeed default 30;
    property AutoScrollEdge: Integer read GetAutoScrollEdge write SetAutoScrollEdge default 25;
    property AutoScrollAccelThreshold: Integer read GetAutoScrollAccelThreshold write SetAutoScrollAccelThreshold default 40;
    property AutoScrollAccelMax: Integer read GetAutoScrollAccelMax write SetAutoScrollAccelMax default 6;
    property OnAnchorClick: TPixieAnchorClickEvent read GetOnAnchorClick write SetOnAnchorClick;
    property OnElementClick: TPixieElementClickEvent read GetOnElementClick write SetOnElementClick;
    property OnChange: TPixieElementChangeEvent read GetOnChange write SetOnChange;
    property OnFetchUrl: TPixieFetchUrlEvent read GetOnFetchUrl write SetOnFetchUrl;
    property OnBeforeParse: TNotifyEvent read GetOnBeforeParse write SetOnBeforeParse;
    property OnAfterParse: TNotifyEvent read GetOnAfterParse write SetOnAfterParse;
    property OnBeforePaint: TNotifyEvent read GetOnBeforePaint write SetOnBeforePaint;
    property OnAfterPaint: TNotifyEvent read GetOnAfterPaint write SetOnAfterPaint;
    property OnScrollChanged: TNotifyEvent read GetOnScrollChanged write SetOnScrollChanged;
    property SpellCheckEnabled: Boolean read GetSpellCheckEnabled write SetSpellCheckEnabled default False;
    property SpellLanguage: string read GetSpellLanguage write SetSpellLanguage;
    property SpellChecker: IPixieSpellChecker read GetSpellChecker write SetSpellChecker;
    property SpellAutoCorrectEnabled: Boolean read GetSpellAutoCorrectEnabled write SetSpellAutoCorrectEnabled default True;
    property SpellAutoCorrectName: string read GetSpellAutoCorrectName write SetSpellAutoCorrectName;
    property SpellAutoCorrectFile: string read GetSpellAutoCorrectFile write SetSpellAutoCorrectFile;
    property BorderStyle: TBorderStyle read FBorderStyle write SetBorderStyle default bsSingle;
  end;

implementation

uses
  Vcl.Clipbrd, Winapi.Imm, Winapi.CommCtrl, Vcl.ComCtrls, Vcl.StdCtrls, DateUtils;

const
  SpellingAutoCorrectTagBase = 2000;
  DefaultSpellAutoCorrectName = 'pixie-autocorrect';

// ---------------------------------------------------------------------------
// Construction
// ---------------------------------------------------------------------------

constructor TPixieHtmlViewBase.Create(AOwner: TComponent);
var
  Store: TPixieAutoCorrectDictionary;
begin
  FCore := nil;
  inherited Create(AOwner);
  FBorderStyle := bsSingle;
  FSpellAddToDictionaryCaption := 'Add to Dictionary';
  FSpellIgnoreAllCaption := 'Ignore All';
  FSpellAutoCorrectCaption := 'Auto-correct';
  FSpellAutoCorrectEnabled := True;
  FSpellAutoCorrectName := DefaultSpellAutoCorrectName;
  FSpellAutoCorrectFile := PixieDictionaryFileName(FSpellAutoCorrectName);
  Store := TPixieAutoCorrectDictionary.Create;
  Store.SetFileName(FSpellAutoCorrectFile);
  FAutoCorrect := Store;
  Color := clWhite;
  Width := 400;
  Height := 300;

  FCore := TPixieHtmlViewCore.Create(PixieCanvas);
  FCore.Owner := Self;
  FCore.OnHostInvalidate := HostInvalidate;
  FCore.OnHostInvalidateRect := HostInvalidateRect;
  FCore.OnHostSetCursor := HostSetCursor;
  FCore.OnHostSetFocus := HostSetFocus;
  FCore.OnHostGetViewWidth := HostGetViewWidth;
  FCore.OnHostGetViewHeight := HostGetViewHeight;
  FCore.OnHostGetScaleFactor := HostGetScaleFactor;
  FCore.OnHostGetBackgroundColor := HostGetBackgroundColor;
  FCore.OnHostCopyToClipboard := HostCopyToClipboard;
  FCore.OnHostGetTickCount := HostGetTickCount;
  FCore.OnHostResetCaret := HostResetCaret;
  FCore.OnHostUpdateIME := HostUpdateIME;
  FCore.OnHostPickDateTime := HostPickDateTime;
  FCore.SetAutoCorrect(FAutoCorrect, FSpellAutoCorrectEnabled);

  FCaretTimer := TTimer.Create(Self);
  FCaretTimer.Interval := 530;
  FCaretTimer.OnTimer := DoCaretTimer;
  FCaretTimer.Enabled := True;
end;

destructor TPixieHtmlViewBase.Destroy;
begin
  FreeAndNil(FSpellPopup);
  FreeAndNil(FSpellPopupSuggestions);
  FSpellPopupElement := nil;
  FreeAndNil(FCaretTimer);
  if FCore <> nil then
    FCore.SetAutoCorrect(nil, False);
  FreeAndNil(FCore);
  FAutoCorrect := nil;
  FSpellChecker := nil;
  inherited Destroy;
end;



function TPixieHtmlViewBase.GetSpellCheckEnabled: Boolean;
begin
  Result := FSpellCheckEnabled;
end;

function TPixieHtmlViewBase.GetSpellLanguage: string;
begin
  Result := FSpellLanguage;
end;

function TPixieHtmlViewBase.GetSpellAutoCorrectEnabled: Boolean;
begin
  Result := FSpellAutoCorrectEnabled;
end;

function TPixieHtmlViewBase.GetSpellAutoCorrectName: string;
begin
  Result := FSpellAutoCorrectName;
end;

function TPixieHtmlViewBase.GetSpellAutoCorrectFile: string;
begin
  Result := FSpellAutoCorrectFile;
end;

procedure TPixieHtmlViewBase.CreateDefaultSpellChecker;
begin
  if FSpellCheckerCustom then
    Exit;
  FSpellChecker := TPixieWindowsSpellChecker.Create(FSpellLanguage);
  if FCore <> nil then
    FCore.SetSpellChecker(FSpellChecker,
      FSpellCheckEnabled and (FSpellChecker <> nil));
end;

procedure TPixieHtmlViewBase.SetSpellCheckEnabled(Value: Boolean);
begin
  if FSpellCheckEnabled = Value then
    Exit;
  FSpellCheckEnabled := Value;
  if Value and (FSpellChecker = nil) then
    CreateDefaultSpellChecker
  else if FCore <> nil then
    FCore.SetSpellChecker(FSpellChecker,
      FSpellCheckEnabled and (FSpellChecker <> nil));
  Invalidate;
end;

procedure TPixieHtmlViewBase.SetSpellLanguage(const Value: string);
begin
  if FSpellLanguage = Value then
    Exit;
  FSpellLanguage := Value;
  if FSpellCheckEnabled and (not FSpellCheckerCustom) then
  begin
    FSpellChecker := nil;
    CreateDefaultSpellChecker;
  end;
end;

procedure TPixieHtmlViewBase.SetSpellAutoCorrectEnabled(Value: Boolean);
begin
  if FSpellAutoCorrectEnabled = Value then
    Exit;
  FSpellAutoCorrectEnabled := Value;
  if FCore <> nil then
    FCore.SetAutoCorrect(FAutoCorrect, FSpellAutoCorrectEnabled);
end;

procedure TPixieHtmlViewBase.SetSpellAutoCorrectName(const Value: string);
var
  NewName, FileName: string;
begin
  NewName := NormalizePixieDictionaryName(Value);
  if (FSpellAutoCorrectName = NewName) and (FSpellAutoCorrectFile <> '') then
    Exit;
  FSpellAutoCorrectName := NewName;
  FileName := PixieDictionaryFileName(NewName);
  if FSpellAutoCorrectFile = FileName then
    Exit;
  FSpellAutoCorrectFile := FileName;
  UpdateAutoCorrectStore(FileName);
end;

procedure TPixieHtmlViewBase.SetSpellAutoCorrectFile(const Value: string);
begin
  if FSpellAutoCorrectFile = Value then
    Exit;
  FSpellAutoCorrectFile := Value;
  FSpellAutoCorrectName := '';
  UpdateAutoCorrectStore(Value);
end;

procedure TPixieHtmlViewBase.UpdateAutoCorrectStore(const AFileName: string);
var
  Store: TPixieAutoCorrectDictionary;
begin
  Store := TPixieAutoCorrectDictionary.Create;
  Store.SetFileName(AFileName);
  FAutoCorrect := Store;
  if FCore <> nil then
    FCore.SetAutoCorrect(FAutoCorrect, FSpellAutoCorrectEnabled);
end;

function TPixieHtmlViewBase.GetSpellChecker: IPixieSpellChecker;
begin
  Result := FSpellChecker;
end;

procedure TPixieHtmlViewBase.SetSpellChecker(
  const Value: IPixieSpellChecker);
begin
  FSpellChecker := Value;
  FSpellCheckerCustom := Value <> nil;
  if FCore <> nil then
    FCore.SetSpellChecker(FSpellChecker,
      FSpellCheckEnabled and (FSpellChecker <> nil));
  Invalidate;
end;

function TPixieHtmlViewBase.ShowSpellingPopup(X, Y: Integer): Boolean;

  function MenuCaption(const S: string): string;
  var
    I: Integer;
  begin
    Result := '';
    for I := 1 to Length(S) do
      if S[I] = '&' then
        Result := Result + '&&'
      else
        Result := Result + S[I];
  end;

  procedure AddItem(const ACaption: string; ATag: Integer; AMenu: TMenuItem);
  var
    Item: TMenuItem;
    Target: TMenuItem;
  begin
    Item := TMenuItem.Create(FSpellPopup);
    Item.Caption := MenuCaption(ACaption);
    Item.Tag := ATag;
    Item.OnClick := SpellingMenuClick;
    if AMenu = nil then
      Target := FSpellPopup.Items
    else
      Target := AMenu;
    Target.Add(Item);
  end;

  procedure AddSuggestion(const ACaption: string);
  var
    Index: Integer;
  begin
    Index := FSpellPopupSuggestions.Add(ACaption);
    AddItem(ACaption, Index, nil);
  end;

var
  El: TPixieElTextBase;
  ErrorIndex, P, I: Integer;
  Err: TPixieSpellingError;
  Suggestions: string;
  Sp: TPoint;
  AutoItem: TMenuItem;
begin
  Result := False;
  if (not FSpellCheckEnabled) or (FCore = nil) then
    Exit;
  if not FCore.GetSpellingErrorAt(X, Y, El, ErrorIndex) then
    Exit;
  if (El = nil) or (ErrorIndex < 0) or
     (ErrorIndex >= Length(El.SpellErrors)) then
    Exit;
  Err := El.SpellErrors[ErrorIndex];
  FSpellPopupElement := El;
  FSpellPopupErrorIndex := ErrorIndex;
  FSpellPopupWord := Err.Word;

  FreeAndNil(FSpellPopup);
  FreeAndNil(FSpellPopupSuggestions);
  FSpellPopup := TPopupMenu.Create(Self);
  FSpellPopupSuggestions := TStringList.Create;
  Suggestions := Err.Suggestions;
  while Suggestions <> '' do
  begin
    P := Pos(#10, Suggestions);
    if P > 0 then
    begin
      if P > 1 then
        AddSuggestion(Copy(Suggestions, 1, P - 1));
      Delete(Suggestions, 1, P);
    end
    else
    begin
      AddSuggestion(Suggestions);
      Suggestions := '';
    end;
  end;
  AddItem('-', -1, nil);
  AutoItem := TMenuItem.Create(FSpellPopup);
  AutoItem.Caption := MenuCaption(FSpellAutoCorrectCaption);
  AutoItem.Enabled := FSpellAutoCorrectEnabled and
    (FSpellPopupSuggestions.Count > 0);
  FSpellPopup.Items.Add(AutoItem);
  for I := 0 to FSpellPopupSuggestions.Count - 1 do
    AddItem(FSpellPopupSuggestions[I], SpellingAutoCorrectTagBase + I,
      AutoItem);
  AddItem('-', -1, nil);
  AddItem(FSpellAddToDictionaryCaption, 1001, nil);
  AddItem(FSpellIgnoreAllCaption, 1002, nil);
  Sp := ClientToScreen(Point(X, Y));
  FSpellPopup.Popup(Sp.X, Sp.Y);
  Result := True;
end;

procedure TPixieHtmlViewBase.SpellingMenuClick(Sender: TObject);
var
  Item: TMenuItem;
  Correction: string;
  NeedRefreshAll: Boolean;
begin
  if (FSpellPopupElement = nil) or (Sender = nil) then
    Exit;
  Item := TMenuItem(Sender);
  NeedRefreshAll := False;
  if (Item.Tag >= 0) and (FSpellPopupSuggestions <> nil) and
     (Item.Tag < FSpellPopupSuggestions.Count) then
    FSpellPopupElement.ReplaceSpellingError(
      FSpellPopupErrorIndex, FSpellPopupSuggestions[Item.Tag])
  else if (Item.Tag >= SpellingAutoCorrectTagBase) and
          (FSpellPopupSuggestions <> nil) and
          ((Item.Tag - SpellingAutoCorrectTagBase) <
            FSpellPopupSuggestions.Count) then
  begin
    Correction := FSpellPopupSuggestions[
      Item.Tag - SpellingAutoCorrectTagBase];
    if FAutoCorrect <> nil then
      FAutoCorrect.AddPair(FSpellPopupWord, Correction);
    FSpellPopupElement.ReplaceSpellingError(
      FSpellPopupErrorIndex, Correction);
  end
  else if Item.Tag = 1001 then
  begin
    if FSpellChecker <> nil then
      FSpellChecker.Add(FSpellPopupWord);
    NeedRefreshAll := True;
  end
  else if Item.Tag = 1002 then
  begin
    if FSpellChecker <> nil then
      FSpellChecker.Ignore(FSpellPopupWord);
    NeedRefreshAll := True;
  end;
  if NeedRefreshAll and (FCore <> nil) then
    FCore.RefreshAllSpelling;
  Invalidate;
end;

// ---------------------------------------------------------------------------
// Border style
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.SetBorderStyle(Value: TBorderStyle);
begin
  if FBorderStyle <> Value then
  begin
    FBorderStyle := Value;
    RecreateWnd;
  end;
end;

procedure TPixieHtmlViewBase.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  if FBorderStyle = bsSingle then
    Params.ExStyle := Params.ExStyle or WS_EX_CLIENTEDGE;
end;

// ---------------------------------------------------------------------------
// Host callbacks
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.HostInvalidate;
begin
  Invalidate;
end;

procedure TPixieHtmlViewBase.HostInvalidateRect(const R: TPixiePosition);
var
  WinR: TRect;
begin
  if not HandleAllocated then Exit;
  WinR.Left := Floor(R.X);
  WinR.Top := Floor(R.Y);
  WinR.Right := Ceil(R.X + R.Width);
  WinR.Bottom := Ceil(R.Y + R.Height);
  Windows.InvalidateRect(Handle, @WinR, False);
end;

procedure TPixieHtmlViewBase.HostSetCursor(ACursor: TPixieCursorKind);
begin
  SetPixieCursor(ACursor);
end;

function TPixieHtmlViewBase.HostGetViewWidth: TPixiePixel;
begin
  Result := ClientWidth;
end;

function TPixieHtmlViewBase.HostGetViewHeight: TPixiePixel;
begin
  Result := ClientHeight;
end;

function TPixieHtmlViewBase.HostGetScaleFactor: Single;
begin
  Result := GetScaleFactor;
end;

function TPixieHtmlViewBase.HostGetBackgroundColor: TPixieWebColor;
begin
  Result := GetBackgroundColor;
end;

procedure TPixieHtmlViewBase.HostSetFocus;
begin
  if CanFocus then
    SetFocus;
end;

procedure TPixieHtmlViewBase.HostCopyToClipboard(const Text: string);
begin
  Clipboard.AsText := Text;
end;

function TPixieHtmlViewBase.HostGetTickCount: UInt64;
begin
  Result := GetTickCount64;
end;

procedure TPixieHtmlViewBase.HostResetCaret;
begin
  FCaretTimer.Enabled := False;
  FCaretTimer.Enabled := True;
end;

procedure TPixieHtmlViewBase.HostUpdateIME;
begin
  UpdateIMEPosition;
end;

function TPixieHtmlViewBase.HostPickDateTime(const InputType, CurrentValue: string; const Anchor: TPixiePosition; out NewValue: string): Boolean;
var
  Dlg: TForm;
  Cal: TMonthCalendar;
  DTP: TDateTimePicker;
  BtnOk, BtnCancel: TButton;
  Y, M, D, Hh, Nn, Ss, Ms: Word;
  S: string;
  DT: TDateTime;
  Kind: string;
  P: TPoint;
  Rect: TRect;
begin
  Result := False;
  NewValue := CurrentValue;
  Kind := LowerCase(InputType);
  if not ((Kind = 'date') or (Kind = 'time') or (Kind = 'datetime-local') or (Kind = 'datetime') or (Kind = 'month') or (Kind = 'week')) then Exit;
  Dlg := TForm.Create(Self);
  try
    Dlg.BorderStyle := bsToolWindow;
    Dlg.Caption := Kind;
    Dlg.Position := poDesigned;
    Dlg.ClientWidth := 260;
    Dlg.ClientHeight := 232;
    Dlg.Color := clWhite;
    Dlg.Font.Name := 'Segoe UI';
    Dlg.Font.Size := 9;
    if HandleAllocated then
    begin
      Rect := Self.ClientRect;
      P := Self.ClientToScreen(Point(Round(Anchor.X), Round(Anchor.Y + Anchor.Height) + 2));
      Dlg.Left := P.X;
      Dlg.Top := P.Y;
    end;
    DT := Now;
    S := Trim(CurrentValue);
    if (Kind = 'date') and (Length(S) >= 10) then
    begin
      if TryEncodeDate(StrToIntDef(Copy(S,1,4), YearOf(DT)), StrToIntDef(Copy(S,6,2), MonthOf(DT)), StrToIntDef(Copy(S,9,2), DayOf(DT)), DT) then ;
    end
    else if (Kind = 'time') and (Length(S) >= 4) then
    begin
      Hh := StrToIntDef(Copy(S,1,2), HourOf(DT));
      Nn := StrToIntDef(Copy(S,4,2), MinuteOf(DT));
      DT := RecodeTime(DT, Hh, Nn, 0, 0);
    end
    else if ((Kind = 'datetime-local') or (Kind = 'datetime')) and (Length(S) >= 16) then
    begin
      if TryEncodeDate(StrToIntDef(Copy(S,1,4), YearOf(DT)), StrToIntDef(Copy(S,6,2), MonthOf(DT)), StrToIntDef(Copy(S,9,2), DayOf(DT)), DT) then
        DT := RecodeTime(DT, StrToIntDef(Copy(S,12,2), HourOf(DT)), StrToIntDef(Copy(S,15,2), MinuteOf(DT)), 0, 0);
    end;
    Cal := TMonthCalendar.Create(Dlg);
    Cal.Parent := Dlg;
    Cal.Left := 8; Cal.Top := 8;
    Cal.AutoSize := True;
    Cal.Date := DateOf(DT);
    Cal.Visible := Kind <> 'time';
    if Cal.Visible then
    begin
      Cal.HandleNeeded;
      Rect := TRect.Create(0,0,0,0);
      SendMessage(Cal.Handle, MCM_GETMINREQRECT, 0, LPARAM(@Rect));
      if (Rect.Right > Rect.Left) and (Rect.Bottom > Rect.Top) then
      begin
        Cal.Width := Rect.Right - Rect.Left;
        Cal.Height := Rect.Bottom - Rect.Top;
      end;
    end;
    DTP := TDateTimePicker.Create(Dlg);
    DTP.Parent := Dlg;
    DTP.Left := 8;
    DTP.Top := 8;
    DTP.Kind := dtkTime;
    DTP.Time := TimeOf(DT);
    DTP.Width := 120;
    DTP.Visible := (Kind = 'time') or (Kind = 'datetime-local') or (Kind = 'datetime');
    if Cal.Visible then
      Dlg.ClientWidth := Max(Dlg.ClientWidth, Cal.Left + Cal.Width + 8);
    if Cal.Visible and DTP.Visible then
    begin
      DTP.Top := Cal.Top + Cal.Height + 8;
      Dlg.ClientWidth := Max(Dlg.ClientWidth, DTP.Left + DTP.Width + 8);
      Dlg.ClientHeight := DTP.Top + DTP.Height + 44;
    end
    else if Cal.Visible then
      Dlg.ClientHeight := Cal.Top + Cal.Height + 44
    else if DTP.Visible then
    begin
      Dlg.ClientWidth := Max(Dlg.ClientWidth, DTP.Left + DTP.Width + 8);
      Dlg.ClientHeight := DTP.Top + DTP.Height + 44;
    end;
    BtnOk := TButton.Create(Dlg);
    BtnOk.Parent := Dlg;
    BtnOk.Caption := 'OK';
    BtnOk.ModalResult := mrOk;
    BtnOk.Default := True;
    BtnOk.Left := Dlg.ClientWidth - 168;
    BtnOk.Top := Dlg.ClientHeight - 36;
    BtnCancel := TButton.Create(Dlg);
    BtnCancel.Parent := Dlg;
    BtnCancel.Caption := 'Cancel';
    BtnCancel.ModalResult := mrCancel;
    BtnCancel.Cancel := True;
    BtnCancel.Left := Dlg.ClientWidth - 84;
    BtnCancel.Top := Dlg.ClientHeight - 36;
    if Dlg.ShowModal <> mrOk then Exit;
    DecodeDate(DateOf(Cal.Date), Y, M, D);
    DecodeTime(TimeOf(DTP.Time), Hh, Nn, Ss, Ms);
    if Kind = 'time' then
      NewValue := Format('%.2d:%.2d', [Hh, Nn])
    else if (Kind = 'datetime-local') or (Kind = 'datetime') then
      NewValue := Format('%.4d-%.2d-%.2dT%.2d:%.2d', [Y, M, D, Hh, Nn])
    else if Kind = 'month' then
      NewValue := Format('%.4d-%.2d', [Y, M])
    else
      NewValue := Format('%.4d-%.2d-%.2d', [Y, M, D]);
    Result := True;
  finally
    Dlg.Free;
  end;
end;

// ---------------------------------------------------------------------------
// Property forwarding
// ---------------------------------------------------------------------------

function TPixieHtmlViewBase.GetDocument: TPixieDocument;
begin
  Result := FCore.Document;
end;

function TPixieHtmlViewBase.GetContentHeight: TPixiePixel;
begin
  Result := FCore.ContentHeight;
end;

function TPixieHtmlViewBase.GetScrollY: TPixiePixel;
begin
  Result := FCore.ScrollY;
end;

procedure TPixieHtmlViewBase.SetScrollY(Value: TPixiePixel);
begin
  FCore.ScrollY := Value;
end;

function TPixieHtmlViewBase.GetLines: TStrings;
begin
  Result := FCore.Lines;
end;

procedure TPixieHtmlViewBase.SetLines(const Value: TStrings);
begin
  FCore.Lines := Value;
end;

function TPixieHtmlViewBase.GetBaseUrl: string;
begin
  Result := FCore.BaseUrl;
end;

procedure TPixieHtmlViewBase.SetBaseUrl(const Value: string);
begin
  FCore.BaseUrl := Value;
end;

function TPixieHtmlViewBase.GetUserCss: string;
begin
  Result := FCore.UserCss;
end;

procedure TPixieHtmlViewBase.SetUserCss(const Value: string);
begin
  FCore.UserCss := Value;
end;


function TPixieHtmlViewBase.GetFocusedElement: TPixieElement;
begin
  Result := FCore.FocusedElement;
end;

function TPixieHtmlViewBase.GetCaretVisible: Boolean;
begin
  Result := FCore.CaretVisible;
end;

procedure TPixieHtmlViewBase.CreateWnd;
begin
  inherited CreateWnd;
  FCore.HandleLoaded;
end;

procedure TPixieHtmlViewBase.SetFocus;
begin
  Winapi.Windows.SetFocus(Handle);
end;
function TPixieHtmlViewBase.GetZoom: Double;
begin
  Result := FCore.Zoom;
end;

function TPixieHtmlViewBase.GetAllowSelection: Boolean;
begin
  Result := FCore.AllowSelection;
end;

procedure TPixieHtmlViewBase.SetAllowSelection(Value: Boolean);
begin
  FCore.AllowSelection := Value;
end;

function TPixieHtmlViewBase.GetScrollbar: TPixieScrollbarSettings;
begin
  Result := FCore.Scrollbar;
end;

procedure TPixieHtmlViewBase.SetZoom(const Value: Double);
begin
  FCore.Zoom := Value;
end;

function TPixieHtmlViewBase.GetAutoScrollSpeed: Integer;
begin
  Result := FCore.AutoScrollSpeed;
end;

procedure TPixieHtmlViewBase.SetAutoScrollSpeed(Value: Integer);
begin
  FCore.AutoScrollSpeed := Value;
end;

function TPixieHtmlViewBase.GetAutoScrollEdge: Integer;
begin
  Result := FCore.AutoScrollEdge;
end;

procedure TPixieHtmlViewBase.SetAutoScrollEdge(Value: Integer);
begin
  FCore.AutoScrollEdge := Value;
end;

function TPixieHtmlViewBase.GetAutoScrollAccelThreshold: Integer;
begin
  Result := FCore.AutoScrollAccelThreshold;
end;

procedure TPixieHtmlViewBase.SetAutoScrollAccelThreshold(Value: Integer);
begin
  FCore.AutoScrollAccelThreshold := Value;
end;

function TPixieHtmlViewBase.GetAutoScrollAccelMax: Integer;
begin
  Result := FCore.AutoScrollAccelMax;
end;

procedure TPixieHtmlViewBase.SetAutoScrollAccelMax(Value: Integer);
begin
  FCore.AutoScrollAccelMax := Value;
end;

function TPixieHtmlViewBase.GetOnAnchorClick: TPixieAnchorClickEvent;
begin
  Result := FCore.OnAnchorClick;
end;

procedure TPixieHtmlViewBase.SetOnAnchorClick(Value: TPixieAnchorClickEvent);
begin
  FCore.OnAnchorClick := Value;
end;

function TPixieHtmlViewBase.GetOnElementClick: TPixieElementClickEvent;
begin
  Result := FCore.OnElementClick;
end;

procedure TPixieHtmlViewBase.SetOnElementClick(Value: TPixieElementClickEvent);
begin
  FCore.OnElementClick := Value;
end;

function TPixieHtmlViewBase.GetOnChange: TPixieElementChangeEvent;
begin
  Result := FCore.OnChange;
end;

procedure TPixieHtmlViewBase.SetOnChange(Value: TPixieElementChangeEvent);
begin
  FCore.OnChange := Value;
end;

function TPixieHtmlViewBase.GetOnFetchUrl: TPixieFetchUrlEvent;
begin
  Result := FCore.OnFetchUrl;
end;

procedure TPixieHtmlViewBase.SetOnFetchUrl(Value: TPixieFetchUrlEvent);
begin
  FCore.OnFetchUrl := Value;
end;

function TPixieHtmlViewBase.GetOnBeforeParse: TNotifyEvent;
begin
  Result := FCore.OnBeforeParse;
end;

procedure TPixieHtmlViewBase.SetOnBeforeParse(Value: TNotifyEvent);
begin
  FCore.OnBeforeParse := Value;
end;

function TPixieHtmlViewBase.GetOnAfterParse: TNotifyEvent;
begin
  Result := FCore.OnAfterParse;
end;

procedure TPixieHtmlViewBase.SetOnAfterParse(Value: TNotifyEvent);
begin
  FCore.OnAfterParse := Value;
end;

function TPixieHtmlViewBase.GetOnBeforePaint: TNotifyEvent;
begin
  Result := FCore.OnBeforePaint;
end;

procedure TPixieHtmlViewBase.SetOnBeforePaint(Value: TNotifyEvent);
begin
  FCore.OnBeforePaint := Value;
end;

function TPixieHtmlViewBase.GetOnAfterPaint: TNotifyEvent;
begin
  Result := FCore.OnAfterPaint;
end;

procedure TPixieHtmlViewBase.SetOnAfterPaint(Value: TNotifyEvent);
begin
  FCore.OnAfterPaint := Value;
end;

function TPixieHtmlViewBase.GetOnScrollChanged: TNotifyEvent;
begin
  Result := FCore.OnScrollChanged;
end;

procedure TPixieHtmlViewBase.SetOnScrollChanged(Value: TNotifyEvent);
begin
  FCore.OnScrollChanged := Value;
end;

// ---------------------------------------------------------------------------
// Loaders (protected  leaves expose what they need)
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.CoreLoadFromString(const AHtml: string;
  const ABaseUrl: string);
begin
  FCore.LoadFromString(AHtml, ABaseUrl);
end;

procedure TPixieHtmlViewBase.CoreLoadFromFile(const AFileName: string;
  const ABaseUrl: string);
begin
  FCore.LoadFromFile(AFileName, ABaseUrl);
end;

procedure TPixieHtmlViewBase.CoreLoadFromStream(AStream: TStream;
  const ABaseUrl: string);
begin
  FCore.LoadFromStream(AStream, ABaseUrl);
end;

procedure TPixieHtmlViewBase.CoreSaveAsPng(const FileName: string;
  Width, Height: Integer);
begin
  FCore.SaveAsPng(FileName, Width, Height);
end;

procedure TPixieHtmlViewBase.CoreSaveAsPng(Stream: TStream;
  Width, Height: Integer);
begin
  FCore.SaveAsPng(Stream, Width, Height);
end;

procedure TPixieHtmlViewBase.CoreSaveAsBmp(const FileName: string;
  Width, Height: Integer);
begin
  FCore.SaveAsBmp(FileName, Width, Height);
end;

procedure TPixieHtmlViewBase.CoreSaveAsBmp(Stream: TStream;
  Width, Height: Integer);
begin
  FCore.SaveAsBmp(Stream, Width, Height);
end;

procedure TPixieHtmlViewBase.RegisterImage(const Name: string; Stream: TStream);
begin
  FCore.RegisterImage(Name, Stream);
end;

procedure TPixieHtmlViewBase.UnregisterImage(const Name: string);
begin
  FCore.UnregisterImage(Name);
end;

// ---------------------------------------------------------------------------
// Messages
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.WMGetDlgCode(var Msg: TWMGetDlgCode);
begin
  inherited;
  Msg.Result := Msg.Result or DLGC_WANTARROWS or DLGC_WANTTAB;
end;

// ---------------------------------------------------------------------------
// IME
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.UpdateIMEPosition;
var
  DocX, DocY, H: TPixiePixel;
  Imc: HIMC;
  CompForm: TCompositionForm;
begin
  if FCore.Document = nil then Exit;
  if not FCore.Document.GetFocusedCaretPos(DocX, DocY, H) then Exit;

  Imc := ImmGetContext(Handle);
  if Imc <> 0 then
  begin
    CompForm.dwStyle := CFS_POINT;
    CompForm.ptCurrentPos.X := Round(DocX * FCore.Zoom * GetScaleFactor);
    CompForm.ptCurrentPos.Y := Round((DocY - FCore.ScrollY) * FCore.Zoom * GetScaleFactor);
    ImmSetCompositionWindow(Imc, @CompForm);
    ImmReleaseContext(Handle, Imc);
  end;
end;

procedure TPixieHtmlViewBase.WMIMEStartComposition(var Msg: TMessage);
begin
  inherited;
  UpdateIMEPosition;
end;

// ---------------------------------------------------------------------------
// Painting and layout
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.Loaded;
begin
  inherited Loaded;
  FCore.HandleLoaded;
end;

procedure TPixieHtmlViewBase.DoPaint;
var
  Cr: TRect;
  Upd: TPixiePosition;
begin
  if FCore = nil then Exit;
  FCore.Canvas.SetViewSize(ClientWidth, ClientHeight, 1.0);
  Cr := Canvas.ClipRect;
  Upd := TPixiePosition.Create(Cr.Left, Cr.Top,
    Cr.Right - Cr.Left, Cr.Bottom - Cr.Top);
  FCore.HandlePaint(GetPaintHandle, Upd);
end;

procedure TPixieHtmlViewBase.DoMouseLeave;
begin
  if FCore <> nil then
    FCore.HandleMouseLeave;
end;

procedure TPixieHtmlViewBase.Resize;
begin
  inherited Resize;
  if FCore <> nil then
    FCore.HandleResize;
end;

// ---------------------------------------------------------------------------
// Caret timer
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.DoCaretTimer(Sender: TObject);
begin
  FCore.HandleCaretTimer;
end;

procedure TPixieHtmlViewBase.CMShowingChanged(var Msg: TMessage);
begin
  inherited;
  if FCore = nil then Exit;
  // Showing is the composite (Visible AND parent-showing AND form-
  // showing), which catches tab-switch, form-minimise, and explicit
  // `.Visible := False` in one event  no need for CMVisibleChanged.
  if Showing then
    FCore.ResumeAnimations
  else
    FCore.PauseAnimations;
end;

// ---------------------------------------------------------------------------
// Keyboard
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if FCore.HandleKeyDown(Key, Shift, ssCtrl in Shift) then
    Key := 0;
end;

procedure TPixieHtmlViewBase.KeyPress(var Key: Char);
var
  S: string;
begin
  inherited KeyPress(Key);
  if Ord(Key) >= 32 then
  begin
    S := Key;
    if FCore.HandleCharInput(S) then
      Key := #0;
  end;
end;

// ---------------------------------------------------------------------------
// Mouse
// ---------------------------------------------------------------------------

procedure TPixieHtmlViewBase.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbRight then
  begin
    FCore.HandleMouseDown(False, ssDouble in Shift, X, Y);
    if ShowSpellingPopup(X, Y) then
      Exit;
  end
  else
    FCore.HandleMouseDown(True, ssDouble in Shift, X, Y);
end;

procedure TPixieHtmlViewBase.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  FCore.HandleMouseMove(X, Y);
end;

procedure TPixieHtmlViewBase.MouseUp(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FCore.HandleMouseUp(Button = mbLeft, X, Y);
end;

function TPixieHtmlViewBase.DoMouseWheel(Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  ClientPos: TPoint;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  if Result then Exit;
  // VCL delivers MousePos in screen coordinates; convert to client pixels.
  // HandleMouseWheel maps to document coordinates (divides by the scale).
  ClientPos := ScreenToClient(MousePos);
  Result := FCore.HandleMouseWheel(WheelDelta, ssCtrl in Shift,
    ClientPos.X, ClientPos.Y);
end;

end.
