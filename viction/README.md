# Viction

Do new addresses on the Viction blockchain come back, or do they send one transaction and leave?

These queries look at network health, active and new addresses, weekly retention, transfer sizes and busy hours. They belong to the public [Viction dashboard on Dune](https://dune.com/ndii/viction-dashboard-on-dune).

| Query | What it answers | How to read it |
| --- | --- | --- |
| [01 daily](01-daily-network-health.sql) and [02 weekly network health](02-weekly-network-health.sql) | How many transactions were there, how much gas did they use and how many succeeded? | Rising transactions with a falling success rate can mean failing bots, not growth. |
| [03 daily](03-daily-active-addresses.sql) and [04 weekly active addresses](04-weekly-active-addresses.sql) | How many different addresses sent or received a transaction? | Compare with 01. Many transactions from few addresses points to automation. |
| [05 new addresses per week](05-new-addresses-per-week.sql) | How many addresses appeared for the first time? | A spike matters only if query 06 shows they came back. |
| [06 weekly retention](06-weekly-cohort-retention.sql) | Of the addresses that arrived in one week, what share came back in each later week? | Read along a row. Week 0 is always 100. A row that falls quickly means most did not return. |
| [07 transfer sizes](07-transaction-value-distribution.sql) | How large is a typical VIC transfer? | Trust the median (`p50_vic`) over the average, which one huge transfer can pull up. |
| [08 busiest addresses](08-top-10-active-addresses.sql) | Which ten addresses sent the most? | Expect services and bots at the top. |
| [09 hourly activity](09-hourly-activity.sql) | Was this hour busier than usual for that weekday and time? | 0% is normal. Times are UTC. |
| [10 chain comparison](10-chain-comparison.sql) | How does Viction's daily count compare with Ethereum, Starknet and Bitcoin? | Compare the direction of the lines, not their height. |

## Limits

- An address is not a person. One person can own many, and some are run by software.
- Only VIC, the chain's own coin, is counted as value. Token transfers are not.
- Receiving addresses include ordinary wallets as well as contracts.

No results are stored here. The numbers are on the dashboard, which may still run the older versions of these queries. See [what changed](../README.md#what-changed).
