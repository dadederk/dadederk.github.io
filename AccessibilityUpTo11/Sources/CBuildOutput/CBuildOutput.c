// Foundation has no portable atomic exchange for non-empty directories.
// Keep just the Darwin and Linux filesystem calls behind a Swift-importable API.
#ifdef __linux__
#define _GNU_SOURCE
#endif
#include "CBuildOutput.h"
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>

int install_site_directory(const char *staging, const char *destination) {
    // First build, or an empty output directory.
    if (rename(staging, destination) == 0) return 0;
    if (errno != EEXIST && errno != ENOTEMPTY) return errno;

    // On success the previous site is now at the staging path.
#ifdef __APPLE__
    return renamex_np(staging, destination, RENAME_SWAP) == 0 ? 0 : errno;
#else
    return renameat2(AT_FDCWD, staging, AT_FDCWD, destination, RENAME_EXCHANGE) == 0 ? 0 : errno;
#endif
}
