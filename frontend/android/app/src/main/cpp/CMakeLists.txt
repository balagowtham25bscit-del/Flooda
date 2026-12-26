cmake_minimum_required(VERSION 3.16)
project(flooda_native LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Root backend directory: frontend/android/app/src/main/cpp -> ../../../../../../backend
get_filename_component(FLOODA_BACKEND_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../../../../../backend" ABSOLUTE)

add_library(sqlite3_bundled STATIC
    "${FLOODA_BACKEND_DIR}/third_party/sqlite/sqlite3.c"
)
target_include_directories(sqlite3_bundled PUBLIC
    "${FLOODA_BACKEND_DIR}/third_party/sqlite"
)
target_compile_definitions(sqlite3_bundled PRIVATE
    SQLITE_THREADSAFE=1
    SQLITE_ENABLE_FTS5=1
)

add_library(flooda_native SHARED
    "${FLOODA_BACKEND_DIR}/src/database.cpp"
    "${FLOODA_BACKEND_DIR}/src/flooda_ffi.cpp"
)

target_include_directories(flooda_native PRIVATE
    "${FLOODA_BACKEND_DIR}/include"
    "${FLOODA_BACKEND_DIR}/third_party"
    "${FLOODA_BACKEND_DIR}/third_party/sqlite"
)

target_link_libraries(flooda_native PRIVATE
    sqlite3_bundled
    log
)
