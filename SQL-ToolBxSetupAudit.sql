
DECLARE @APPLYUPDATE BIT = 0 -- SET TO '1' AND EXECUTE TO ENABLE API, WEB HOOKS, AND TO SET AUTO-APPLY TO 'YES'
DECLARE @TOOLBXPASSWORD VARCHAR(15) = '' 

/*
-- COPY PSI TO CREATE A USER WITH:
-- USERNAME 'ToolBx' 
-- EMAIL 'support@toolbx.com' 
-- WEBTRACK USERNAME 'ToolBx' 
-- WEB TRACK PASSWORD '#####' (USE LASTPASS TO GENERATE PASSWORD) 
-- ENSURE 'NEVER RESET PASSWORD' IS CHECKED 
*/

/*****************************************************************************************************************************************************
********************************************* STOP!!! DO NOT MAKE ANY FURTHER ADJUSTMENTS TO THIS SCRIPT *********************************************
******************************************************************************************************************************************************/

DECLARE @WEBTRACKINSTANCEID INT = (SELECT WebTrackInstanceID FROM WebTrackInstance WITH(NOLOCK) WHERE Deleted = 0 AND DefaultInstance = 1)

IF @APPLYUPDATE = 1
BEGIN
	UPDATE SystemOption SET OptionValue = 1 WHERE SystemOptionID IN (20021,20139)
		
	UPDATE SystemOption SET 
	OptionValue = (SELECT OptionValue FROM SystemOption WITH(NOLOCK) WHERE SystemOptionID = '17243') 
	WHERE SystemOptionID = '20049' AND (OptionValue = '' OR OptionValue IS NULL)

	UPDATE WebTrackSystemOption SET OptionValue = 2 WHERE WebTrackInstanceID = @WEBTRACKINSTANCEID AND SystemOptionID IN (17214) -- Automatically apply Web Track sales orders (0 = 'No', 1 = 'Yes, park', 2 = 'Yes, complete' 
	UPDATE WebTrackSystemOption SET OptionValue = 1 WHERE WebTrackInstanceID = @WEBTRACKINSTANCEID AND SystemOptionID IN (17217) -- Automatically apply Web Track quotes (0 = 'No', 1 = 'Yes')
END

SELECT DatabaseVersion FROM CONTROL WITH(NOLOCK)

SELECT CASE WHEN SystemOptionID = 20021 THEN 'Enable eBusiness' WHEN SystemOptionID = 20139 THEN 'Use eBusiness service for WebHosts' END AS 'OptionName', '=' [=], CASE WHEN OptionValue = 1 THEN 'Yes' WHEN OptionValue = 0 THEN 'No' END AS 'OptionValue'
--, SystemOptionID
FROM SystemOption WITH(NOLOCK) WHERE SystemOptionID IN (20021,20139)
	UNION
SELECT OptionName, '=' [=], OptionValue
--, SystemOptionID 
FROM SystemOption WITH(NOLOCK) WHERE SystemOptionID IN (20049,17243)
ORDER BY OptionValue ASC

SELECT WT.Name [WebTrackInstance], '-' [-], ISNULL(LoginName,'') [Username], @TOOLBXPASSWORD [Password], RTRIM(WT.FrontendURL, '/') + '/BisTrackWebStoreAPI' [URL]
FROM WebTrackInstance WT WITH(NOLOCK)
LEFT JOIN WebTrackUser WU WITH(NOLOCK) ON WT.WebTrackInstanceID = WU.WebTrackInstanceID AND WU.LoginName = 'ToolBx' 
WHERE WT.WebTrackInstanceID = @WEBTRACKINSTANCEID

SELECT WT.Name [WebTrackInstance], '-' [-], WO.OptionName, '=' [=], PM.PaymentMethodCode + ' - ' + PM.Name [Option Value]
FROM WebTrackSystemOption WO WITH(NOLOCK) 
LEFT JOIN PaymentMethod PM WITH(NOLOCK) ON PM.PaymentMethodID = WO.OptionValue 
INNER JOIN WebTrackInstance WT WITH(NOLOCK) ON WT.WebTrackInstanceID = WO.WebTrackInstanceID AND WT.WebTrackInstanceID = @WEBTRACKINSTANCEID
WHERE WO.SystemOptionID IN (17265,17207)
	UNION 
SELECT WT.Name [WebTrackInstance], '-' [-], WO.OptionName, '=' [=], CD.Name [Option Value]
FROM WebTrackSystemOption WO WITH(NOLOCK) 
LEFT JOIN CashDrawer CD WITH(NOLOCK) ON CD.CashDrawerID = WO.OptionValue 
INNER JOIN WebTrackInstance WT WITH(NOLOCK) ON WT.WebTrackInstanceID = WO.WebTrackInstanceID AND WT.WebTrackInstanceID = @WEBTRACKINSTANCEID
WHERE WO.SystemOptionID = 17208 
	UNION
SELECT WT.Name [WebTrackInstance], '-' [-], WO.OptionName, '=' [=],
CASE 
WHEN WO.SystemOptionID = 17214 AND WO.OptionValue = '0' THEN 'No'
WHEN WO.SystemOptionID = 17214 AND WO.OptionValue = '1' THEN 'Yes, park'
WHEN WO.SystemOptionID = 17214 AND WO.OptionValue = '2' THEN 'Yes, complete *** DOES NOT ACTUALLY COMPLETE, FUN! ***'
WHEN WO.SystemOptionID = 17217 AND WO.OptionValue = '0' THEN 'No'
WHEN WO.SystemOptionID = 17217 AND WO.OptionValue = '1' THEN 'Yes'
END AS [Option Value]
FROM WebTrackSystemOption WO WITH(NOLOCK) 
INNER JOIN WebTrackInstance WT WITH(NOLOCK) ON WT.WebTrackInstanceID = WO.WebTrackInstanceID AND WT.WebTrackInstanceID = @WEBTRACKINSTANCEID
WHERE WO.SystemOptionID IN (17214,17217) 