set -e
node print_badges.mjs --status > /dev/null
node print_badges.mjs B-503 B-504 B-505
