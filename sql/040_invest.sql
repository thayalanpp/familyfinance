-- invest: what the family owns and owes.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
IF SCHEMA_ID('invest') IS NULL EXEC('CREATE SCHEMA invest');
GO
IF OBJECT_ID('invest.BalanceSnapshot') IS NULL
CREATE TABLE invest.BalanceSnapshot (
    SnapshotID   bigint IDENTITY PRIMARY KEY,
    AccountID    int NOT NULL REFERENCES ref.Account(AccountID),
    AsOf         date NOT NULL,                       -- month-end
    Balance      decimal(18,2) NOT NULL,              -- in the account's own currency
    BookValue    decimal(18,2) NULL,
    Currency     char(3) NOT NULL DEFAULT 'CAD',
    FxToCAD      decimal(12,6) NOT NULL DEFAULT 1,
    BalanceCAD   AS CAST(Balance * FxToCAD AS decimal(18,2)) PERSISTED,
    Source       nvarchar(10) NOT NULL CHECK (Source IN ('Statement','Monarch','Manual')),
    SourceDoc    nvarchar(200) NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (AccountID, AsOf, Source)
);
GO
IF OBJECT_ID('invest.Mortgage') IS NULL
CREATE TABLE invest.Mortgage (
    MortgageRowID    int IDENTITY PRIMARY KEY,
    AccountID        int NOT NULL REFERENCES ref.Account(AccountID),
    PropertyID       int NOT NULL REFERENCES ref.Property(PropertyID),
    AsOf             date NOT NULL,
    Balance          decimal(18,2) NOT NULL,
    RatePct          decimal(6,3) NOT NULL,
    Payment          decimal(18,2) NOT NULL,
    Frequency        nvarchar(12) NOT NULL DEFAULT 'BiWeekly',
    MaturityDate     date NOT NULL,
    BalanceAtMaturity decimal(18,2) NULL,
    PrepaymentRoom   decimal(18,2) NULL,
    SourceDoc        nvarchar(200) NOT NULL,
    LoadedOn         datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (AccountID, AsOf)
);
GO
IF OBJECT_ID('invest.PropertyYear') IS NULL
CREATE TABLE invest.PropertyYear (
    PropertyID   int NOT NULL REFERENCES ref.Property(PropertyID),
    TaxYear      smallint NOT NULL,
    Rent         decimal(18,2) NULL,
    Expenses     decimal(18,2) NULL,
    Interest     decimal(18,2) NULL,
    NetIncome    AS (ISNULL(Rent,0) - ISNULL(Expenses,0) - ISNULL(Interest,0)),
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    PRIMARY KEY (PropertyID, TaxYear)
);
GO
IF OBJECT_ID('invest.Holding') IS NULL
CREATE TABLE invest.Holding (
    HoldingID    bigint IDENTITY PRIMARY KEY,
    AccountID    int NOT NULL REFERENCES ref.Account(AccountID),
    AsOf         date NOT NULL,
    Security     nvarchar(120) NOT NULL,
    Units        decimal(18,4) NULL,
    MarketValue  decimal(18,2) NULL,
    BookValue    decimal(18,2) NULL,
    Currency     char(3) NOT NULL DEFAULT 'CAD',
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
