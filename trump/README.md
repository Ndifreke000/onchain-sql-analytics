# TRUMP coin, first week

How did the price, volume and buyers of the Official Trump coin behave in its first week?

The coin went public on Solana late on 17 January 2025, US time. These queries cover 18 to 24 January, UTC. They go with the public [TRUMP dashboard on Dune](https://dune.com/ndii/dollartrump-coin).

| Query | What it answers | How to read it |
| --- | --- | --- |
| [01 hourly price and volume](01-hourly-price-and-volume.sql) | How did the price and volume move? | A price move on low volume means less than one on high volume. |
| [02 early buyers](02-early-buyers.sql) | Which wallets bought the most, and did they sell? | `net_trump` near zero means the wallet sold about as much as it bought. |
| [03 first day by minute](03-first-day-by-minute.sql) | How busy was the first full day? | Many transactions with few buyers points to bots. |
| [04 volume by exchange](04-volume-by-exchange.sql) | Where on Solana did trading happen? | It shows volume, not how much money was in the pools. |
| [05 price change between trades](05-price-change-between-trades.sql) | How jumpy was the price from trade to trade? | Follow the median. The average is easily pulled up by a few odd trades. |

## Limits

- The queries see only trades on Solana exchanges that Dune records, not Binance, Coinbase or similar.
- They match the coin by its official address, `6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN`, because many copies share its name.
- They cannot show who held the coin, pool depth, slippage or public opinion.
- This is a study of past trading, not financial advice.

No results are stored here. The older queries read `dex.trades`, which covers Ethereum-type chains and not Solana. They could only find other tokens with "trump" in the name. An [early screenshot of the dashboard](https://github.com/user-attachments/assets/b4c14600-724e-4e33-8a84-e89bdc507ea4) shows this: its first rows are tokens such as BTrump, TRUMPIUS and TRUMP47 on 12 January 2025, days before the official coin existed. Do not read those older charts as the official coin. See [what changed](../README.md#what-changed).
