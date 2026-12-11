#!/usr/bin/env bats

# Dynamic tests for the home directory deployment. A fake HOME receives every symlink the script
# creates, so the suite is offline, non-destructive, and repeatable without touching the real one.

bats_require_minimum_version 1.5.0

setup() {
	repo_dir="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
	fake_home="$(mktemp -d "${BATS_TMPDIR}/deploy-home.XXXXXXXXXX")"
}

teardown() {
	rm -rf "${fake_home}"
}

@test "a home without .config gets the directory created before the first symlink" {
	cd "${repo_dir}"

	# A fresh Dev Container home comes from `useradd -m` and has no `.config`, and `ln` does
	# not create parent directories, so the deployment used to die on its first config symlink.
	run env --unset=XDG_CONFIG_HOME HOME="${fake_home}" bash deploy.sh
	[ "$status" -eq 0 ]

	[ -d "${fake_home}/.config" ]
	[ -L "${fake_home}/.config/Brewfile" ]
	[ "$(readlink "${fake_home}/.config/Brewfile")" = "${repo_dir}/Brewfile" ]
	[ -L "${fake_home}/.profile" ]
}

@test "a custom XDG_CONFIG_HOME that does not exist yet is created too" {
	cd "${repo_dir}"

	run env XDG_CONFIG_HOME="${fake_home}/custom-config" HOME="${fake_home}" bash deploy.sh
	[ "$status" -eq 0 ]

	[ -L "${fake_home}/custom-config/Brewfile" ]
	[ "$(readlink "${fake_home}/custom-config/Brewfile")" = "${repo_dir}/Brewfile" ]
}
