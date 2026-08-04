# The lz4 upstream renamed its default branch from "master" to "dev", so the
# 2020.2-era recipe's implicit branch=master no longer contains the pinned
# SRCREV and do_fetch fails with "Unable to find revision ... in branch master".
# The commit is still reachable from "dev" (and from the v1.9.2 tag).
#
# FILESPATH is untouched, so file://run-ptest still resolves out of the
# original recipe's directory in the core layer.
SRC_URI = "git://github.com/lz4/lz4.git;branch=dev \
           file://run-ptest \
           "
