#!/bin/bash
set -e
cat > 'README.md' <<'END_OF_FILE'
# Meadowvale Provisions — Sales Tax Update

We are updating our standard regional sales tax from **6.5%** to **7.2%** across `catalog/`.

Exception:
- Anything with `"exempt": true` is a staple zero-rated grocery item and stays at zero.
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-01.json' <<'END_OF_FILE'
{
  "sku": "CHZ-01",
  "name": "Aged Cheddar Wheel",
  "price": 28.5,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-02.json' <<'END_OF_FILE'
{
  "sku": "CHZ-02",
  "name": "Smoked Gouda Wedge",
  "price": 14.0,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-03.json' <<'END_OF_FILE'
{
  "sku": "CHZ-03",
  "name": "Herb Butter Roll",
  "price": 7.25,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-04.json' <<'END_OF_FILE'
{
  "sku": "CHZ-04",
  "name": "Sea Salt Crackers",
  "price": 5.5,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-05.json' <<'END_OF_FILE'
{
  "sku": "CHZ-05",
  "name": "Pickled Walnut Jar",
  "price": 11.0,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-06.json' <<'END_OF_FILE'
{
  "sku": "CHZ-06",
  "name": "Fig Mustard",
  "price": 8.75,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-07.json' <<'END_OF_FILE'
{
  "sku": "CHZ-07",
  "name": "Rosemary Flatbread",
  "price": 6.2,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-08.json' <<'END_OF_FILE'
{
  "sku": "CHZ-08",
  "name": "Spiced Honey Comb",
  "price": 16.0,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-09.json' <<'END_OF_FILE'
{
  "sku": "CHZ-09",
  "name": "Apple Cider Jelly",
  "price": 7.9,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-10.json' <<'END_OF_FILE'
{
  "sku": "CHZ-10",
  "name": "Garlic Olive Tapenade",
  "price": 9.4,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-11.json' <<'END_OF_FILE'
{
  "sku": "CHZ-11",
  "name": "Red Pepper Relish",
  "price": 6.8,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-12.json' <<'END_OF_FILE'
{
  "sku": "CHZ-12",
  "name": "Cranberry Chutney",
  "price": 8.1,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-13.json' <<'END_OF_FILE'
{
  "sku": "CHZ-13",
  "name": "Toasted Sesame Crisp",
  "price": 5.95,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-14.json' <<'END_OF_FILE'
{
  "sku": "CHZ-14",
  "name": "Caramelized Onion Jam",
  "price": 9.2,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-15.json' <<'END_OF_FILE'
{
  "sku": "CHZ-15",
  "name": "Sharp Provolone",
  "price": 13.5,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/chz-16.json' <<'END_OF_FILE'
{
  "sku": "CHZ-16",
  "name": "Alpine Gruyere",
  "price": 19.75,
  "exempt": false,
  "taxRate": 0.065
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/aged-gouda.yaml' <<'END_OF_FILE'
sku: CHZ-17
name: Reserve Aged Gouda
price: 24.0
exempt: false
tax_pct: 6.5
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/goat-brie.yaml' <<'END_OF_FILE'
sku: CHZ-18
name: Ash-Ripened Goat Brie
price: 18.5
exempt: false
tax_pct: 6.5
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/truffle-butter.yaml' <<'END_OF_FILE'
sku: CHZ-19
name: Black Truffle Butter
price: 15.0
exempt: false
tax_pct: 6.5
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/stp-01.json' <<'END_OF_FILE'
{
  "sku": "STP-01",
  "name": "Whole Unsalted Milk",
  "price": 4.2,
  "exempt": true,
  "taxRate": 0.0
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/stp-02.json' <<'END_OF_FILE'
{
  "sku": "STP-02",
  "name": "Stoneground Flour",
  "price": 5.1,
  "exempt": true,
  "taxRate": 0.0
}
END_OF_FILE
mkdir -p 'catalog/items'
cat > 'catalog/items/stp-03.json' <<'END_OF_FILE'
{
  "sku": "STP-03",
  "name": "Rolled Breakfast Oats",
  "price": 4.6,
  "exempt": true,
  "taxRate": 0.0
}
END_OF_FILE
mkdir -p 'catalog/partners'
cat > 'catalog/partners/north-valley.json' <<'END_OF_FILE'
{
  "partnerId": "PRT-01",
  "name": "North Valley Grocers",
  "taxBps": 650
}
END_OF_FILE
mkdir -p 'catalog/partners'
cat > 'catalog/partners/harbor-co-op.json' <<'END_OF_FILE'
{
  "partnerId": "PRT-02",
  "name": "Harbor Food Co-op",
  "taxBps": 650
}
END_OF_FILE
