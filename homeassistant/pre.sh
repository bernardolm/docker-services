#!/bin/bash

# set -e

VERSIONED_CONFIG="$(pwd)/config"
IN_USE_CONFIG="$(realpath ../../../../docker/volumes/homeassistant/config)"

# ls $VERSIONED_CONFIG/*.yaml
# ls $IN_USE_CONFIG/*.yaml

if [ ! -d "$VERSIONED_CONFIG" ] || [ ! -d "$IN_USE_CONFIG" ]; then
	echo "Erro: Uma das pastas informadas não existe."
	return
fi

for file in $VERSIONED_CONFIG/*.yaml; do
	file=$(basename $file)
	# echo "> $file"

	LEFT="$VERSIONED_CONFIG/$file"
	RIGHT="$IN_USE_CONFIG/$file"

	# echo $LEFT and $RIGHT

	if [ ! -f "$RIGHT" ]; then
		echo "$file doesn't exist in $IN_USE_CONFIG, copying"
		cp $LEFT $RIGHT
	else
		result=$(diff --suppress-common-lines --side-by-side --expand-tabs --tabsize=2 --ignore-blank-lines --ignore-all-space "$LEFT" "$RIGHT")
		if [ ! -z "$result" ]; then
			echo -e "\n> $LEFT $RIGHT\n$result"
			exit 1
		fi
	fi
done
