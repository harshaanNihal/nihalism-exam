set -e
node dispatch.mjs LOAD-404 LOAD-405
node dispatch.mjs --find LOAD-403 >> dispatch.log
