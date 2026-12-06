-- plan: what-if scenarios. Results are written by a script, never typed in.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
IF SCHEMA_ID('plan') IS NULL EXEC('CREATE SCHEMA [plan]');
GO
IF OBJECT_ID('[plan].Scenario') IS NULL
CREATE TABLE [plan].Scenario (
    ScenarioID   int IDENTITY PRIMARY KEY,
    Name         nvarchar(80) NOT NULL UNIQUE,
    Description  nvarchar(1000) NULL,
    Status       nvarchar(20) NOT NULL DEFAULT 'Idea' CHECK (Status IN ('Idea','LoganReviewing','Chosen','Dropped')),
    CreatedOn    date NOT NULL DEFAULT CAST(SYSDATETIME() AS date)
);
GO
IF OBJECT_ID('[plan].Assumption') IS NULL
CREATE TABLE [plan].Assumption (
    ScenarioID   int NOT NULL REFERENCES [plan].Scenario(ScenarioID),
    Name         nvarchar(80) NOT NULL,              -- e.g. SaleDate, SalePrice, ThayRetireDate, ReturnPct
    TaxYear      smallint NOT NULL DEFAULT 0,        -- 0 = applies to all years
    ValueNum     decimal(18,4) NULL,
    ValueText    nvarchar(200) NULL,
    ValueDate    date NULL,
    DecidedBy    nvarchar(40) NULL,
    DecidedOn    date NULL,
    PRIMARY KEY (ScenarioID, Name, TaxYear)
);
GO
IF OBJECT_ID('[plan].PlannedPayout') IS NULL
CREATE TABLE [plan].PlannedPayout (
    PlannedPayoutID int IDENTITY PRIMARY KEY,
    ScenarioID   int NOT NULL REFERENCES [plan].Scenario(ScenarioID),
    EntityID     int NOT NULL REFERENCES ref.Entity(EntityID),
    PersonID     int NOT NULL REFERENCES ref.Person(PersonID),
    TaxYear      smallint NOT NULL,
    Amount       decimal(18,2) NOT NULL,
    PayoutType   nvarchar(20) NOT NULL CHECK (PayoutType IN ('Fee','Salary','Dividend','CapitalDividend','Loan','LoanRepayment'))
);
GO
IF OBJECT_ID('[plan].PlannedPersonal') IS NULL
CREATE TABLE [plan].PlannedPersonal (
    ScenarioID      int NOT NULL REFERENCES [plan].Scenario(ScenarioID),
    PersonID        int NOT NULL REFERENCES ref.Person(PersonID),
    TaxYear         smallint NOT NULL,
    RRSPContrib     decimal(18,2) NULL,
    RRSPDeduct      decimal(18,2) NULL,
    PensionSplitPct decimal(5,2) NULL,
    TFSAContrib     decimal(18,2) NULL,
    TakesOAS        bit NULL,
    TakesCPP        bit NULL,
    PRIMARY KEY (ScenarioID, PersonID, TaxYear)
);
GO
IF OBJECT_ID('[plan].ScenarioResult') IS NULL
CREATE TABLE [plan].ScenarioResult (
    ScenarioID    int NOT NULL REFERENCES [plan].Scenario(ScenarioID),
    TaxYear       smallint NOT NULL,
    PersonID      int NULL REFERENCES ref.Person(PersonID),
    EntityID      int NULL REFERENCES ref.Entity(EntityID),
    PersonalTax   decimal(18,2) NULL,
    CorporateTax  decimal(18,2) NULL,
    OASClawback   decimal(18,2) NULL,
    CashInCompany decimal(18,2) NULL,
    CashInHand    decimal(18,2) NULL,
    TOSIFlag      bit NULL,
    CalculatedOn  datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    CHECK ((PersonID IS NULL AND EntityID IS NOT NULL) OR (PersonID IS NOT NULL AND EntityID IS NULL))
);
GO
