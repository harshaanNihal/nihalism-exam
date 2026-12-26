set -e
node -e 'require("fs").writeFileSync("covered.json", JSON.stringify(["CLM-002", "CLM-003", "CLM-008", "CLM-014", "CLM-016", "CLM-019", "CLM-024", "CLM-026", "CLM-027", "CLM-028", "CLM-029", "CLM-032", "CLM-033", "CLM-035", "CLM-036", "CLM-041", "CLM-042", "CLM-044", "CLM-047", "CLM-051"], null, 2))'
