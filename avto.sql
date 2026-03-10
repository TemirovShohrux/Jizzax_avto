select *
from Jizzax_Avto..avto

--Eng ko'p ishlab chiqarilgan avtomabil
select 
	model,
	COUNT(*) AS jami_soni,
	ROUND(COUNT(*)*100/(SELECT COUNT(*) FROM  Jizzax_Avto..avto),2) AS ulushi_foizda
from Jizzax_Avto..avto
GROUP BY model
ORDER BY jami_soni DESC

SELECT
	smena,
	COUNT(*) AS jami_ish,
	SUM( CASE WHEN status ='Brak' THEN 1 ELSE 0 END) AS Brak_soni,
	ROUND(SUM( CASE WHEN status ='Brak' THEN 1 ELSE 0 END)*100/COUNT(*),2) AS brak_foizi,
	Round(AVG(bosim_atm),1) AS o_rtacha_bosim
from Jizzax_Avto..avto
GROUP BY smena
ORDER BY brak_foizi, o_rtacha_bosim DESC 

-- hodimlar reytingi (Bosim va sifat bo'yicha)

SELECT 
	xodim_id,
	COUNT(*) AS jami_mahsulotlar,
	SUM( CASE WHEN status='Brak' THEN 1 ELSE 0 END) AS Brak_soni,
	ROUND(AVG(bosim_atm),1) AS o_rtacha_bosim,
	-- samaradorlik koeffisienti
	-- SAMARADORLIK=(SIFAT_FOIZI)-(TEXNIKA_OG'ISHI)
	-- iDEAL O'RTACHA BOSIM 110 ATM CHUNKI BU BOSIMDA BIRORTA BRAK CHIQMAGAN
	ROUND(
		(SUM(CASE WHEN status ='Tayyor' THEN 1 ELSE 0 END)*100/COUNT(*))-ABS(110-AVG(bosim_atm)),2) AS samaradorlik_skori
FROM Jizzax_Avto..avto
GROUP BY xodim_id
ORDER BY samaradorlik_skori DESC

--Zavod sharoitida faqat sifat va qurilma bosim emas , balki ishlash tezligi ham ahamiyatga ega 
-- shunung uchun TEZLIKNI HAM qo'shib xodimni baholaymiz
--1 sifat brak chiqarmaslik 0-50 ball
--2 texnika bosim 110 da ushlab turish 0-30 ball
--3 tezlik 0-20 ball

WITH xodimStatistika AS (
	SELECT
		xodim_id,
		smena,
		COUNT(*) AS mahsulot_soni,
		SUM(CASE WHEN status = 'Tayyor' THEN 1 ELSE 0 END)*100.0/ COUNT(*) AS sifat_foizi,
		AVG(bosim_atm)  AS AVG_BOSIM,

		-- SMENADAGI O'RTACHA TEZLIKNI HISOBLASH WINDOW FUNCTION BILAN

		AVG(COUNT(*))
			OVER(PARTITION BY smena) AS smena_o_rtacha_tezligi
		FROM Jizzax_Avto..avto
		GROUP BY xodim_id, smena
		)

		SELECT
		xodim_id,
		smena,
		mahsulot_soni,
		ROUND(
			   (sifat_foizi*0.5)+((30-ABS(110-AVG_BOSIM))*1.0)+((mahsulot_soni/smena_o_rtacha_tezligi)*20.0),2)
			   AS  Yakuniy_samaradorlik_skori
		FROM xodimStatistika
		ORDER BY Yakuniy_samaradorlik_skori DESC;