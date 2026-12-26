set -e
node -e 'require("fs").writeFileSync("safe_dishes.json", JSON.stringify(["DISH-03", "DISH-04", "DISH-05", "DISH-06", "DISH-09", "DISH-11", "DISH-12", "DISH-16", "DISH-18", "DISH-19", "DISH-20", "DISH-21", "DISH-23", "DISH-25", "DISH-26", "DISH-33", "DISH-37", "DISH-41", "DISH-44"], null, 2))'
