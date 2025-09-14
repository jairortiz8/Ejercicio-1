/****************************************************************************************
* SCRIPT: 04_consultas_analisis.sql
* PROPÓSITO: Realizar consultas analíticas sobre el modelo dimensional.
* AUTOR: [Tu Nombre]
* FECHA: 13-09-2025
*
* DESCRIPCIÓN:
* Este script contiene las consultas SQL para responder a las preguntas de negocio
* del proyecto. Las consultas son simples y eficientes gracias al modelo en estrella.
*
* ORDEN DE EJECUCIÓN:
* Ejecutar después de que el proceso ETL esté completo.
****************************************************************************************/

-----------------------------------------------------------------------------------------
-- CONSULTA 1: Total de ventas por cliente
-- Une la tabla de hechos con la dimensión de cliente para agrupar por nombre.
-----------------------------------------------------------------------------------------
SELECT
    dc.FirstName + ' ' + dc.LastName AS CustomerName,
    FORMAT(SUM(fs.TotalAmount), 'N2') AS TotalSales -- Se formatea para mejor lectura
FROM
    FactSales AS fs
    JOIN DimCustomer AS dc ON fs.CustomerKey = dc.CustomerKey
GROUP BY
    dc.FirstName, dc.LastName
ORDER BY
    SUM(fs.TotalAmount) DESC; -- Ordena de mayor a menor venta
GO

-----------------------------------------------------------------------------------------
-- CONSULTA 2: Total de ventas por género musical
-- Une la tabla de hechos con la dimensión de pista para agrupar por género.
-----------------------------------------------------------------------------------------
SELECT
    dt.GenreName,
    FORMAT(SUM(fs.TotalAmount), 'N2') AS TotalSales
FROM
    FactSales AS fs
    JOIN DimTrack AS dt ON fs.TrackKey = dt.TrackKey
GROUP BY
    dt.GenreName
ORDER BY
    SUM(fs.TotalAmount) DESC;
GO

-----------------------------------------------------------------------------------------
-- CONSULTA 3: Total de ventas por artista
-- Une la tabla de hechos con la dimensión de pista para agrupar por artista.
-----------------------------------------------------------------------------------------
SELECT
    dt.ArtistName,
    FORMAT(SUM(fs.TotalAmount), 'N2') AS TotalSales
FROM
    FactSales AS fs
    JOIN DimTrack AS dt ON fs.TrackKey = dt.TrackKey
WHERE
    dt.ArtistName IS NOT NULL -- Excluir ventas de pistas sin artista asociado
GROUP BY
    dt.ArtistName
ORDER BY
    SUM(fs.TotalAmount) DESC;
GO

-----------------------------------------------------------------------------------------
-- CONSULTA 4: Total de ventas por país
-- Une la tabla de hechos con la dimensión de cliente para agrupar por país.
-----------------------------------------------------------------------------------------
SELECT
    dc.Country,
    FORMAT(SUM(fs.TotalAmount), 'N2') AS TotalSales
FROM
    FactSales AS fs
    JOIN DimCustomer AS dc ON fs.CustomerKey = dc.CustomerKey
GROUP BY
    dc.Country
ORDER BY
    SUM(fs.TotalAmount) DESC;
GO