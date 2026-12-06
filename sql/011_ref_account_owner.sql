-- ref.Account: allow joint and not-yet-assigned owners (Monarch has many joint accounts).
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
IF COL_LENGTH('ref.Account', 'OwnerType') IS NULL
BEGIN
    DECLARE @ck sysname, @sql nvarchar(400);
    SELECT @ck = cc.name
    FROM sys.check_constraints cc
    WHERE cc.parent_object_id = OBJECT_ID('ref.Account')
      AND cc.definition LIKE '%OwnerPersonID%OwnerEntityID%';
    IF @ck IS NOT NULL
    BEGIN
        SET @sql = N'ALTER TABLE ref.Account DROP CONSTRAINT ' + QUOTENAME(@ck);
        EXEC (@sql);
    END
    ALTER TABLE ref.Account ADD OwnerType nvarchar(12) NOT NULL
        CONSTRAINT DF_Account_OwnerType DEFAULT 'Unassigned'
        CONSTRAINT CK_Account_OwnerType CHECK (OwnerType IN ('Person','Joint','Company','Unassigned'));
END
GO
IF OBJECT_ID('ref.CK_Account_Owner') IS NULL
ALTER TABLE ref.Account ADD CONSTRAINT CK_Account_Owner CHECK (
       (OwnerType = 'Person'  AND OwnerPersonID IS NOT NULL AND OwnerEntityID IS NULL)
    OR (OwnerType = 'Company' AND OwnerEntityID IS NOT NULL AND OwnerPersonID IS NULL)
    OR (OwnerType IN ('Joint','Unassigned') AND OwnerPersonID IS NULL AND OwnerEntityID IS NULL));
GO
