unit Pixie.HtmlView.VCL;

// TPixieHtmlView — Delphi VCL visual component that renders HTML content
// using the Pixie engine with Direct2D/DirectWrite graphics.

interface

uses
  System.Classes, System.SysUtils,
  Pixie.HtmlView.VCL.Base;

type
  { TPixieHtmlView }

  TPixieHtmlView = class(TPixieHtmlViewBase)
  public
    procedure LoadFromString(const AHtml: string;
      const ABaseUrl: string = '');
    procedure LoadFromFile(const AFileName: string;
      const ABaseUrl: string = '');
    procedure LoadFromStream(AStream: TStream;
      const ABaseUrl: string = '');

    procedure SaveAsPng(const FileName: string;
      Width: Integer; Height: Integer = 0); overload;
    procedure SaveAsPng(Stream: TStream;
      Width: Integer; Height: Integer = 0); overload;
    procedure SaveAsBmp(const FileName: string;
      Width: Integer; Height: Integer = 0); overload;
    procedure SaveAsBmp(Stream: TStream;
      Width: Integer; Height: Integer = 0); overload;
  published
    property Align;
    property Anchors;
    property Constraints;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnResize;
    property OnStartDock;
    property OnStartDrag;

    property Lines;
    property BaseUrl;
    property UserCss;
    property Zoom;
    property AllowSelection;
    property Scrollbar;
    property AutoScrollSpeed;
    property AutoScrollEdge;
    property AutoScrollAccelThreshold;
    property AutoScrollAccelMax;
    property OnAnchorClick;
    property OnElementClick;
    property OnChange;
    property OnFetchUrl;
    property OnBeforeParse;
    property OnAfterParse;
    property OnBeforePaint;
    property OnAfterPaint;
    property OnScrollChanged;
    property SpellCheckEnabled;
    property SpellLanguage;
    property SpellChecker;
    property SpellAutoCorrectEnabled;
    property SpellAutoCorrectName;
    property SpellAutoCorrectFile;
    property BorderStyle;
  end;

implementation

procedure TPixieHtmlView.LoadFromString(const AHtml: string;
  const ABaseUrl: string);
begin
  CoreLoadFromString(AHtml, ABaseUrl);
end;

procedure TPixieHtmlView.LoadFromFile(const AFileName: string;
  const ABaseUrl: string);
begin
  CoreLoadFromFile(AFileName, ABaseUrl);
end;

procedure TPixieHtmlView.LoadFromStream(AStream: TStream;
  const ABaseUrl: string);
begin
  CoreLoadFromStream(AStream, ABaseUrl);
end;

procedure TPixieHtmlView.SaveAsPng(const FileName: string;
  Width, Height: Integer);
begin
  CoreSaveAsPng(FileName, Width, Height);
end;

procedure TPixieHtmlView.SaveAsPng(Stream: TStream; Width, Height: Integer);
begin
  CoreSaveAsPng(Stream, Width, Height);
end;

procedure TPixieHtmlView.SaveAsBmp(const FileName: string;
  Width, Height: Integer);
begin
  CoreSaveAsBmp(FileName, Width, Height);
end;

procedure TPixieHtmlView.SaveAsBmp(Stream: TStream; Width, Height: Integer);
begin
  CoreSaveAsBmp(Stream, Width, Height);
end;

end.
