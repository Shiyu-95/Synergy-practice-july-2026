# TourismWebApp — Delphi 10.2 WebBroker + IIS + MS SQL Server

## Состав проекта

- `TourismWebApp.dpr` — главный файл проекта (ISAPI DLL)
- `WebModuleUnit1.pas/.dfm` — маршруты и генерация HTML
- `DataModuleUnit1.pas/.dfm` — подключение к MS SQL Server через FireDAC
- `../mssql_tourism_db.sql` — скрипт БД для MS SQL Server (T-SQL)

## Шаг 1. База данных

1. Открыть SQL Server Management Studio (или `sqlcmd`), подключиться к своему
   инстансу MS SQL Server.
2. Выполнить скрипт `mssql_tourism_db.sql` — он создаст базу `TourismWeb`,
   5 таблиц и тестовые данные.

## Шаг 2. Сборка проекта в Delphi 10.2

1. `File -> Open Project...` -> выбрать `TourismWebApp.dpr`.
2. Убедиться, что установлен FireDAC-драйвер для MS SQL Server
   (Tools -> Options -> Deployment, либо просто убедиться, что стоит
   `Microsoft OLE DB Driver` / `ODBC Driver for SQL Server`, FireDAC
   использует его через `FireDAC.Phys.MSSQL`).
3. `Project -> Build TourismWebApp` — на выходе получится `TourismWebApp.dll`.

## Шаг 3. Файл настроек подключения

Рядом с DLL создать файл `TourismWebApp.ini`:

```ini
[Database]
Server=localhost\SQLEXPRESS
Name=TourismWeb
OSAuthent=Yes
User=
Password=
```

Если используется SQL-аутентификацию — поставить `OSAuthent=No` и заполнить
`User`/`Password` (пароль в открытом виде хранить не рекомендуется в
продакшене — для учебного стенда это допустимо).

## Шаг 4. Разворачивание на IIS

1. Скопировать `TourismWebApp.dll` и `TourismWebApp.ini` в папку, например
   `C:\inetpub\wwwroot\tourism`.
2. В IIS Manager создать новый **Application Pool** (например `TourismPool`),
   режим — 32-bit или 64-bit в зависимости от того, как собрана DLL
   (Enable 32-Bit Applications = True/False соответственно).
3. Создать **Application** (или Virtual Directory) `/tourism`, указывающий
   физически на `C:\inetpub\wwwroot\tourism`, назначить ему созданный пул.
4. В **Handler Mappings** для этого приложения добавить маппинг
   `*.dll -> ISAPI` (модуль `IsapiModule`), либо убедиться, что в
   `web.config` папки прописано что-то вроде:

   ```xml
   <configuration>
     <system.webServer>
       <handlers>
         <add name="TourismISAPI" path="TourismWebApp.dll" verb="*"
              modules="IsapiModule" resourceType="File" preCondition="bitness64" />
       </handlers>
     </system.webServer>
   </configuration>
   ```

5. В **ISAPI and CGI Restrictions** (на уровне сервера) разрешить выполнение
   `TourismWebApp.dll`.
6. Проверь права NTFS: пул приложения (его identity, например
   `IIS AppPool\TourismPool`) должен иметь право на чтение файла `.dll` и `.ini`.

## Шаг 5. Проверка

Открыть в браузере:

- `http://localhost/tourism/TourismWebApp.dll/hotels` — список отелей
- `http://localhost/tourism/TourismWebApp.dll/order` — форма заказа
- `http://localhost/tourism/TourismWebApp.dll/orders` — список заказов

(Если настроен маппинг без явного указания `.dll` в пути — адреса будут
короче, вида `/tourism/hotels`, в зависимости от конфигурации IIS.)

## Возможные проблемы при первом запуске

- **"HTTP Error 500.0"** — чаще всего не хватает прав NTFS у пула приложения
  или не установлен `Microsoft Visual C++ Redistributable`, нужный FireDAC.
- **Не подключается к БД** — проверь `TourismWebApp.ini`, а также что
  Windows-аутентификация (`OSAuthent=Yes`) работает для identity пула
  (может потребоваться SQL-логин вместо доменной учётки).
- **DLL не грузится (bitness mismatch)** — платформа сборки в Delphi
  (Win32/Win64) должна совпадать с настройкой пула приложения.
