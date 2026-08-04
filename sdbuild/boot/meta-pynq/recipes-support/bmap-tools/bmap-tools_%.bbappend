# Same problem as the lz4 bbappend: upstream renamed the default branch from
# "master" to "main", so the 2020.2 recipe's implicit branch=master no longer
# contains the pinned SRCREV and do_fetch fails with
# "Unable to find revision db7087b8... in branch master".
# The commit is reachable from "main" (and from release-3.0).
SRC_URI = "git://github.com/intel/${BPN};branch=main"
