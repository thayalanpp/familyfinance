-- ref: who and what. No account numbers or SINs anywhere.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
IF SCHEMA_ID('ref') IS NULL EXEC('CREATE SCHEMA ref');
GO
IF OBJECT_ID('ref.Person') IS NULL
CREATE TABLE ref.Person (
    PersonID      int IDENTITY PRIMARY KEY,
    ShortName     nvarchar(40)  NOT NULL UNIQUE,      -- 'Thay', 'Shyamala'
    BirthMonth    date          NOT NULL,             -- first of birth month
    Turns65Month  AS DATEADD(year, 65, BirthMonth) PERSISTED,
    CppStartPlan  date NULL,
    OasStartPlan  date NULL,
    Notes         nvarchar(400) NULL
);
GO
IF OBJECT_ID('ref.Entity') IS NULL
CREATE TABLE ref.Entity (
    EntityID      int IDENTITY PRIMARY KEY,
    ShortName     nvarchar(40)  NOT NULL UNIQUE,      -- 'Hygiene', 'Management', 'Ruku'
    LegalName     nvarchar(200) NOT NULL,
    YearEndMonth  tinyint       NOT NULL DEFAULT 8,   -- 8 = Aug 31
    Activity      nvarchar(20)  NOT NULL DEFAULT 'Active'
                  CHECK (Activity IN ('Active','HoldingOnly','Amalgamated','WoundUp','Counterparty')),
    QBCompanyID   int NULL,                           -- QBAccounting qb.Companies id (Dental 1, Hygiene 2, Mgmt 3)
    Notes         nvarchar(400) NULL
);
GO
IF OBJECT_ID('ref.ShareClass') IS NULL
CREATE TABLE ref.ShareClass (
    ShareClassID  int IDENTITY PRIMARY KEY,
    EntityID      int NOT NULL REFERENCES ref.Entity(EntityID),
    ClassName     nvarchar(40) NOT NULL,              -- 'Common', 'Class A', 'Preferred'
    Voting        bit NOT NULL,
    DividendRule  nvarchar(200) NULL,
    UNIQUE (EntityID, ClassName)
);
GO
IF OBJECT_ID('ref.Shareholding') IS NULL
CREATE TABLE ref.Shareholding (
    ShareholdingID int IDENTITY PRIMARY KEY,
    ShareClassID   int NOT NULL REFERENCES ref.ShareClass(ShareClassID),
    PersonID       int NOT NULL REFERENCES ref.Person(PersonID),
    Shares         decimal(18,4) NOT NULL,
    FromDate       date NOT NULL,
    ToDate         date NULL,
    SourceDoc      nvarchar(200) NULL
);
GO
IF OBJECT_ID('ref.Account') IS NULL
CREATE TABLE ref.Account (
    AccountID        int IDENTITY PRIMARY KEY,
    Nickname         nvarchar(80) NOT NULL UNIQUE,    -- never the account number
    Institution      nvarchar(80) NOT NULL,
    OwnerPersonID    int NULL REFERENCES ref.Person(PersonID),
    OwnerEntityID    int NULL REFERENCES ref.Entity(EntityID),
    Kind             nvarchar(30) NOT NULL
                     CHECK (Kind IN ('Bank','Investment','RRSP','SpousalRRSP','TFSA','Mortgage','CreditCard','LineOfCredit','Property','Other')),
    Currency         char(3) NOT NULL DEFAULT 'CAD',
    ContributorPersonID int NULL REFERENCES ref.Person(PersonID),  -- spousal RRSP: who contributed
    LastSpousalContribYear smallint NULL,
    MonarchAccountID nvarchar(60) NULL,
    OpenedOn         date NULL,
    ClosedOn         date NULL,
    CHECK ((OwnerPersonID IS NULL AND OwnerEntityID IS NOT NULL) OR (OwnerPersonID IS NOT NULL AND OwnerEntityID IS NULL))
);
GO
IF OBJECT_ID('ref.Property') IS NULL
CREATE TABLE ref.Property (
    PropertyID        int IDENTITY PRIMARY KEY,
    Nickname          nvarchar(80) NOT NULL UNIQUE,   -- e.g. 'Home', 'Condo Bay'
    UseType           nvarchar(10) NOT NULL CHECK (UseType IN ('Home','Rental')),
    ThayPct           decimal(5,2) NOT NULL DEFAULT 50,
    ShyamalaPct       decimal(5,2) NOT NULL DEFAULT 50,
    Cost              decimal(18,2) NULL,
    MortgageAccountID int NULL REFERENCES ref.Account(AccountID),
    SourceDoc         nvarchar(200) NULL
);
GO
IF OBJECT_ID('ref.Category') IS NULL
CREATE TABLE ref.Category (
    CategoryID    int IDENTITY PRIMARY KEY,
    Name          nvarchar(80) NOT NULL UNIQUE,
    StatementLine nvarchar(80) NOT NULL              -- line on the accountant's statements
);
GO
IF OBJECT_ID('ref.Issue') IS NULL
CREATE TABLE ref.Issue (
    IssueID      int IDENTITY PRIMARY KEY,
    EntityID     int NULL REFERENCES ref.Entity(EntityID),
    PersonID     int NULL REFERENCES ref.Person(PersonID),
    Title        nvarchar(200) NOT NULL,
    Amount       decimal(18,2) NULL,
    Detail       nvarchar(2000) NULL,
    Owner        nvarchar(20) NOT NULL CHECK (Owner IN ('Logan','Lawyer','Thay','QB')),
    Status       nvarchar(20) NOT NULL DEFAULT 'Open' CHECK (Status IN ('Open','Answered','Closed')),
    Decision     nvarchar(2000) NULL,
    DecidedOn    date NULL,
    CreatedOn    date NOT NULL DEFAULT CAST(SYSDATETIME() AS date)
);
GO
