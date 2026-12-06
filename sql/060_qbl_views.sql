-- qbl: read-only views over QBAccounting for Hygiene (CompanyID 2, code 'hyg') and Management (3, 'mgmt').
-- ff_app has SELECT on qb.AccountBalances, qb.vw_LedgerStd, qb.Companies, qb.ChartOfAccounts only.
-- Signs follow QuickBooks: debits +, credits -. FY = fiscal year ending Aug 31 of FiscalYearEnd.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
IF SCHEMA_ID('qbl') IS NULL EXEC('CREATE SCHEMA qbl');
GO
CREATE OR ALTER VIEW qbl.Entity AS
SELECT c.CompanyID, c.CompanyCode, c.LegalName, c.FiscalYearStartMonth
FROM QBAccounting.qb.Companies c
WHERE c.CompanyID IN (2, 3);
GO
-- Year-end balance per account (FY2026 is not final until year-end entries are booked in QBAccounting).
CREATE OR ALTER VIEW qbl.YearEndBalance AS
SELECT b.CompanyID, c.CompanyCode, b.FiscalYearEnd AS FY,
       a.AccountNumber, a.AccountName, a.AccountType,
       b.OpeningBalance, b.ClosingBalance, b.SourceFile, b.LoadedAt
FROM QBAccounting.qb.AccountBalances b
JOIN QBAccounting.qb.ChartOfAccounts a ON a.ChartAccountID = b.ChartAccountID
JOIN QBAccounting.qb.Companies c       ON c.CompanyID = b.CompanyID
WHERE b.CompanyID IN (2, 3);
GO
-- Ledger lines with the QB account number split out of QualifiedAccount ('HYG-2810 · 2810 · Name').
CREATE OR ALTER VIEW qbl.Ledger AS
SELECT c.CompanyID, l.CompanyCode, l.TxnDate,
       CASE WHEN MONTH(l.TxnDate) >= c.FiscalYearStartMonth THEN YEAR(l.TxnDate) + 1 ELSE YEAR(l.TxnDate) END AS FY,
       l.TxnType, l.RefNum, l.Name, l.Memo, l.Amount, l.QualifiedAccount,
       LTRIM(RTRIM(SUBSTRING(l.QualifiedAccount,
             CHARINDEX(N' · ', l.QualifiedAccount) + 3,
             -- guarded length: SQL Server may evaluate this on rows outside the filter, so never go negative
             CASE WHEN CHARINDEX(N' · ', l.QualifiedAccount, CHARINDEX(N' · ', l.QualifiedAccount) + 3)
                       > CHARINDEX(N' · ', l.QualifiedAccount) + 3
                  THEN CHARINDEX(N' · ', l.QualifiedAccount, CHARINDEX(N' · ', l.QualifiedAccount) + 3)
                       - CHARINDEX(N' · ', l.QualifiedAccount) - 3
                  ELSE 0 END))) AS QBAccountNumber,
       l.LineID, l.JournalEntryID
FROM QBAccounting.qb.vw_LedgerStd l
JOIN QBAccounting.qb.Companies c ON c.CompanyCode = l.CompanyCode
WHERE c.CompanyID IN (2, 3)
  AND CHARINDEX(N' · ', l.QualifiedAccount) > 0;
GO
-- Shareholder accounts: 2810 Thay, 2820 old partner, 2830 Shyamala (+ = shareholder owes company).
CREATE OR ALTER VIEW qbl.ShareholderLedger AS
SELECT * FROM qbl.Ledger WHERE QBAccountNumber IN (N'2810', N'2820', N'2830');
GO
CREATE OR ALTER VIEW qbl.Dividends AS
SELECT * FROM qbl.Ledger WHERE QBAccountNumber = N'30200';
GO
-- Fees to Shyamala from Hygiene (5620; FY2025 also used 63600 Lab Fees).
CREATE OR ALTER VIEW qbl.FeesToShyamala AS
SELECT *, YEAR(TxnDate) AS CalendarYear
FROM qbl.Ledger
WHERE CompanyID = 2 AND QBAccountNumber IN (N'5620', N'63600');
GO
