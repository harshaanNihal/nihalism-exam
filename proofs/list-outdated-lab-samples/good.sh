set -e
node -e 'require("fs").writeFileSync("dispose.json", JSON.stringify(["LOG-001", "LOG-003", "LOG-004", "LOG-006", "LOG-007", "LOG-008", "LOG-010", "LOG-011", "LOG-018", "LOG-019", "LOG-021", "LOG-022", "LOG-034", "LOG-037", "LOG-039", "LOG-043", "LOG-045"], null, 2))'
