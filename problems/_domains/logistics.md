# Logistics: house style

**Tarnway Logistics**, a regional parcel and pallet carrier running vans out of a handful of
depots. Every logistics problem uses these tables and conventions; a problem declares only the
tables and columns it needs.

## Tables

| Table | Grain | Key columns |
|---|---|---|
| `depots` | one row per depot | `depot_id int PK`, `name text`, `city text` |
| `drivers` | one row per driver | `driver_id int PK`, `full_name text`, `hired_on date`, `home_depot_id int` |
| `runs` | one row per delivery run (one driver, one van, one depot, one day) | `run_id int PK`, `driver_id int`, `depot_id int`, `run_date date`, `stops int`, `distance_km numeric(6,1)` |
| `shipments` | one row per consignment | `shipment_id int PK`, `origin_depot_id int`, `service text`, `promised_date date`, `picked_up_at timestamp`, `delivered_at timestamp`, `parcels jsonb` (optional), `driver_id int` (optional) |
| `parcel_scans` | one row per scan of one parcel at one depot or hub | `scan_id int PK`, `parcel_id int`, `location_id int`, `scanned_at timestamp` |
| `trunk_links` | one row per scheduled one-way trunk (depot-to-depot lorry) link | `from_depot_id int`, `to_depot_id int`, `hours numeric(4,1)`; PK (`from_depot_id`, `to_depot_id`) |
| `loading_queue` | one row per parcel waiting at a depot's loading bay on one morning | `parcel_id int PK`, `depot_id int`, `queued_at timestamp`, `weight_kg numeric(5,2)` |

## Conventions

- Ids are positive integers: depots 1 to 8, drivers from 100, runs from 1, shipments from 50000.
- Depot names are examples, not a fixed list: 1 Northgate, 2 Harbourside, 3 Fenwick Road,
  4 Millbrook, 5 Castle Quay, 6 Ashby Cross, 7 Wrenfield, 8 Old Mill Lane are typical, but a
  problem can name its depots differently, and two depots can share a name (a renamed depot, a
  second site in one town). Identify a depot by `depot_id`, never by `name`.
- `shipments.service` (lower snake case): `standard`, `express`, `next_day`.
- A driver can do several runs on one day and runs from more than one depot over time.
- `promised_date` and `run_date` are calendar dates (`date`). Event times (`picked_up_at`,
  `delivered_at`) are `timestamp` (no time zone), read as UTC, between 2023 and 2025.
- `delivered_at` is NULL while a shipment is still in transit.
- Distances are in kilometres, 5.0 to 400.0. Names are invented; no real people or brands.
- Trunk network: `trunk_links` are **one-way**; a link from A to B says nothing about B to A
  (the return trunk, if any, is its own row, often with different hours). The network has loops.
  `hours` is the scheduled driving time, 0.5 to 12.0, always positive. Besides depots 1 to 8, the
  trunk network has sorting hubs 9 Kestrel Park, 10 Saltmarsh, 11 Brindle Gate, 12 Upper Fold;
  hubs appear only in `trunk_links` and as a scan's `location_id` in `parcel_scans` (never as a run's or shipment's depot).
- `shipments.parcels` (`jsonb`, only in problems that need it): an array with one small object
  per parcel, keys in snake case: `weight_kg` (JSON number, 0.1 to 30.0, at most two decimals;
  missing or `null` until the parcel is weighed) and `fragile` (JSON boolean; missing means not
  fragile). The array is `[]` when a booking is made before its parcels are scanned.
- `shipments.driver_id` (only in problems that need it): the driver who takes the shipment out for
  delivery, one driver per shipment, set when it is allocated. A shipment belongs to a month by its
  `promised_date`; on time means delivered on or before the promised date, at any time of day.
- `parcel_scans`: parcel ids from 700000; `location_id` is a depot (1 to 8) or a sorting hub (9 to
  12), so hubs do appear here. Scanners upload in batches and `scan_id` is given out on upload, so
  **`scan_id` is not in time order**. Two scans of one parcel can share a `scanned_at`.
