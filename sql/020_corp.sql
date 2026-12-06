-- corp: company records. Hygiene and Management year-end figures come from qbl views, not these tables.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
IF SCHEMA_ID('corp') IS NULL EXEC('CREATE SCHEMA corp');
GO
IF OBJECT_ID('corp.BankTxn') IS NULL
CREATE TABLE corp.BankTxn (
    BankTxnID    bigint IDENTITY PRIMARY KEY,
    AccountID    int NOT NULL REFERENCES ref.Account(AccountID),
    TxnDate      date NOT NULL,
    Amount       decimal(18,2) NOT NULL,              -- + money in, - money out
    Description  nvarchar(400) NULL,
    CategoryID   int NULL REFERENCES ref.Category(CategoryID),
    HST          decimal(18,2) NULL,
    PaidToPersonID int NULL REFERENCES ref.Person(PersonID),
    FY           smallint NOT NULL,                   -- FY2026 = Sep 2025 - Aug 2026
    SourceDoc    nvarchar(200) NOT NULL,
    SourceRow    int NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status       nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final'))
);
GO
IF OBJECT_ID('corp.YearEndLine') IS NULL
CREATE TABLE corp.YearEndLine (
    YearEndLineID int IDENTITY PRIMARY KEY,
    EntityID     int NOT NULL REFERENCES ref.Entity(EntityID),
    FY           smallint NOT NULL,
    Line         nvarchar(60) NOT NULL,               -- Revenue, NetIncome, IncomeTax, Dividends, RetainedEarnings, DueToShareholders, RDTOH, CDA
    Amount       decimal(18,2) NOT NULL,
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status       nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final')),
    UNIQUE (EntityID, FY, Line)
);
GO
IF OBJECT_ID('corp.Payout') IS NULL
CREATE TABLE corp.Payout (
    PayoutID     int IDENTITY PRIMARY KEY,
    EntityID     int NOT NULL REFERENCES ref.Entity(EntityID),
    PersonID     int NOT NULL REFERENCES ref.Person(PersonID),
    PaidOn       date NOT NULL,
    Amount       decimal(18,2) NOT NULL,
    PayoutType   nvarchar(20) NOT NULL CHECK (PayoutType IN ('Fee','Salary','Dividend','CapitalDividend','Loan','LoanRepayment')),
    Slip         nvarchar(10) NULL CHECK (Slip IN ('T4','T4A','T5','None')),
    TaxYear      smallint NOT NULL,
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status       nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final'))
);
GO
IF OBJECT_ID('corp.CorpTax') IS NULL
CREATE TABLE corp.CorpTax (
    CorpTaxID    int IDENTITY PRIMARY KEY,
    EntityID     int NOT NULL REFERENCES ref.Entity(EntityID),
    FY           smallint NOT NULL,
    TxnDate      date NOT NULL,
    Amount       decimal(18,2) NOT NULL,
    TxnType      nvarchar(20) NOT NULL CHECK (TxnType IN ('Instalment','Assessed','Payment','Refund')),
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status       nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final'))
);
GO
IF OBJECT_ID('corp.SaleAsset') IS NULL
CREATE TABLE corp.SaleAsset (
    SaleAssetID  int IDENTITY PRIMARY KEY,
    EntityID     int NOT NULL REFERENCES ref.Entity(EntityID),
    Asset        nvarchar(40) NOT NULL CHECK (Asset IN ('Goodwill','Leaseholds','Equipment','Furniture','Other')),
    Cost         decimal(18,2) NULL,
    BookValue    decimal(18,2) NULL,
    TaxCost      decimal(18,2) NULL,                  -- if different from book (Logan)
    PriceAllocated decimal(18,2) NULL,
    SourceDoc    nvarchar(200) NOT NULL,
    LoadedOn     datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    Status       nvarchar(10) NOT NULL DEFAULT 'Draft' CHECK (Status IN ('Draft','Reviewed','Final'))
);
GO
