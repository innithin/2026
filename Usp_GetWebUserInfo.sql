

IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE name = 'WebPassword'
      AND object_id = OBJECT_ID('UserMain')
)
BEGIN
    ALTER TABLE UserMain
    ADD WebPassword NVARCHAR(200)
	DEFAULT 'okE/i2R974JNCMq5R3dJ6BVtbMnUOghRTHJD/JNapKQ=';
END
GO
----
--okE/i2R974JNCMq5R3dJ6BVtbMnUOghRTHJD/JNapKQ=
UPDATE UserMain SET WebPassword='okE/i2R974JNCMq5R3dJ6BVtbMnUOghRTHJD/JNapKQ='

-- CREATE IF NOT EXISTS
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE type = 'P' 
    AND name = 'Usp_GetWebUserInfo'
)
BEGIN
    EXEC ('CREATE PROCEDURE Usp_GetWebUserInfo AS BEGIN SET NOCOUNT ON; END');
END
GO
ALTER Proc [dbo].[Usp_GetWebUserInfo]  
(@UserName VARCHAR(20),  
@Password NVARCHAR(500) = NULL,  
@BusinessID INT = NULL  
)  
AS  
BEGIN  
DECLARE @UserID INT,@DefBranchID INT   
SELECT @UserID = UserID FROM  dbo.UserMain WITH (NOLOCK)  
WHERE UserName = @UserName   
AND IsActive = 1  
AND WebPassword = @Password  
  
SELECT @DefBranchID = MIN(BranchID) FROM dbo.Branch WHERE BusinessID = @BusinessID AND IsDefault = 1  
  
SELECT  U.UserID,  
 U.UserName,  
 U.[WebPassword] AS [Password],  
 U.UserType,  
 U.IsActive,  
 ISNULL(U.StaffId,0) AS StaffId,  
 U.ModifiedOn,  
 U.IsEncrypted,  
 U.Password1,  
 U.Password2,  
 U.BusinessID,  
 S.StaffID AS StaffCode,  
 ISNULL(S.FirstNameEn,'')+' '+ISNULL(S.MiddleNameEn,'')+' '+ISNULL(S.LastNameEn,'') AS StaffNameEn,  
 ISNULL(S.FirstNameAr,'')+' '+ISNULL(S.MiddleNameAr,'')+' '+ISNULL(S.LastNameAr,'') AS StaffNameAr,  
 ISNULL(@DefBranchID,0) AS DefBranchID,  
 (SELECT ISNULL(BranchNameEn,'') +'-'+ ISNULL(BranchNameAr,'') FROM dbo.Branch WHERE BranchID = @DefBranchID) AS DefBranchName,  
 (SELECT InventoryBranchCode FROM dbo.Branch WHERE BranchID = @DefBranchID) AS DefBranchCode,  
  (SELECT IsMainStore FROM dbo.Branch WHERE BranchID = @DefBranchID) AS IsMainStore  
   
  
   
FROM dbo.UserMain U WITH (NOLOCK) LEFT JOIN dbo.Staffs  S ON U.StaffID = S.ESCAccountHeadID  
WHERE UserID = @UserID  
  
  
END
GO