- `loading_queue` (only in problems that need it): parcel ids from 700000, as in `parcel_scans`;
  `weight_kg` is always more than 0 (0.10 to 30.00 kg, at most two decimals). Parcels join the queue
  in batches off the sorting belt, so several can share a `queued_at`; loading order is
  `queued_at`, then `parcel_id`. Parcel ids are labels and say nothing about queue order. The
  first van out of each depot each morning is a small electric city van with a 150 kg load limit.

## Added 2026-12-10 (storage warehouses)

| Table | Grain | Key columns |
|---|---|---|
| `storage_nodes` | one row per place in a storage warehouse's layout tree | `node_id int PK`, `parent_id int`, `kind text`, `num int` |

- Tarnway rents out storage space in warehouses at some depots. `kind` (lower case) is
  `warehouse`, `zone`, `aisle`, `shelf` or `bin`; levels go in that order, but zones and shelves
  can be skipped (a small warehouse has no zones; floor bins sit straight in an aisle). Bins are
  always the bottom level. Some nodes are empty.
- `parent_id` is NULL only for warehouses. When a node is deleted its descendants can be left
  behind pointing at the missing id (orphans). No cycles. Node ids are labels and say nothing about
  depth.
- `num` is the node's number within its parent: warehouses 1 to 9, aisles and bins 1 to 99.
  A bin's location code is `WH1-Z2-A07-S3-B12`: prefixes `WH`, `Z`, `A`, `S`, `B`, with aisle and
  bin numbers written as two digits.

## Added 2026-12-10 (shipment status; central stores)

- `shipments.status` (`text`, only in problems that need it): the latest tracking status, lower
  snake case. The core values are `in_transit`, `held_at_depot`, `out_for_delivery` and
  `delivered`, but tracking adds statuses from time to time (`customs_hold`,
  `awaiting_collection`, …), so the list is open-ended. It is **NULL** until
  the first tracking scan for the shipment has been uploaded (scanners upload in batches, so a
  shipment picked up in the evening often has no status until the next morning). Only `delivered`
  closes a shipment.

| Table | Grain | Key columns |
|---|---|---|
| `stock_lots` | one delivery of one consumable into the central stores | `lot_id int PK`, `item_code text`, `received_at timestamp`, `quantity int`, `unit_cost numeric(8,2)` |
| `stock_dispatches` | one batch of one consumable sent out from the central stores to a depot | `dispatch_id int PK`, `item_code text`, `depot_id int`, `dispatched_at timestamp`, `quantity int` |

- Tarnway's **central stores** (at Millbrook) buy the consumables the depots use and send them
  out as needed. `item_code` is upper case with hyphens: `PAL-EUR` (wooden euro pallets),
  `WRAP-500` (rolls of 500 m stretch wrap), `TAPE-48` (packs of 48 mm tape), `BOX-M` (medium
  boxes), `TIE-300` (bags of cable ties), `LBL-ROLL` (rolls of address labels).
- Quantities are whole units, always more than 0. `unit_cost` is in pounds, 0.40 to 25.00, and
  changes from lot to lot with the supplier's prices.
- Lot ids start from 300 and dispatch ids from 900. Lots and dispatches are keyed in by hand,
  sometimes days later, so **ids are not in time order**. Two lots of one item can arrive at the
  same moment (one lorry, two invoices), and two dispatches can leave at the same moment.
- Stock never runs out: at every dispatch, the units of that item received so far cover all the
  units dispatched so far. Finance costs stock **first in, first out** (FIFO).

## Added 2026-12-22 (daily depot volumes)

| Table | Grain | Key columns |
|---|---|---|
| `depot_daily_volumes` | one row per depot per day it handled parcels | `depot_id int`, `volume_date date`, `parcels int` (PK `depot_id, volume_date`) |

- `parcels` is the number of parcels the depot handled that calendar day: always more than 0, never
  NULL, typically 50 to 3,000. A day the depot was closed has no row, so a depot can be missing for a
  day or for whole weeks. Two depots often have the same volume. It is the already-counted view of a
  depot's work: a problem uses it instead of counting `shipments` or `parcel_scans`, never both.
- Tarnway's operations week runs Monday to Sunday. Rows are stored in no particular order.
