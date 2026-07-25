unit DataModuleUnit1;

{
  Модуль доступа к данным: подключение к MS SQL Server через FireDAC.
  Строка подключения читается из TourismWebApp.ini, лежащего рядом
  с DLL на сервере
}

interface

uses
  System.SysUtils, System.Classes, System.IniFiles,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef, FireDAC.VCLUI.Wait,
  FireDAC.Comp.Client, FireDAC.Stan.Param, FireDAC.DatS,
  FireDAC.DApt.Intf, FireDAC.DApt, FireDAC.Comp.DataSet;

type
  TDataModule1 = class(TDataModule)
    FDConnection1: TFDConnection;
    procedure DataModuleCreate(Sender: TObject);
  private
    procedure LoadConnectionSettings;
  public
    { Возвращает список отелей вместе со страной (JOIN Hotels + Countries) }
    function GetHotelsQuery: TFDQuery;
    { Возвращает список типов туров }
    function GetTourTypesQuery: TFDQuery;
    { Возвращает список услуг }
    function GetServicesQuery: TFDQuery;
    { Возвращает список заказов с расшифровкой связанных справочников }
    function GetOrdersQuery: TFDQuery;
    { Создаёт новый заказ. Возвращает True при успехе. }
    function CreateOrder(const AClientName, AClientPhone, AClientEmail: string;
      ATourTypeId, AHotelId: Integer; AServiceId: Integer;
      AStartDate, AEndDate: TDate; ANumPeople: Integer;
      ATotalPrice: Currency; out AErrorMessage: string): Boolean;
  end;

var
  DataModule1: TDataModule1;

implementation

{$R *.dfm}

procedure TDataModule1.DataModuleCreate(Sender: TObject);
begin
  LoadConnectionSettings;
end;

procedure TDataModule1.LoadConnectionSettings;
var
  Ini: TIniFile;
  IniPath: string;
begin
  // Файл настроек лежит рядом с DLL на сервере IIS.
  IniPath := ExtractFilePath(GetModuleName(HInstance)) + 'TourismWebApp.ini';
  Ini := TIniFile.Create(IniPath);
  try
    FDConnection1.Params.Clear;
    FDConnection1.Params.DriverID := 'MSSQL';
    FDConnection1.Params.Database := Ini.ReadString('Database', 'Name', 'TourismWeb');
    FDConnection1.Params.Values['Server'] := Ini.ReadString('Database', 'Server', 'localhost');
    FDConnection1.Params.Values['OSAuthent'] := Ini.ReadString('Database', 'OSAuthent', 'Yes');
    FDConnection1.Params.UserName := Ini.ReadString('Database', 'User', '');
    FDConnection1.Params.Password := Ini.ReadString('Database', 'Password', '');
    FDConnection1.Params.Add('MetaDefSchema=dbo');
    FDConnection1.LoginPrompt := False;
  finally
    Ini.Free;
  end;
end;

function TDataModule1.GetHotelsQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FDConnection1;
  Result.SQL.Text :=
    'SELECT h.HotelId, h.HotelName, h.Stars, h.Address, c.CountryName ' +
    'FROM dbo.Hotels h JOIN dbo.Countries c ON c.CountryId = h.CountryId ' +
    'ORDER BY h.HotelName';
  Result.Open;
end;

function TDataModule1.GetTourTypesQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FDConnection1;
  Result.SQL.Text := 'SELECT TourTypeId, TypeName, Description FROM dbo.TourTypes ORDER BY TypeName';
  Result.Open;
end;

function TDataModule1.GetServicesQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FDConnection1;
  Result.SQL.Text := 'SELECT ServiceId, ServiceName, Price FROM dbo.Services ORDER BY ServiceName';
  Result.Open;
end;

function TDataModule1.GetOrdersQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FDConnection1;
  Result.SQL.Text :=
    'SELECT o.OrderId, o.ClientName, tt.TypeName, h.HotelName, ' +
    '       o.StartDate, o.EndDate, o.NumPeople, o.TotalPrice, o.Status ' +
    'FROM dbo.Orders o ' +
    'JOIN dbo.TourTypes tt ON tt.TourTypeId = o.TourTypeId ' +
    'JOIN dbo.Hotels h ON h.HotelId = o.HotelId ' +
    'ORDER BY o.StartDate DESC';
  Result.Open;
end;

function TDataModule1.CreateOrder(const AClientName, AClientPhone,
  AClientEmail: string; ATourTypeId, AHotelId: Integer; AServiceId: Integer;
  AStartDate, AEndDate: TDate; ANumPeople: Integer; ATotalPrice: Currency;
  out AErrorMessage: string): Boolean;
var
  Cmd: TFDQuery;
begin
  Result := False;
  AErrorMessage := '';

  // Базовая валидация на стороне сервера (не доверяем только клиенту).
  if Trim(AClientName) = '' then
  begin
    AErrorMessage := 'Не указано имя клиента';
    Exit;
  end;
  if ANumPeople <= 0 then
  begin
    AErrorMessage := 'Количество человек должно быть больше нуля';
    Exit;
  end;
  if AEndDate < AStartDate then
  begin
    AErrorMessage := 'Дата окончания тура раньше даты начала';
    Exit;
  end;

  Cmd := TFDQuery.Create(nil);
  try
    Cmd.Connection := FDConnection1;
    Cmd.SQL.Text :=
      'INSERT INTO dbo.Orders ' +
      '(ClientName, ClientPhone, ClientEmail, TourTypeId, HotelId, ServiceId, ' +
      ' StartDate, EndDate, NumPeople, TotalPrice, Status) ' +
      'VALUES (:ClientName, :ClientPhone, :ClientEmail, :TourTypeId, :HotelId, :ServiceId, ' +
      '        :StartDate, :EndDate, :NumPeople, :TotalPrice, ''NEW'')';

    Cmd.ParamByName('ClientName').AsString := AClientName;
    Cmd.ParamByName('ClientPhone').AsString := AClientPhone;
    if AClientEmail = '' then
      Cmd.ParamByName('ClientEmail').Clear
    else
      Cmd.ParamByName('ClientEmail').AsString := AClientEmail;
    Cmd.ParamByName('TourTypeId').AsInteger := ATourTypeId;
    Cmd.ParamByName('HotelId').AsInteger := AHotelId;
    if AServiceId <= 0 then
      Cmd.ParamByName('ServiceId').Clear
    else
      Cmd.ParamByName('ServiceId').AsInteger := AServiceId;
    Cmd.ParamByName('StartDate').AsDate := AStartDate;
    Cmd.ParamByName('EndDate').AsDate := AEndDate;
    Cmd.ParamByName('NumPeople').AsInteger := ANumPeople;
    Cmd.ParamByName('TotalPrice').AsCurrency := ATotalPrice;

    Cmd.ExecSQL;
    Result := True;
  except
    on E: Exception do
      AErrorMessage := 'Ошибка сохранения заказа: ' + E.Message;
  end;
  Cmd.Free;
end;

end.
