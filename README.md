# FamilyFinance

Planning database for family finances: people and companies, company records,
personal tax years, investments, and what-if plans.

This repository holds **schema and scripts only**. It must never contain data,
account numbers, SINs, statements, workbooks, connection strings or passwords.
Credentials live in `%USERPROFILE%\.familyfinance\.env`, outside the repo.

## Layout

| Path | What it is |
| --- | --- |
| `sql/010_ref.sql` | People, companies, share ownership, accounts (nicknames only), open issues |
| `sql/020_corp.sql` | Company bank lines (Ruku), year-end lines, payouts, corporate tax, sale assets |
| `sql/030_personal.sql` | One row per person per tax year: income lines, RRSP, TFSA, instalments |
| `sql/040_invest.sql` | Month-end balances (CAD/USD), mortgages, rental property years |
| `sql/050_plan.sql` | Scenarios, assumptions, planned payouts, results |
| `sql/060_qbl_views.sql` | Read-only views over QBAccounting (Hygiene, Management) |

Run the scripts in number order. Each is safe to re-run on an empty database
(objects are created only if missing).

## Rules

- Every money table carries `SourceDoc`, `LoadedOn` and `Status`
  (draft / reviewed / final) so each figure traces back to a document.
- Monarch Money is a cross-check only (`invest.BalanceSnapshot.Source = 'Monarch'`),
  never a tax figure.
- The `ff_app` login can only read four objects in QBAccounting; it cannot change it.
