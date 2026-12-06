-- personal: one row per person per tax year (calendar).
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
IF SCHEMA_ID('personal') IS NULL EXEC('CREATE SCHEMA personal');
GO
IF OBJECT_ID('personal.TaxYear') IS NULL
CREATE TABLE personal.TaxYear (
    PersonID       int NOT NULL REFERENCES ref.Person(PersonID),
    TaxYear        smallint NOT NULL,
    TotalIncome    decimal(18,2) NULL,
    TaxableIncome  decimal(18,2) NULL,
    TotalTax       decimal(18,2) NULL,
    CPP            decimal(18,2) NULL,
    BalanceOwing   decimal(18,2) NULL,                -- negative = refund
    AssessedOn     date NULL,
    SourceDoc      nvarchar(200) NOT NULL,
    LoadedOn       datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status         nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final')),
    PRIMARY KEY (PersonID, TaxYear)
);
GO
IF OBJECT_ID('personal.IncomeLine') IS NULL
CREATE TABLE personal.IncomeLine (
    IncomeLineID   int IDENTITY PRIMARY KEY,
    PersonID       int NOT NULL REFERENCES ref.Person(PersonID),
    TaxYear        smallint NOT NULL,
    IncomeType     nvarchar(30) NOT NULL CHECK (IncomeType IN (
                     'Salary','HOOPPPension','PensionSplitIn','PensionSplitOut','SelfEmployedFees',
                     'ReserveAddBack','ReserveDeducted','NonEligibleDividend','EligibleDividend',
                     'Rental','Interest','CapitalGain','OAS','CPP','Other')),
    Amount         decimal(18,2) NOT NULL,
    FromEntityID   int NULL REFERENCES ref.Entity(EntityID),
    SourceDoc      nvarchar(200) NOT NULL,
    LoadedOn       datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status         nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final'))
);
GO
IF OBJECT_ID('personal.RRSP') IS NULL
CREATE TABLE personal.RRSP (
    PersonID          int NOT NULL REFERENCES ref.Person(PersonID),
    TaxYear           smallint NOT NULL,
    RoomAtStart       decimal(18,2) NULL,
    PensionAdjustment decimal(18,2) NULL,
    Contributed       decimal(18,2) NULL,
    Deducted          decimal(18,2) NULL,
    CarriedForward    decimal(18,2) NULL,
    SourceDoc         nvarchar(200) NOT NULL,
    LoadedOn          datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status            nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final')),
    PRIMARY KEY (PersonID, TaxYear)
);
GO
IF OBJECT_ID('personal.TFSA') IS NULL
CREATE TABLE personal.TFSA (
    PersonID     int NOT NULL REFERENCES ref.Person(PersonID),
    TaxYear      smallint NOT NULL,
    RoomAtStart  decimal(18,2) NULL,
    Contributed  decimal(18,2) NULL,
    Withdrawn    decimal(18,2) NULL,
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (PersonID, TaxYear)
);
GO
IF OBJECT_ID('personal.Instalment') IS NULL
CREATE TABLE personal.Instalment (
    InstalmentID int IDENTITY PRIMARY KEY,
    PersonID     int NOT NULL REFERENCES ref.Person(PersonID),
    TaxYear      smallint NOT NULL,
    DueOrPaidOn  date NOT NULL,
    Amount       decimal(18,2) NOT NULL,
    Kind         nvarchar(10) NOT NULL CHECK (Kind IN ('Required','Paid')),
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
