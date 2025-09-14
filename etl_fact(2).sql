/****************************************************************************************
* SCRIPT: 03_etl_hechos.sql
* PROPÓSITO: Poblar la tabla de hechos (FactSales).
* AUTOR: Jair Ortiz
* FECHA: 13-09-2025
*
* DESCRIPCIÓN:
* Este script realiza el proceso de ETL para la tabla de hechos. Une los datos
* transaccionales de 'InvoiceLine' e 'Invoice' con las dimensiones ya creadas
* para obtener sus claves sustitutas (surrogate keys).
*
* ORDEN DE EJECUCIÓN:
* Debe ejecutarse DESPUÉS de '02_etl_dimensions.sql'.
****************************************************************************************/

SET NOCOUNT ON;

-----------------------------------------------------------------------------------------
-- 1. CARGA DE LA TABLA DE HECHOS (FactSales)
-----------------------------------------------------------------------------------------
-- PROPÓSITO: Registrar cada línea de venta con sus métricas y sus correspondientes
--            claves a las dimensiones.
-- TRANSFORMACIÓN: La transformación principal es el proceso de BÚSQUEDA (LOOKUP).
--                 Para cada fila de venta, se buscan las claves ('CustomerKey',
--                 'TrackKey', 'DateKey') en las tablas de dimensión correspondientes.

PRINT 'Iniciando la carga de FactSales...';

INSERT INTO FactSales (
    InvoiceId,
    DateKey,
    CustomerKey,
    TrackKey,
    UnitPrice,
    Quantity
)
SELECT
    il.InvoiceId,
    dd.DateKey,         -- Clave sustituta de DimDate
    dc.CustomerKey,     -- Clave sustituta de DimCustomer
    dt.TrackKey,        -- Clave sustituta de DimTrack
    il.UnitPrice,       -- Métrica
    il.Quantity         -- Métrica
FROM
    Chinook.dbo.InvoiceLine AS il
    -- Se une con Invoice para obtener la fecha (InvoiceDate) y el cliente (CustomerId)
    JOIN Chinook.dbo.Invoice AS i ON il.InvoiceId = i.InvoiceId
    -- Se une con DimCustomer usando la clave de negocio (CustomerId) para encontrar el CustomerKey
    JOIN DimCustomer AS dc ON i.CustomerId = dc.CustomerId
    -- Se une con DimTrack usando la clave de negocio (TrackId) para encontrar el TrackKey
    JOIN DimTrack AS dt ON il.TrackId = dt.TrackId
    -- Se une con DimDate usando la fecha convertida al formato YYYYMMDD para encontrar el DateKey
    JOIN DimDate AS dd ON CONVERT(INT, CONVERT(VARCHAR(8), i.InvoiceDate, 112)) = dd.DateKey;

PRINT 'Carga de FactSales completada exitosamente.';
GO