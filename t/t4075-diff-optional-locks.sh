#!/bin/sh

test_description='git diff refreshes the index only when optional locks are allowed'

. ./test-lib.sh

test_expect_success 'setup' '
	echo content >file &&
	git add file &&
	git commit -m initial
'

test_expect_success '--no-optional-locks prevents index refresh' '
	test-tool chmtime -10 file &&
	test_set_magic_mtime .git/index &&
	git --no-optional-locks diff >out &&
	test_must_be_empty out &&
	test_is_magic_mtime .git/index &&
	git diff >out &&
	test_must_be_empty out &&
	! test_is_magic_mtime .git/index
'

test_expect_success 'GIT_OPTIONAL_LOCKS=0 prevents index refresh' '
	test-tool chmtime -10 file &&
	test_set_magic_mtime .git/index &&
	GIT_OPTIONAL_LOCKS=0 git diff >out &&
	test_must_be_empty out &&
	test_is_magic_mtime .git/index
'

test_done
