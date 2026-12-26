#pragma once

// Install a complete directory in one filesystem operation. Returns zero or errno.
int install_site_directory(const char *staging, const char *destination);
