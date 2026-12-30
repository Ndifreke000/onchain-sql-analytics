# Starknet activity

Is a busy day on Starknet real growth, or only a spike?

Starknet is a network that runs on top of Ethereum. These four queries belong to the public [Token Flow Analyzer dashboard on Dune](https://dune.com/ndii/token-flow-analyzer-monitoring-starknet-transfer-patterns). Despite that name, they measure network activity. None of them follows tokens between wallets or across bridges.

| Query | What it answers | How to read it |
| --- | --- | --- |
| [01 transactions per block](01-transactions-per-block.sql) | Are blocks getting fuller? | Compare each day with its three-day average. A one-day spike barely moves the average. Lasting growth does. |
| [02 daily address share](02-daily-address-share.sql) | Do a few accounts make most of the traffic? | A large `pct_of_day` for one account means the day's total says little about everyone else. |
| [03 most called functions](03-most-called-functions.sql) | What are contracts being asked to do? | Compare `busiest_day_calls` with `avg_daily_calls`. A big gap means one unusual day. |
| [04 contract upgrades](04-contract-upgrades.sql) | Which contracts announced a change to their code, and when? | Many upgrades are not bad in themselves. They show that someone can change the contract. |

## Limits

- Queries 01 to 03 cover 7 or 30 days, so they cannot show long trends.
- An account is not a person.
- Query 04 finds only contracts that announce upgrades with one of four event names. The real number is higher.

No results are stored here. The dashboard may still run the older versions, and three of the four older queries did not measure what their names said. See [what changed](../README.md#what-changed).
