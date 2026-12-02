#!/usr/bin/env bash

set -e
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <number>"
    echo "Example: $0 03"
    exit 1
fi

number="$1"

if [[ -e "$number" ]]; then
    echo "Error: directory '$number' already exists."
    exit 1
fi
cp -r _template "$number"

cat >> x2026.cabal <<EOF

executable $number
    import:           deps
    main-is:          solution.hs
    hs-source-dirs:   $number
    default-language: Haskell2010
EOF

cabal build "$number"

echo "Created day $number"
