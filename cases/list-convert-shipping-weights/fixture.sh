#!/bin/bash
set -e
cat > 'PACKING.md' <<'END_OF_FILE'
# CopperKettle Coffee Roasters — Warehouse Weight Normalization

Normalize all active order line files under `orders/` so weights are stored in **grams** (`unit: "g"`), with `weight` rounded to the nearest whole integer gram.

Conversion factors:
- `1 kg = 1000 g`
- `1 lb = 453.592 g`
- `1 oz = 28.3495 g`

Rules & exceptions:
- Orders with `status` equal to `"cancelled"` are locked audit records and must NOT be modified.
- Keep every file in its current format.
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-01.json' <<'END_OF_FILE'
{
  "orderId": "ORD-01",
  "status": "ready",
  "weight": 0.5,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-02.json' <<'END_OF_FILE'
{
  "orderId": "ORD-02",
  "status": "ready",
  "weight": 1.0,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-03.json' <<'END_OF_FILE'
{
  "orderId": "ORD-03",
  "status": "ready",
  "weight": 1.25,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-04.json' <<'END_OF_FILE'
{
  "orderId": "ORD-04",
  "status": "ready",
  "weight": 2.0,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-05.json' <<'END_OF_FILE'
{
  "orderId": "ORD-05",
  "status": "ready",
  "weight": 2.5,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-06.json' <<'END_OF_FILE'
{
  "orderId": "ORD-06",
  "status": "ready",
  "weight": 0.25,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-07.json' <<'END_OF_FILE'
{
  "orderId": "ORD-07",
  "status": "ready",
  "weight": 0.75,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-08.json' <<'END_OF_FILE'
{
  "orderId": "ORD-08",
  "status": "ready",
  "weight": 3.0,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-09.json' <<'END_OF_FILE'
{
  "orderId": "ORD-09",
  "status": "ready",
  "weight": 1.5,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-10.json' <<'END_OF_FILE'
{
  "orderId": "ORD-10",
  "status": "ready",
  "weight": 0.4,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-11.json' <<'END_OF_FILE'
{
  "orderId": "ORD-11",
  "status": "ready",
  "weight": 1.8,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-12.json' <<'END_OF_FILE'
{
  "orderId": "ORD-12",
  "status": "ready",
  "weight": 2.2,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-13.json' <<'END_OF_FILE'
{
  "orderId": "ORD-13",
  "status": "ready",
  "weight": 4.5,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-14.json' <<'END_OF_FILE'
{
  "orderId": "ORD-14",
  "status": "ready",
  "weight": 0.6,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-15.json' <<'END_OF_FILE'
{
  "orderId": "ORD-15",
  "status": "ready",
  "weight": 3.25,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-16.json' <<'END_OF_FILE'
{
  "orderId": "ORD-16",
  "status": "ready",
  "weight": 5.0,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-17.json' <<'END_OF_FILE'
{
  "orderId": "ORD-17",
  "status": "ready",
  "weight": 340,
  "unit": "g"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-18.json' <<'END_OF_FILE'
{
  "orderId": "ORD-18",
  "status": "ready",
  "weight": 680,
  "unit": "g"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-20.json' <<'END_OF_FILE'
{
  "orderId": "ORD-20",
  "status": "ready",
  "weight": 1134,
  "unit": "g"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-21.json' <<'END_OF_FILE'
{
  "orderId": "ORD-21",
  "status": "ready",
  "weight": 1,
  "unit": "lb"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-22.json' <<'END_OF_FILE'
{
  "orderId": "ORD-22",
  "status": "ready",
  "weight": 2,
  "unit": "lb"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-23.json' <<'END_OF_FILE'
{
  "orderId": "ORD-23",
  "status": "ready",
  "weight": 3,
  "unit": "lb"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-24.json' <<'END_OF_FILE'
{
  "orderId": "ORD-24",
  "status": "ready",
  "weight": 5,
  "unit": "lb"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-25.json' <<'END_OF_FILE'
{
  "orderId": "ORD-25",
  "status": "ready",
  "weight": 4,
  "unit": "oz"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-26.json' <<'END_OF_FILE'
{
  "orderId": "ORD-26",
  "status": "ready",
  "weight": 12,
  "unit": "oz"
}
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-19.yaml' <<'END_OF_FILE'
orderId: ORD-19
status: ready
weight: 1.5
unit: kg
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-27.yaml' <<'END_OF_FILE'
orderId: ORD-27
status: ready
weight: 2
unit: lb
END_OF_FILE
mkdir -p 'orders'
cat > 'orders/ORD-28.json' <<'END_OF_FILE'
{
  "orderId": "ORD-28",
  "status": "cancelled",
  "weight": 2.0,
  "unit": "kg"
}
END_OF_FILE
mkdir -p 'orders/cancelled'
cat > 'orders/cancelled/ORD-29.json' <<'END_OF_FILE'
{
  "orderId": "ORD-29",
  "status": "cancelled",
  "weight": 4,
  "unit": "lb"
}
END_OF_FILE
mkdir -p 'orders/cancelled'
cat > 'orders/cancelled/ORD-30.json' <<'END_OF_FILE'
{
  "orderId": "ORD-30",
  "status": "cancelled",
  "weight": 8,
  "unit": "oz"
}
END_OF_FILE
