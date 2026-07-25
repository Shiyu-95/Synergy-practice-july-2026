library TourismWebApp;

{
  Кейс-задача №4.
  WEB-приложение на Delphi 10.2 (WebBroker), развёртываемое как ISAPI-модуль
  под Microsoft IIS. Тема: каталог туров и оформление заказа (та же
  предметная область, что и БД "Туризм" из кейс-задачи №3), данные хранятся
  в MS SQL Server (см. mssql_tourism_db.sql).
}

uses
  WebBroker,
  Winapi.ActiveX,
  Winapi.Windows,
  Web.WebBind,
  Web.Win.ISAPIApp,
  Web.Win.ISAPIThreadPool,
  WebModuleUnit1 in 'WebModuleUnit1.pas' {WebModule1: TWebModule},
  DataModuleUnit1 in 'DataModuleUnit1.pas' {DataModule1: TDataModule};

{$R *.res}

exports
  GetExtensionVersion,
  HttpExtensionProc,
  TerminateExtension;

begin
  CoInitFlags := COINIT_MULTITHREADED;
  Application.Initialize;
  Application.WebModuleClass := WebModuleClass;
  Application.Run;
end.
