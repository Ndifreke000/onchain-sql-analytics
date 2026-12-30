"""Check the queries without a Dune account. Run from the repo root: python -m unittest discover -s tests -v

1. Each file holds one statement, parses as Dune SQL, and uses only columns that Dune documents.
2. Each query is translated to DuckDB and run on small made-up tables with a known answer.
3. The Starknet hashes in the SQL are recomputed from the names beside them.

This checks the logic. It is not a run on Dune and says nothing about real chain activity.
"""

import re
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path

import duckdb
import sqlglot
from Crypto.Hash import keccak
from sqlglot import exp
from sqlglot.optimizer.qualify import qualify

from schema import SCHEMA

ROOT = Path(__file__).resolve().parent.parent
FILES = sorted(p for d in ("viction", "starknet", "trump") for p in (ROOT / d).glob("*.sql"))
TRUMP = "6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN"
VIC = 10**18

# Midnight UTC today. Made-up rows are placed relative to this, as the queries use "today".
TODAY = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0, tzinfo=None)
MONDAY = TODAY - timedelta(days=TODAY.weekday())


def selector(name):
    """starknet_keccak: the lowest 250 bits of keccak-256."""
    digest = keccak.new(digest_bits=256, data=name.encode()).digest()
    return (int.from_bytes(digest, "big") & (2**250 - 1)).to_bytes(32, "big")


def run(path, tables):
    """Load made-up rows, translate the query and return its rows as dictionaries."""
    con = duckdb.connect()
    con.execute("SET TimeZone = 'UTC'")
    for schema, members in SCHEMA.items():
        con.execute(f"CREATE SCHEMA {schema}")
        for table, columns in members.items():
            spec = ", ".join(f'"{c}" {t}' for c, t in columns.items())
            con.execute(f"CREATE TABLE {schema}.{table} ({spec})")
    for table, rows in tables.items():
        for row in rows:
            names = ", ".join(f'"{c}"' for c in row)
            marks = ", ".join("?" for _ in row)
            con.execute(f"INSERT INTO {table} ({names}) VALUES ({marks})", list(row.values()))
    sql = sqlglot.transpile((ROOT / path).read_text(), read="dune", write="duckdb")[0]
    cursor = con.execute(sql)
    names = [c[0] for c in cursor.description]
    return [dict(zip(names, r)) for r in cursor.fetchall()]


def tx(when, sender="a", to="z", value=0, gas=21000, ok=True):
    return {"block_time": when, "block_date": when.date(), "from": sender.encode(), "to": to.encode(),
            "value": value, "gas_used": gas, "success": ok}


class Files(unittest.TestCase):
    def test_each_file(self):
        self.assertEqual(len(FILES), 19)
        for path in FILES:
            with self.subTest(path.name):
                text = path.read_text()
                self.assertRegex(path.name, r"^\d\d-[a-z0-9-]+\.sql$")
                for label in ("Purpose:", "Tables:", "Chart:", "Limits:"):
                    self.assertIn(label, text)
                self.assertEqual(len([s for s in sqlglot.parse(text, read="trino") if s]), 1)
                tree = sqlglot.parse_one(text, read="dune")
                qualify(tree.copy(), schema=SCHEMA, dialect="dune", validate_qualify_columns=True)
                used = {f"{t.db}.{t.name}" for t in tree.find_all(exp.Table) if t.db}
                listed = re.search(r"Tables:\s*(.+)", text).group(1)
                self.assertEqual(used, {t.strip() for t in listed.split(",")})

    def test_starknet_hashes(self):
        # Known value from the Starknet ERC-20 Transfer event.
        self.assertEqual(selector("Transfer").hex(),
                         "0099cd8bde557814842a3121e8ddfd433a539b8c9f14bf31ebf108d12e6196e9")
        pairs = [p for f in FILES for p in re.findall(r"\(0x([0-9a-f]+), '(\w+)'\)", f.read_text())]
        self.assertEqual(len(pairs), 14)
        for found, name in pairs:
            self.assertEqual(found, selector(name).hex(), name)


