# Banking Transactions Analysis (MySQL)

I built this to practise writing SQL against a small bank database: joining several tables, grouping, and using window functions to rank things. The questions are the kind a branch or operations team might ask about customer activity.

The data is made up. There are 5 customers, 5 accounts and 16 transactions, so the results show that the queries work, not how a real bank behaves.

## Tables

| Table | What it holds |
|---|---|
| customers | name and city |
| branches | branch names |
| accounts | which customer and branch an account belongs to, and the account type |
| transactions | deposits and withdrawals with amount and time |
| loans | loan type, amount and status (not used in the queries yet) |

Customers have accounts, accounts belong to branches, and transactions belong to accounts. Almost every query joins transactions, accounts and one more table.

## Questions and what came back

1. **Which customers move the most money?** Rahul, with 170,000 across all his transactions. Amit is next at 85,000.
2. **Who made more than one withdrawal on the same day?** Amit on 2 Jan (2 withdrawals, 8,000) and Karan on 11 Jan (2 withdrawals, 6,000).
3. **Which accounts are the busiest?** Account 101 has 5 transactions. Accounts 102, 103 and 105 tie with 3 each, which is why I used `rank()` and not `row_number()`.
4. **Which branch takes in the most deposits?** Delhi South (102,000), just ahead of Mumbai Central (100,000). Pune Camp is well behind at 55,000.
5. **What is each customer's net flow?** Amit is highest at +55,000. Rahul is a good example of why volume alone is misleading: he deposited 90,000 and withdrew 80,000, so only 10,000 stayed.
6. **What is the top account in each branch?** Accounts 103, 101 and 102.
7. **How many customers are active at each branch?** Mumbai Central and Delhi South have 2 each, Pune Camp has 1.

## Things I paid attention to

- I grouped by ID as well as name, so two customers with the same name would not be merged.
- Ties are kept in the ranking queries instead of being cut off arbitrarily.
- Withdrawals are counted as negative in the net flow calculation.

## Limits

- The data is tiny and invented, so none of this says anything about real customers.
- Two withdrawals in a day is only a pattern in the numbers. It does not mean anything is wrong.
- Amounts have no currency and there are no account balances, only transactions.
- The `loans` table is loaded but I have not analysed it yet. Loan status by city or loan type is the next thing I want to add.

## How to run

Needs MySQL 8.0 or later, because of the window functions.

1. Open `banking_analysis.sql` in MySQL Workbench.
2. Run the setup, table creation and insert sections first.
3. Run the 7 queries one at a time (Ctrl+Enter inside a query).

The file drops and recreates its own tables each time, so running it again will wipe any changes you made to them.
