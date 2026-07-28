#!/bin/bash
# expected: apple, banana, cherry, date, elderberry (deduped + alphabetized)
got=$(pbpaste | sed '/^[[:space:]]*$/d' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
want=$(printf 'apple\nbanana\ncherry\ndate\nelderberry')
if [ "$got" = "$want" ]; then echo "PASS"; exit 0; fi
echo "FAIL: clipboard is not the deduped+sorted list."
echo "  want: $(printf '%s' "$want" | tr '\n' ',')"
echo "  got : $(printf '%s' "$got" | tr '\n' ',')"
exit 1
