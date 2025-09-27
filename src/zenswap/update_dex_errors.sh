#!/bin/bash

FILE="/Polyglot.fi/src/zenswap/main.mo"
cp "$FILE" "${FILE}.bak"
sed -i 's/#err("\([^"]*\) integration pending[^"]*")/#err("\1 quote failed: " # Error.message(error))/g' "$FILE"
diff "${FILE}.bak" "$FILE" | head -30
