set -e
node -e 'require("fs").writeFileSync("conflicts.json", JSON.stringify(["T-03", "T-07", "T-09", "T-13", "T-15", "T-18", "T-22", "T-24", "T-27", "T-28", "T-29", "T-30", "T-32", "T-36", "T-38", "T-39", "T-43", "T-49"], null, 2))'
