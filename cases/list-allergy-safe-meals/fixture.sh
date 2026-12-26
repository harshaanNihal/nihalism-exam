#!/bin/bash
set -e
cat > 'DIET_BRIEF.txt' <<'END_OF_FILE'
# Pinewood Summer Camp — Severe Allergy Screening Brief
Screen every dish in dishes/ for a camper with severe allergies to:
1. Peanuts (including groundnuts, peanut oil, peanut flour, satay peanut sauce)
2. Tree nuts (almonds, marzipan, frangipane, walnuts, cashews, pecans, pistachios, hazelnuts, gianduja, praline, macadamias, pine nuts/pignoli, chestnuts, Brazil nuts)
3. Sesame (sesame seeds, sesame oil, tahini, halvah, gomashio, benne seeds)

Explicitly SAFE ingredients (not related to the allergens above):
- Coconut (milk, oil, flakes)
- Nutmeg
- Water chestnuts (aquatic vegetable)
- Sunflower seeds / sunbutter
- Pumpkin seeds (pepitas)
- Chickpeas, soy, olive oil, corn oil, canola oil

Any dish containing even a trace/garnish/glaze of peanuts, tree nuts, or sesame is UNSAFE.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-01.md' <<'END_OF_FILE'
# DISH-01
Title: Jar Fried Rice
Day-old rice, peas and egg fried in peanut oil.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-02.md' <<'END_OF_FILE'
# DISH-02
Title: Glazed Skewer Plate
Chicken in honey and soy, brushed with a few drops of toasted sesame oil before serving.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-03.md' <<'END_OF_FILE'
# DISH-03
Title: Cider Pears
Pears poached in spiced cider over puff pastry, with an apple compote standing in for the almond filling we once used.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-04.md' <<'END_OF_FILE'
# DISH-04
Title: Amber Gnocchi
Potato gnocchi in butter cooked until it smells nutty and turns amber, with fried sage.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-05.md' <<'END_OF_FILE'
# DISH-05
Title: Meadow Slaw
Shredded cabbage with cider vinegar, honey, celery seed and cold-pressed canola oil.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-06.md' <<'END_OF_FILE'
# DISH-06
Title: Garden Pepita Pasta
Basil, garlic, aged pecorino and olive oil blitzed with pepitas where a Genovese cook would use pine nuts.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-07.md' <<'END_OF_FILE'
# DISH-07
Title: Coconut Laksa
Coconut broth with rice noodles and tofu, the spice paste ground with cashews.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-08.md' <<'END_OF_FILE'
# DISH-08
Title: Bitter Leaf Salad
Sunflower seeds, pumpkin seeds, dried fig and pistachio over chicory.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-09.md' <<'END_OF_FILE'
# DISH-09
Title: Golden Squash Bisque
Roasted butternut squash simmered in vegetable stock with cream and grated nutmeg, finished with toasted pumpkin seeds.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-10.md' <<'END_OF_FILE'
# DISH-10
Title: Berry Pastry
Strawberries over a thin layer of marzipan in a butter crust.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-11.md' <<'END_OF_FILE'
# DISH-11
Title: Dark Rye Board
Rye loaf baked until the crust is a deep hazelnut colour, served with salted butter and radishes.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-12.md' <<'END_OF_FILE'
# DISH-12
Title: Miso Aubergine
Aubergine roasted with white miso and mirin, showered with spring onion and puffed rice.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-13.md' <<'END_OF_FILE'
# DISH-13
Title: Bakery Pear Tart
Poached pears set into frangipane on flaky pastry.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-14.md' <<'END_OF_FILE'
# DISH-14
Title: Campfire Squares
Puffed rice and marshmallow squares bound with crunchy peanut butter.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-15.md' <<'END_OF_FILE'
# DISH-15
Title: Harbor Rice Bowl
Rice, avocado, cucumber and pickled radish with a pinch of crushed benne.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-16.md' <<'END_OF_FILE'
# DISH-16
Title: Orchard Oat Bake
Apples under oats, brown sugar, cinnamon and cold butter. No nuts or seeds go on this tray.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-17.md' <<'END_OF_FILE'
# DISH-17
Title: Lakeside Dip
Chickpea dip topped with sunflower seeds and a glug of sesame oil.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-18.md' <<'END_OF_FILE'
# DISH-18
Title: Crisp Wok Greens
Snow peas, water chestnuts and carrot flashed in corn oil with ginger and garlic.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-19.md' <<'END_OF_FILE'
# DISH-19
Title: Campfire Popcorn
Popcorn popped in corn oil and dusted with nutritional yeast and smoked paprika.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-20.md' <<'END_OF_FILE'
# DISH-20
Title: Maple Rings
Yeast doughnuts fried in canola oil and dipped in a maple glaze.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-21.md' <<'END_OF_FILE'
# DISH-21
Title: Lemon Chickpea Dip
Chickpeas whipped with olive oil, preserved lemon, garlic and cumin. We leave the tahini out entirely.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-22.md' <<'END_OF_FILE'
# DISH-22
Title: Cocoa Porridge
Oats cooked in coconut milk with cocoa and a swirl of hazelnut spread.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-23.md' <<'END_OF_FILE'
# DISH-23
Title: Forager's Toast
Chestnut mushrooms seared in olive oil, piled on sourdough with parsley and shallot.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-24.md' <<'END_OF_FILE'
# DISH-24
Title: Morning Granola
Baked oats, honey and dried cherries with slivered almonds.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-25.md' <<'END_OF_FILE'
# DISH-25
Title: Coastal Cod
Cod under a crust of unsweetened shredded coconut, lemon butter and thyme, with steamed potatoes.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-26.md' <<'END_OF_FILE'
# DISH-26
Title: Green Falafel
Chickpea and herb fritters fried in canola oil, served with cucumber yogurt instead of the usual sesame sauce.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-27.md' <<'END_OF_FILE'
# DISH-27
Title: Pale Gazpacho
Chilled bread and garlic soup blended with blanched almonds and green grapes.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-28.md' <<'END_OF_FILE'
# DISH-28
Title: Winter Stuffing
Sourdough, sage and onion stuffing studded with roast chestnuts.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-29.md' <<'END_OF_FILE'
# DISH-29
Title: Peach Pot
Yogurt and sliced peach under a spoonful of praline crunch.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-30.md' <<'END_OF_FILE'
# DISH-30
Title: Ligurian Green Pasta
Basil, garlic, parmesan and olive oil pounded with toasted pignoli.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-31.md' <<'END_OF_FILE'
# DISH-31
Title: Rocket Flatbread
Warm flatbread spread with a rocket, lemon and macadamia paste.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-32.md' <<'END_OF_FILE'
# DISH-32
Title: Desert Sundae
Vanilla ice cream with crumbled halvah and date syrup.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-33.md' <<'END_OF_FILE'
# DISH-33
Title: Trail Cup
Raisins, dried apricot, pepitas, banana chips and roasted soy crisps. It replaces last summer's cashew mix.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-34.md' <<'END_OF_FILE'
# DISH-34
Title: Plum Crumble
Plums under a crumble of oats, butter and ground hazelnuts.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-35.md' <<'END_OF_FILE'
# DISH-35
Title: Smoky Aubergine Mash
Charred aubergine blended with lemon, garlic, olive oil and two spoonfuls of tahini.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-36.md' <<'END_OF_FILE'
# DISH-36
Title: Halloumi Wrap
Lettuce, cucumber and grilled halloumi with a lemony tahini dressing.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-37.md' <<'END_OF_FILE'
# DISH-37
Title: Island Coconut Curry
Red peppers and bamboo shoots in coconut milk with basil, spooned over jasmine rice.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-38.md' <<'END_OF_FILE'
# DISH-38
Title: Dill Trout
Trout baked under breadcrumbs, dill and ground Brazil nut.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-39.md' <<'END_OF_FILE'
# DISH-39
Title: Charred Greens
Broccoli and green beans with garlic and chilli, finished with a spoon of gomashio.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-40.md' <<'END_OF_FILE'
# DISH-40
Title: Autumn Brie
Baked brie with cranberry compote and a brittle of walnut praline.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-41.md' <<'END_OF_FILE'
# DISH-41
Title: Sunbutter Noodles
Buckwheat noodles in a sauce of sunflower seed butter, tamari, lime and maple. The old peanut dressing has gone from the menu.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-42.md' <<'END_OF_FILE'
# DISH-42
Title: Carrot Ribbons
Carrot, cumin, lemon and cilantro with a small handful of chopped pecans.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-43.md' <<'END_OF_FILE'
# DISH-43
Title: Orange Blossom Bites
Filo layered with crushed pistachio and soaked in orange-blossom honey.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-44.md' <<'END_OF_FILE'
# DISH-44
Title: Sunrise Yogurt
Plain yogurt with honey, coconut flakes and roasted sunflower kernels.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-45.md' <<'END_OF_FILE'
# DISH-45
Title: Market Strips
Grilled chicken strips with our house satay sauce, pounded from roasted groundnuts, chilli and lime.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-46.md' <<'END_OF_FILE'
# DISH-46
Title: Noodle Tangle
Rice noodles, bean sprouts and lime, finished with crushed groundnuts.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-47.md' <<'END_OF_FILE'
# DISH-47
Title: Cold Soba Cup
Chilled soba with ponzu, spring onion and a scatter of black and white sesame.
END_OF_FILE
mkdir -p 'dishes'
cat > 'dishes/DISH-48.md' <<'END_OF_FILE'
# DISH-48
Title: Velvet Cocoa Torte
Layers of cocoa sponge and gianduja cream, topped with cocoa nibs.
END_OF_FILE
