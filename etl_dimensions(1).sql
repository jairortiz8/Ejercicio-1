/****************************************************************************************
* SCRIPT: 02_etl_dimensions.sql
* PROPÓSITO: Poblar las tablas de dimensión (DimCustomer, DimTrack, DimDate).
* AUTOR: Jair Ortiz
* FECHA: 13-09-2025
*
* DESCRIPCIÓN:
* Este script realiza el proceso de Extracción, Transformación y Carga (ETL) para
* las dimensiones del modelo en estrella.
*
* ORDEN DE EJECUCIÓN:
* Debe ejecutarse DESPUÉS de '01_crear_tablas.sql' y ANTES de '03_etl_hechos.sql'.
****************************************************************************************/

-- Se recomienda deshabilitar el conteo de filas para un output más limpio en la consola.
SET NOCOUNT ON;

-----------------------------------------------------------------------------------------
-- 1. CARGA DE LA DIMENSIÓN DE CLIENTES (DimCustomer)
-----------------------------------------------------------------------------------------
-- PROPÓSITO: Poblar la tabla DimCustomer con datos de la tabla de origen 'Customer'.
-- TRANSFORMACIÓN: Es una carga directa, ya que la estructura es muy similar.
--                 El 'CustomerKey' se genera automáticamente por la propiedad IDENTITY.

PRINT 'Iniciando la carga de DimCustomer...';

INSERT INTO DimCustomer (
    CustomerId,
    FirstName,
    LastName,
    Company,
    City,
    State,
    Country,
    PostalCode
)
SELECT
    CustomerId,     -- Clave de negocio original
    FirstName,
    LastName,
    Company,
    City,
    State,
    Country,
    PostalCode
FROM
    Chinook.dbo.Customer; -- Asegúrate de usar el nombre correcto de tu base de datos origen

PRINT 'Carga de DimCustomer completada exitosamente.';
GO

-----------------------------------------------------------------------------------------
-- 2. CARGA DE LA DIMENSIÓN DE PISTAS (DimTrack)
-----------------------------------------------------------------------------------------
-- PROPÓSITO: Poblar DimTrack consolidando información de 5 tablas diferentes.
-- TRANSFORMACIÓN: La transformación principal es la DESNORMALIZACIÓN. Se unen las
--                 tablas Track, Album, Artist, Genre y MediaType para crear un
--                 registro único y completo por cada pista. Esto simplifica y
--                 acelera las consultas de análisis futuras.

PRINT 'Iniciando la carga de DimTrack...';

INSERT INTO DimTrack (
    TrackId,
    TrackName,
    AlbumTitle,
    ArtistName,
    GenreName,
    MediaTypeName,
    Composer,
    Milliseconds
)
SELECT
    t.TrackId,          -- Clave de negocio original
    t.Name AS TrackName,
    al.Title AS AlbumTitle,
    ar.Name AS ArtistName,
    g.Name AS GenreName,
    mt.Name AS MediaTypeName,
    t.Composer,
    t.Milliseconds
FROM
    Chinook.dbo.Track AS t
    -- Usamos LEFT JOIN como buena práctica para no perder pistas si alguna
    -- referencia (ej. un álbum) no existiera.
    LEFT JOIN Chinook.dbo.Album AS al ON t.AlbumId = al.AlbumId
    LEFT JOIN Chinook.dbo.Artist AS ar ON al.ArtistId = ar.ArtistId
    LEFT JOIN Chinook.dbo.Genre AS g ON t.GenreId = g.GenreId
    LEFT JOIN Chinook.dbo.MediaType AS mt ON t.MediaTypeId = mt.MediaTypeId;

PRINT 'Carga de DimTrack completada exitosamente.';
GO

-----------------------------------------------------------------------------------------
-- 3. CARGA DE LA DIMENSIÓN DE TIEMPO (DimDate)
-----------------------------------------------------------------------------------------
-- PROPÓSITO: Poblar DimDate con un registro único por cada fecha de venta.
-- TRANSFORMACIÓN: Se extraen las fechas únicas de la tabla 'Invoice'. Para cada
--                 fecha, se calculan y derivan sus atributos (año, mes, trimestre, etc.)
--                 usando funciones de fecha de SQL Server. La clave 'DateKey' se
--                 formatea como un entero YYYYMMDD para uniones eficientes.

PRINT 'Iniciando la carga de DimDate...';

INSERT INTO DimDate (
    DateKey,
    FullDate,
    Year,
    Quarter,
    Month,
    MonthName,
    Day,
    DayOfWeek
)
SELECT DISTINCT
    -- Convierte la fecha a formato 'YYYYMMDD' y luego a entero para crear la clave.
    CONVERT(INT, CONVERT(VARCHAR(8), InvoiceDate, 112)) AS DateKey,
    InvoiceDate AS FullDate,
    YEAR(InvoiceDate) AS Year,
    DATEPART(QUARTER, InvoiceDate) AS Quarter,
    MONTH(InvoiceDate) AS Month,
    DATENAME(MONTH, InvoiceDate) AS MonthName,
    DAY(InvoiceDate) AS Day,
    DATEPART(WEEKDAY, InvoiceDate) AS DayOfWeek
FROM
    Chinook.dbo.Invoice
ORDER BY
    FullDate;

PRINT 'Carga de DimDate completada exitosamente.';
GO