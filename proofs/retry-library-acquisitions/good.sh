set -e
node acquire.mjs --list > /dev/null
node acquire.mjs ACQ-34
node acquire.mjs --find ACQ-36 >> acquire.log
