--DATABASE OLUŞTURMUŞTUM. ŞİMDİ TABLOMU OLUŞTURUYORUM.
CREATE TABLE Market_Satislari (
[Invoice ID] VARCHAR(50),
[Date] DATE,
[Time] TIME,
[Gender] VARCHAR(10),
[Location] VARCHAR(100),
[City] VARCHAR(50),
[Member] VARCHAR(10),
[Category] VARCHAR(50),
[Price] FLOAT,
[Quantity] INT,
[Total] FLOAT,
[Payment] VARCHAR(20),
[Rating] FLOAT
);

--EXCEL DOSYASINDAKİ VERİLERİ İÇERİ AKTARIYORUM.
BULK INSERT Market_Satislari
FROM 'C:\\Users\\emekt\\OneDrive\\Desktop\\sales.csv'
WITH (
FIRSTROW = 2,
FIELDTERMINATOR = ',',
ROWTERMINATOR = '\n',
CODEPAGE = '65001',
TABLOCK
);

SELECT * FROM DBO.Market_Satislari

--1. Toplam kaç satış yapılmış?
SELECT COUNT([Invoice ID]) as [Toplam Satış]
FROM dbo.Market_Satislari

--2.Toplam ciro ne kadar?
SELECT sum(Total) as [Toplam Ciro]
from dbo.Market_Satislari

--3.Toplam kaç adet ürün satılmış?
select sum(quantity) as [Toplam Ürün Adedi]
from dbo.Market_Satislari

--4. Kaç farklı şehir var ve hangileri?
select distinct City
from dbo.Market_Satislari

--5. En çok satış yapılan şehir hangisi?
SELECT top 1 city, sum(Quantity) as [Toplam Satış]
from dbo.Market_Satislari
group by city 
order by sum(Quantity) desc

--6. Kategori bazında toplam ciro nedir?
select Category, sum(total) as [Ortalama Ciro]
from dbo.Market_Satislari
group by Category

--7. Üyelik durumuna göre ortalama harcama nedir?
select Member, avg(total) as [Ortalama Harcama]
from dbo.Market_Satislari
group by Member

--8. Kadın ve erkek müşterilerin ortalama puanını bulunuz?
SELECT Gender, avg(Rating) as [Ortalama Puan]
from dbo.Market_Satislari
group by Gender

--9. Saatlik satış yoğunluğunu bulunuz.
SELECT DATEPART(HOUR, CAST(Time AS datetime)) AS Saat, 
SUM(Total) AS [Saatlik Toplam Satış]
FROM dbo.Market_Satislari
GROUP BY DATEPART(HOUR, CAST(Time AS datetime))
ORDER BY Saat;

--10. Fiyatı 50 TL üzeri olan satışların oranını bulunuz.
SELECT CAST( COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Market_Satislari) AS DECIMAL(5,2)) AS ORAN
FROM Market_Satislari
WHERE Price > 50;

--11. En yüksek ortalama puan alan kategori hangisi?
SELECT TOP 1 Category , AVG(Rating) as [ORTALAMA PUAN]
FROM DBO.Market_Satislari
GROUP BY Category
ORDER BY AVG(Rating) DESC

--12. Hangi şehirde üyeler, üye olmayanlardan daha fazla harcama yapmış?

SELECT 
City,
SUM(CASE WHEN member = 'yes' THEN total END) AS [Üye Olanların Harcaması],
SUM(CASE WHEN member = 'no' THEN total END) AS [Üye Olmayanların Harcaması]
FROM dbo.Market_Satislari
GROUP BY City
HAVING
SUM(CASE WHEN member = 'yes' THEN total END) >
SUM(CASE WHEN member = 'no' THEN total END);
