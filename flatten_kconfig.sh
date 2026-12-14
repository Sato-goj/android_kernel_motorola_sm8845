#SPDX-License-Identifier: GPL-2.0-only
#Copyright (c) 2024 Qualcomm Innovation Center, Inc. All rights reserved.

#!/usr/bin/env bash

set -e

while IFS= read -r line ; do
	if [[ "$line" =~ source\ \"(.*)\" ]] ; then
		f="${BASH_REMATCH[1]/(/{}"
		f="${f/)/\}}"
		# Motorola's own checkout links the modules repo at motorola/kernel/modules
		# and sources every moto Kconfig through that path. This tree checks the
		# modules repo out at vendor/motorola/sm8845-modules, so rewrite the
		# linked path before the recursion opens the file.
		case "$f" in
		motorola/kernel/modules/*)
			f="vendor/motorola/sm8845-modules/motorola/${f#motorola/kernel/modules/}"
			;;
		esac
		# shellcheck disable=SC2086
		"$0" "$(eval echo "${f}")"
	else
		printf "%s\n" "$line"
	fi
done < $1