class Viction(unittest.TestCase):
    T = "viction.transactions"
    day = TODAY - timedelta(days=1)
    w0, w1, w2 = (MONDAY - timedelta(weeks=n) for n in (3, 2, 1))

    def test_daily_and_weekly_health(self):
        rows = {self.T: [tx(self.w2, gas=10), tx(self.w2, gas=20), tx(self.w2, gas=30, ok=False),
                         tx(self.w2 + timedelta(days=1), gas=40), tx(TODAY)]}
        out = run("viction/01-daily-network-health.sql", rows)
        first = [r for r in out if r["day"] == self.w2.date()][0]
        self.assertEqual((first["daily_transactions"], first["avg_gas_per_tx"]), (3, 20))
        self.assertAlmostEqual(first["success_rate_pct"], 200 / 3)
        self.assertNotIn(TODAY.date(), [r["day"] for r in out])
        out = run("viction/02-weekly-network-health.sql", rows)
        self.assertEqual([(r["weekly_transactions"], r["success_rate_pct"]) for r in out], [(4, 75)])

    def test_active_addresses(self):
        rows = {self.T: [tx(self.w2, "a", "x"), tx(self.w2, "a", "y"), tx(self.w2 + timedelta(days=1), "a", "x"),
                         tx(self.w2 + timedelta(days=1), "b", "x")]}
        out = run("viction/03-daily-active-addresses.sql", rows)
        self.assertEqual([(r["daily_active_addresses"], r["receiving_addresses"]) for r in out], [(2, 1), (1, 2)])
        out = run("viction/04-weekly-active-addresses.sql", rows)
        self.assertEqual([(r["weekly_active_addresses"], r["receiving_addresses"]) for r in out], [(2, 2)])

    def test_new_addresses_and_retention(self):
        # Four start in week 0. a returns in weeks 1 and 2, b only in week 2. e starts in week 1.
        rows = {self.T: [tx(self.w0, s) for s in "abcd"] + [tx(self.w0, "a"), tx(self.w1, "a"), tx(self.w1, "a"),
                tx(self.w1, "e"), tx(self.w2, "a"), tx(self.w2, "b"), tx(MONDAY, "c")]}
        out = run("viction/05-new-addresses-per-week.sql", rows)
        self.assertEqual([r["new_addresses"] for r in out], [1, 4])
        out = run("viction/06-weekly-cohort-retention.sql", rows)
        self.assertEqual([(r["weeks_since_first"], r["cohort_size"], r["retained_users"], r["retention_rate"])
                          for r in out], [(0, 1, 1, 100), (0, 4, 4, 100), (1, 4, 1, 25), (2, 4, 2, 50)])

    def test_value_bands(self):
        values = [VIC // 2, 5 * VIC, 50 * VIC, 500 * VIC, 5000 * VIC]
        rows = {self.T: [tx(self.day, value=v) for v in values] + [tx(self.day), tx(self.day, value=VIC, ok=False)]}
        (r,) = run("viction/07-transaction-value-distribution.sql", rows)
        self.assertEqual((r["num_transactions"], r["max_vic"], r["total_vic"]), (5, 5000, 5555.5))
        self.assertEqual([v for k, v in r.items() if k.endswith("_vic_pct")], [20] * 5)
        self.assertAlmostEqual(r["p50_vic"], 50)

    def test_top_addresses(self):
        rows = {self.T: [tx(self.day, "a", value=VIC), tx(self.day, "a", value=VIC, ok=False), tx(self.w0, "a"),
                         tx(self.day, "b")]}
        out = run("viction/08-top-10-active-addresses.sql", rows)
        self.assertEqual([tuple(r.values()) for r in out], [(b"a", 3, 2, 1), (b"b", 1, 1, 0)])

    def test_hourly(self):
        sunday = MONDAY - timedelta(days=1) + timedelta(hours=14)
        rows = {self.T: [tx(sunday)] * 3 + [tx(sunday - timedelta(days=7))]}
        out = run("viction/09-hourly-activity.sql", rows)
        self.assertEqual([(r["day_name"], r["hour_of_day"], r["transaction_count"], r["percentage_deviation"])
                          for r in out], [("Sunday", 14, 3, 50), ("Sunday", 14, 1, -50)])

    def test_chain_comparison(self):
        other = {"block_time": self.day, "block_date": self.day.date()}
        rows = {self.T: [tx(self.day, value=2 * VIC), tx(self.day)], "ethereum.transactions": [tx(self.day, value=VIC)],
                "starknet.transactions": [other], "bitcoin.transactions": [other]}
        out = run("viction/10-chain-comparison.sql", rows)
        self.assertEqual([(r["chain"], r["tx_count"], r["avg_native_value"]) for r in out],
                         [("Bitcoin", 1, None), ("Ethereum", 1, 1), ("Starknet", 1, None), ("Viction", 2, 1)])


class Starknet(unittest.TestCase):
    def test_blocks(self):
        # 10, 20 ... 100 transactions per block over ten days, and an unfinished today.
        rows = [{"date": (TODAY - timedelta(days=10 - n)).date(), "tx_count": 10 * (n + 1)} for n in range(11)]
        out = run("starknet/01-transactions-per-block.sql", {"starknet.blocks": rows})
        self.assertEqual(len(out), 7)
        self.assertEqual((out[0]["avg_transactions"], out[0]["three_day_moving_avg"], out[0]["daily_change_pct"]),
                         (100, 90, 11.11))
        self.assertEqual((out[-1]["avg_transactions"], out[-1]["three_day_moving_avg"], out[-1]["daily_change_pct"]),
                         (40, 30, 33.33))

    def test_address_share(self):
        day = (TODAY - timedelta(days=1)).date()
        rows = [{"block_date": day, "sender_address": s} for s in [b"a"] * 3 + [b"b", None]]
        out = run("starknet/02-daily-address-share.sql", {"starknet.transactions": rows})
        self.assertEqual([(r["address"], r["daily_transactions"], r["pct_of_day"]) for r in out],
                         [(b"a", 3, 75), (b"b", 1, 25)])
        many = [{"block_date": day, "sender_address": bytes([n])} for n in range(15)]
        self.assertEqual(len(run("starknet/02-daily-address-share.sql", {"starknet.transactions": many})), 10)

    def test_functions(self):
        def call(days, name, caller, kind="CALL"):
            return {"block_date": (TODAY - timedelta(days=days)).date(), "call_type": kind, "caller_address": caller,
                    "contract_address": b"c", "entry_point_selector": selector(name)}
        # The same caller on two days must count once. A library call must not count.
        rows = [call(1, "transfer", b"a"), call(1, "transfer", b"a"), call(2, "transfer", b"a"),
                call(1, "made_up", b"b"), call(1, "transfer", b"x", "LIBRARY_CALL"), call(31, "transfer", b"y")]
        out = run("starknet/03-most-called-functions.sql", {"starknet.calls": rows})
        self.assertEqual([(r["function_name"], r["total_calls"], r["pct_of_all_calls"], r["avg_daily_calls"],
                           r["busiest_day_calls"], r["quietest_active_day_calls"], r["active_days"],
                           r["unique_callers"]) for r in out],
                         [("transfer", 3, 75, 0.1, 2, 1, 2, 1), ("unknown", 1, 25, 0.03, 1, 1, 1, 1)])

    def test_upgrades(self):
        def event(n, name, *more):
            return {"block_time": datetime(2025, 1, n), "from_address": b"c", "keys": [selector(name), *more]}
        rows = [event(1, "Upgraded"), event(3, "Upgraded", b"extra"), event(2, "Transfer"), event(2, "UpgradeInitiated")]
        out = run("starknet/04-contract-upgrades.sql", {"starknet.events": rows})
        self.assertEqual([(r["event_name"], r["event_count"], r["first_seen"].day, r["last_seen"].day) for r in out],
                         [("Upgraded", 2, 1, 3), ("UpgradeInitiated", 1, 2, 2)])


class Trump(unittest.TestCase):
    start = datetime(2025, 1, 18, 5)

    def trade(self, minute, trader, trump, usd, buy=True, mint=TRUMP, **more):
        ours, other = ("bought", "sold") if buy else ("sold", "bought")
        # The other side is a very different amount, so dividing by the wrong side gives a wrong price.
        return {"block_month": self.start.replace(day=1).date(), "block_time": self.start + timedelta(minutes=minute),
                "block_slot": minute, "tx_index": 0, "outer_instruction_index": 0, "inner_instruction_index": 0,
                "project": "p", "token_pair": "TRUMP-USDC", "trader_id": trader, "tx_id": f"{minute}{trader}",
                f"token_{ours}_mint_address": mint, f"token_{other}_mint_address": "usdc",
                f"token_{ours}_amount": trump, f"token_{other}_amount": 12345.0, "amount_usd": usd, **more}

    def rows(self):
        return {"dex_solana.trades": [
            self.trade(0, "a", 10, 100), self.trade(0, "b", 30, 300), self.trade(1, "a", 10, 120, buy=False),
            self.trade(60, "a", 100, 2000), self.trade(2, "c", 5, 9999, mint="copycat"),
            self.trade(60 * 24 * 8, "a", 1, 50)]}

    def test_hourly_price(self):
        out = run("trump/01-hourly-price-and-volume.sql", self.rows())
        self.assertEqual([(r["transactions"], r["volume_usd"], r["avg_price_usd"]) for r in out],
                         [(3, 520, 10.4), (1, 2000, 20)])
        self.assertAlmostEqual(out[1]["price_change_pct"], (20 / 10.4 - 1) * 100)

    def test_early_buyers(self):
        out = run("trump/02-early-buyers.sql", self.rows())
        self.assertEqual([(r["trader_id"], r["trump_bought"], r["trump_sold"], r["net_trump"], r["usd_spent"])
                          for r in out], [("a", 110, 10, 100, 2100), ("b", 30, 0, 30, 300)])

    def test_by_minute(self):
        out = run("trump/03-first-day-by-minute.sql", self.rows())
        self.assertEqual([(r["transactions"], r["unique_buyers"], r["unique_sellers"], r["avg_price_usd"])
                          for r in out], [(2, 2, 0, 10), (1, 0, 1, 12), (1, 1, 0, 20)])

    def test_by_exchange(self):
        out = run("trump/04-volume-by-exchange.sql", self.rows())
        self.assertEqual([(r["volume_usd"], r["trades_over_1000_usd"]) for r in out], [(2000, 1), (520, 0)])

    def test_price_change(self):
        rows = [self.trade(0, "a", 10, 100), self.trade(1, "a", 10, 120, buy=False), self.trade(2, "a", 0.1, 5),
                self.trade(3, "a", 10, 90), self.trade(4, "b", 10, 500, project="other")]
        (r,) = run("trump/05-price-change-between-trades.sql", {"dex_solana.trades": rows})
        self.assertEqual(r["trades_compared"], 2)
        self.assertAlmostEqual(r["avg_change_pct"], (20 + 25) / 2)


if __name__ == "__main__":
    unittest.main()
