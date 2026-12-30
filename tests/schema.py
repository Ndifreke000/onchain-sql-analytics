"""Columns the queries use, with types, copied from the public Dune table docs (December 2026).

https://dune.com/docs/data-catalog. "value" on Viction and Ethereum is a whole number of wei.
Types are the DuckDB equivalents. Only columns used by a query, or by the made-up rows, are listed.
"""

EVM_TRANSACTIONS = {
    "block_time": "TIMESTAMP",
    "block_date": "DATE",
    "from": "BLOB",
    "to": "BLOB",
    "value": "HUGEINT",
    "gas_used": "BIGINT",
    "success": "BOOLEAN",
}

SCHEMA = {
    "viction": {"transactions": EVM_TRANSACTIONS},
    "ethereum": {"transactions": EVM_TRANSACTIONS},
    "bitcoin": {"transactions": {"block_time": "TIMESTAMP", "block_date": "DATE"}},
    "starknet": {
        "blocks": {"date": "DATE", "time": "TIMESTAMP", "number": "BIGINT", "tx_count": "INTEGER"},
        "transactions": {"block_time": "TIMESTAMP", "block_date": "DATE", "sender_address": "BLOB"},
        "calls": {
            "block_date": "DATE",
            "call_type": "VARCHAR",
            "entry_point_selector": "BLOB",
            "caller_address": "BLOB",
            "contract_address": "BLOB",
        },
        "events": {"block_time": "TIMESTAMP", "block_date": "DATE", "from_address": "BLOB", "keys": "BLOB[]"},
    },
    "dex_solana": {
        "trades": {
            "block_month": "DATE",
            "block_time": "TIMESTAMP",
            "block_slot": "BIGINT",
            "tx_index": "INTEGER",
            "outer_instruction_index": "INTEGER",
            "inner_instruction_index": "INTEGER",
            "project": "VARCHAR",
            "token_pair": "VARCHAR",
            "token_bought_mint_address": "VARCHAR",
            "token_sold_mint_address": "VARCHAR",
            "token_bought_amount": "DOUBLE",
            "token_sold_amount": "DOUBLE",
            "amount_usd": "DOUBLE",
            "trader_id": "VARCHAR",
            "tx_id": "VARCHAR",
        }
    },
}
