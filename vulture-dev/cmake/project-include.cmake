# Loaded after every project() call (CMAKE_PROJECT_INCLUDE). ov_msckf's tests
# link Threads::Threads without finding it; a native build gets the target as
# a side effect of another package, a cross build does not.
find_package(Threads REQUIRED)
