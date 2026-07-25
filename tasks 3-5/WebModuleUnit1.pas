unit WebModuleUnit1;

{
  Веб-модуль: обрабатывает HTTP-запросы IIS и формирует HTML-страницы.
  Маршруты (WebActionItems задаются в конструкторе через AddAction, а не
  через дизайнер, чтобы не зависеть от .dfm с действиями):

    GET  /tourism/hotels     -> список отелей
    GET  /tourism/tourtypes  -> список типов туров
    GET  /tourism/order      -> HTML-форма заказа тура
    POST /tourism/order      -> сохранение заказа, показ результата
    GET  /tourism/orders     -> список оформленных заказов
}

interface

uses
  System.SysUtils, System.Classes, System.StrUtils, System.DateUtils,
  Web.HTTPApp, DataModuleUnit1, FireDAC.Comp.Client;

type
  TWebModule1 = class(TWebModule)
    procedure WebModuleCreate(Sender: TObject);
  private
    procedure HandleHotels(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
    procedure HandleTourTypes(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
    procedure HandleOrderForm(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
    procedure HandleOrderSubmit(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);
    procedure HandleOrdersList(Sender: TObject; Request: TWebRequest;
      Response: TWebResponse; var Handled: Boolean);

    function PageLayout(const ATitle, ABody: string): string;
    function HtmlEscape(const S: string): string;
  end;

var
  WebModuleClass: TComponentClass = TWebModule1;

implementation

{$R *.dfm}

procedure TWebModule1.WebModuleCreate(Sender: TObject);
begin
  Actions.Clear;

  with Actions.Add do
  begin
    PathInfo := '/hotels';
    MethodType := mtGet;
    OnAction := HandleHotels;
  end;

  with Actions.Add do
  begin
    PathInfo := '/tourtypes';
    MethodType := mtGet;
    OnAction := HandleTourTypes;
  end;

  with Actions.Add do
  begin
    PathInfo := '/order';
    MethodType := mtGet;
    OnAction := HandleOrderForm;
  end;

  with Actions.Add do
  begin
    PathInfo := '/order';
    MethodType := mtPost;
    OnAction := HandleOrderSubmit;
  end;

  with Actions.Add do
  begin
    PathInfo := '/orders';
    MethodType := mtGet;
    OnAction := HandleOrdersList;
  end;
end;

function TWebModule1.HtmlEscape(const S: string): string;
begin
  Result := S.Replace('&', '&amp;').Replace('<', '&lt;')
             .Replace('>', '&gt;').Replace('"', '&quot;');
end;

function TWebModule1.PageLayout(const ATitle, ABody: string): string;
begin
  Result :=
    '<!DOCTYPE html><html lang="ru"><head><meta charset="utf-8">' +
    '<title>' + HtmlEscape(ATitle) + '</title>' +
    '<style>body{font-family:Arial,sans-serif;margin:2em;}' +
    'table{border-collapse:collapse;}td,th{border:1px solid #ccc;padding:6px 10px;}' +
    'nav a{margin-right:12px;}</style></head><body>' +
    '<nav><a href="/tourism/hotels">Отели</a>' +
    '<a href="/tourism/tourtypes">Типы туров</a>' +
    '<a href="/tourism/order">Оформить заказ</a>' +
    '<a href="/tourism/orders">Заказы</a></nav>' +
    '<h1>' + HtmlEscape(ATitle) + '</h1>' + ABody +
    '</body></html>';
end;

procedure TWebModule1.HandleHotels(Sender: TObject; Request: TWebRequest;
  Response: TWebResponse; var Handled: Boolean);
var
  Q: TFDQuery;
  Rows: string;
begin
  Q := DataModule1.GetHotelsQuery;
  try
    Rows := '';
    while not Q.Eof do
    begin
      Rows := Rows + Format(
        '<tr><td>%s</td><td>%s</td><td>%d</td><td>%s</td></tr>',
        [HtmlEscape(Q.FieldByName('HotelName').AsString),
         HtmlEscape(Q.FieldByName('CountryName').AsString),
         Q.FieldByName('Stars').AsInteger,
         HtmlEscape(Q.FieldByName('Address').AsString)]);
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  Response.Content := PageLayout('Отели',
    '<table><tr><th>Название</th><th>Страна</th><th>Звёзды</th><th>Адрес</th></tr>' +
    Rows + '</table>');
  Handled := True;
end;

procedure TWebModule1.HandleTourTypes(Sender: TObject; Request: TWebRequest;
  Response: TWebResponse; var Handled: Boolean);
var
  Q: TFDQuery;
  Rows: string;
begin
  Q := DataModule1.GetTourTypesQuery;
  try
    Rows := '';
    while not Q.Eof do
    begin
      Rows := Rows + Format('<tr><td>%s</td><td>%s</td></tr>',
        [HtmlEscape(Q.FieldByName('TypeName').AsString),
         HtmlEscape(Q.FieldByName('Description').AsString)]);
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  Response.Content := PageLayout('Типы туров',
    '<table><tr><th>Тип</th><th>Описание</th></tr>' + Rows + '</table>');
  Handled := True;
end;

procedure TWebModule1.HandleOrderForm(Sender: TObject; Request: TWebRequest;
  Response: TWebResponse; var Handled: Boolean);
var
  QHotels, QTypes: TFDQuery;
  HotelOptions, TypeOptions: string;
begin
  QHotels := DataModule1.GetHotelsQuery;
  QTypes := DataModule1.GetTourTypesQuery;
  try
    HotelOptions := '';
    while not QHotels.Eof do
    begin
      HotelOptions := HotelOptions + Format('<option value="%d">%s</option>',
        [QHotels.FieldByName('HotelId').AsInteger,
         HtmlEscape(QHotels.FieldByName('HotelName').AsString)]);
      QHotels.Next;
    end;

    TypeOptions := '';
    while not QTypes.Eof do
    begin
      TypeOptions := TypeOptions + Format('<option value="%d">%s</option>',
        [QTypes.FieldByName('TourTypeId').AsInteger,
         HtmlEscape(QTypes.FieldByName('TypeName').AsString)]);
      QTypes.Next;
    end;
  finally
    QHotels.Free;
    QTypes.Free;
  end;

  Response.Content := PageLayout('Оформление заказа тура',
    '<form method="POST" action="/tourism/order">' +
    '<p>Имя клиента: <input type="text" name="ClientName" required></p>' +
    '<p>Телефон: <input type="text" name="ClientPhone" required></p>' +
    '<p>Email: <input type="email" name="ClientEmail"></p>' +
    '<p>Тип тура: <select name="TourTypeId">' + TypeOptions + '</select></p>' +
    '<p>Отель: <select name="HotelId">' + HotelOptions + '</select></p>' +
    '<p>Дата начала: <input type="date" name="StartDate" required></p>' +
    '<p>Дата окончания: <input type="date" name="EndDate" required></p>' +
    '<p>Количество человек: <input type="number" name="NumPeople" min="1" value="1"></p>' +
    '<p>Сумма, руб.: <input type="number" name="TotalPrice" min="0" step="0.01"></p>' +
    '<p><button type="submit">Оформить</button></p>' +
    '</form>');
  Handled := True;
end;

procedure TWebModule1.HandleOrderSubmit(Sender: TObject; Request: TWebRequest;
  Response: TWebResponse; var Handled: Boolean);
var
  Ok: Boolean;
  ErrMsg: string;
  StartDate, EndDate: TDate;
begin
  StartDate := StrToDateDef(Request.ContentFields.Values['StartDate'], 0);
  EndDate := StrToDateDef(Request.ContentFields.Values['EndDate'], 0);

  Ok := DataModule1.CreateOrder(
    Request.ContentFields.Values['ClientName'],
    Request.ContentFields.Values['ClientPhone'],
    Request.ContentFields.Values['ClientEmail'],
    StrToIntDef(Request.ContentFields.Values['TourTypeId'], 0),
    StrToIntDef(Request.ContentFields.Values['HotelId'], 0),
    StrToIntDef(Request.ContentFields.Values['ServiceId'], 0),
    StartDate, EndDate,
    StrToIntDef(Request.ContentFields.Values['NumPeople'], 1),
    StrToCurrDef(Request.ContentFields.Values['TotalPrice'], 0),
    ErrMsg);

  if Ok then
    Response.Content := PageLayout('Заказ оформлен',
      '<p>Заказ успешно сохранён.</p><p><a href="/tourism/orders">Список заказов</a></p>')
  else
    Response.Content := PageLayout('Ошибка',
      '<p style="color:red">' + HtmlEscape(ErrMsg) + '</p>' +
      '<p><a href="/tourism/order">Назад к форме</a></p>');
  Handled := True;
end;

procedure TWebModule1.HandleOrdersList(Sender: TObject; Request: TWebRequest;
  Response: TWebResponse; var Handled: Boolean);
var
  Q: TFDQuery;
  Rows: string;
begin
  Q := DataModule1.GetOrdersQuery;
  try
    Rows := '';
    while not Q.Eof do
    begin
      Rows := Rows + Format(
        '<tr><td>%d</td><td>%s</td><td>%s</td><td>%s</td><td>%s - %s</td><td>%d</td><td>%.2f</td><td>%s</td></tr>',
        [Q.FieldByName('OrderId').AsInteger,
         HtmlEscape(Q.FieldByName('ClientName').AsString),
         HtmlEscape(Q.FieldByName('TypeName').AsString),
         HtmlEscape(Q.FieldByName('HotelName').AsString),
         FormatDateTime('dd.mm.yyyy', Q.FieldByName('StartDate').AsDateTime),
         FormatDateTime('dd.mm.yyyy', Q.FieldByName('EndDate').AsDateTime),
         Q.FieldByName('NumPeople').AsInteger,
         Q.FieldByName('TotalPrice').AsFloat,
         HtmlEscape(Q.FieldByName('Status').AsString)]);
      Q.Next;
    end;
  finally
    Q.Free;
  end;

  Response.Content := PageLayout('Заказы',
    '<table><tr><th>№</th><th>Клиент</th><th>Тип тура</th><th>Отель</th>' +
    '<th>Период</th><th>Чел.</th><th>Сумма</th><th>Статус</th></tr>' +
    Rows + '</table>');
  Handled := True;
end;

end.
