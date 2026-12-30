/*
Purpose: which Starknet contracts announced a change to their own code, how often, and when they last did.
Tables:  starknet.events
Chart:   table
Limits:  finds only contracts that emit one of the four events listed below. A contract can upgrade without
         emitting any event, or under another name, so this is a lower bound.
         UpgradeInitiated is a plan to upgrade, not a finished one, so do not add the event types together.
         Reads the whole table. If it times out, add: AND block_date >= CURRENT_DATE - INTERVAL '90' DAY
Note:    an event is identified by a hash of its name (starknet_keccak), stored in keys. An earlier version
         looked for the plain text of the name there, which can never match. tests/ recomputes these hashes.
*/
WITH upgrade_events (selector, event_name) AS (
  VALUES
    (0x013ec4b052c14c9bb3e8f097ac0782774d2983a0ddf1cc098c92e4a5c2e41bb2, 'UpgradeInitiated'),
    (0x01d328d5c9731b2ed7a9b6575e29a1aa20824e789808874e48d1090f02d1fd43, 'ImplementationChanged'),
    (0x034bb683f971572e1b0f230f3dd40f3dbcee94e0b3e3261dd0a91229a1adc4b7, 'ImplementationReplaced'),
    (0x02db340e6c609371026731f47050d3976552c89b4fbb012941663841c59d1af3, 'Upgraded')
)
SELECT
  e.from_address AS contract_address,
  u.event_name,
  COUNT(*) AS event_count,
  MIN(e.block_time) AS first_seen,
  MAX(e.block_time) AS last_seen
FROM starknet.events AS e
JOIN upgrade_events AS u ON CONTAINS(e.keys, u.selector)
GROUP BY 1, 2
ORDER BY event_count DESC, last_seen DESC
