# Dune SQL queries

SQL that answers questions about public blockchain activity, written for [Dune](https://dune.com). There are three sets, each with a public dashboard:

| Folder | Question | Dashboard |
| --- | --- | --- |
| [viction](viction) | Do new addresses on Viction come back? | [Viction](https://dune.com/ndii/viction-dashboard-on-dune) |
| [starknet](starknet) | Is a busy day on Starknet growth, or a spike? | [Token Flow Analyzer](https://dune.com/ndii/token-flow-analyzer-monitoring-starknet-transfer-patterns) |
| [trump](trump) | How did the TRUMP coin trade in its first week? | [TRUMP coin](https://dune.com/ndii/dollartrump-coin) |

Each folder has a README on what its queries answer, how to read them and what they cannot tell you. Each `.sql` file starts with its purpose, tables, chart and limits.

## Run a query

1. Sign in to Dune with a free account and open a new query.
2. Copy one `.sql` file into the editor and run it. Each file is one query and needs no settings.
3. Add the chart named at the top of the file.

Queries that read a whole table can be slow on a free account. Add a filter such as `block_date >= CURRENT_DATE - INTERVAL '90' DAY` if one times out. For the new address and retention queries, that also makes older addresses look new.

## What was tested

Tested on a computer, without Dune:

- every file is one statement and parses as Trino, the SQL that Dune uses
- every column exists in Dune's public table documentation, read in December 2026
- every query gives the expected answer on small made-up tables, after translation to DuckDB
- the Starknet function and event hashes match the names beside them

Not tested: **these versions have not been run on Dune.** Run time, cost, real results and small differences between Dune and DuckDB are unchecked. The two upgrade events in the first version, `UpgradeInitiated` and `ImplementationChanged`, may not be used by any contract.

To repeat the checks:

```bash
git clone https://github.com/Ndifreke000/Dune-SQL-Queries-Analysis-and-Interpretation.git
cd Dune-SQL-Queries-Analysis-and-Interpretation
python3 -m venv .venv && . .venv/bin/activate
pip install -r tests/requirements.txt
python -m unittest discover -s tests -v
```

## What changed

In December 2026 the files were renamed and the SQL corrected. The public dashboards are separate and may still run the older versions, so their numbers can differ from what these files return.

**viction** (was `victon`)

| New file | Old file | What was corrected |
| --- | --- | --- |
| 01, 02 | `1. HIGH-LEVEL NETWORK HEALTH METRICS` | Two queries in one file, now split. Unfinished days and weeks are left out. |
| 03, 04 | `2. USER ACTIVITY METRICS` | Split. "Active contracts" also counted wallets, so it is now "receiving addresses". |
| 05 | `3. NEW USER ACQUISITION -- New Addresses per Week (Bar Chart)` | The unfinished week is left out. |
| 06 | `4. USER RETENTION -- Weekly Cohort Retention (Heat Map)` | Simpler, with cohort size and weeks since the first one added. |
| 07 | `5. Transaction Value Distribution Analysis` | Size bands were compared with wei, a tiny unit, so nearly every transfer looked huge. Now in VIC. |
| 08 | `6. -- Top 10 Most Active Addresses (Table)` | Value is in VIC and skips failed transactions. |
| 09 | `7. HOURLY ACTIVITY PATTERNS -- Hourly Transaction Distribution (Heat Map)` | Sunday had no name. |
| 10 | `1. -- Comparative Trend Analysis: Daily Tx Count & Average Price` | Viction was missing, and "average price" was the average amount sent. |

**starknet** (was `Token Flow Analyzer: Monitoring StarkNet Transfer Patterns`)

| New file | Old file | What was corrected |
| --- | --- | --- |
| 01 | `Average Transactions Per Block - Weekly Analysis` | The first days shown had no full three-day average, and today was unfinished. |
| 02 | `Daily Active Address Contribution Analysis` | It counted messages sent to Ethereum. Now it counts transactions by sender. |
| 03 | `Top Function Call Analysis: StarkNet Monthly Insights` | It grouped by type of call, not by function, and counted returning callers once per day. |
| 04 | `Tracking Token Transfers and Contract Upgrades` | It searched for event names as text and could never find one. It never tracked transfers. |

**trump** (was `Trump`)

| New file | Old file | What was corrected |
| --- | --- | --- |
| 01 | `-- 1. Initial Trading Analysis and Price Discovery` | The saved file used columns that do not exist on Dune, so it could not run as written. |
| 02 | `-- 2. Early Holder Analysis and Distribution` | It ignored sales and called buyers "holders". |
| 03 | `-- 3. Launch Momentum Analysis` | Sellers were counted as buyers, and sales got a wrong price. |
| 04 | `-- 4. Liquidity Pool Analysis` | It measured volume, not liquidity, and left out sales. |
| 05 | `-- 5. Price Impact Analysis` | Purchases got a wrong price, and trades from all exchanges were mixed. |

All five read the wrong chain, matched any token with "trump" in its name, and looked at the latest days, not the launch. They now use the official coin's Solana address and its first week.

The first write-ups are in [docs/history](docs/history).
