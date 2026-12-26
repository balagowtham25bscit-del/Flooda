cmake_minimum_required(VERSION 3.16)
project(flooda_backend VERSION 0.2.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

include(FetchContent)

find_package(SQLite3 REQUIRED)
find_package(Threads REQUIRED)
find_package(nlohmann_json QUIET)

# Fetch Crow (header-only C++ web framework)
set(CROW_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(CROW_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(CROW_INSTALL OFF CACHE BOOL "" FORCE)

FetchContent_Declare(
    Crow
    GIT_REPOSITORY https://github.com/CrowCpp/Crow.git
    GIT_TAG v1.3.5
    GIT_SHALLOW TRUE
)
FetchContent_MakeAvailable(Crow)

add_executable(flooda_server
    src/main.cpp
    src/database.cpp
    src/routes.cpp
)

target_include_directories(flooda_server
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/include
)

target_link_libraries(flooda_server
    PRIVATE
        Crow::Crow
        SQLite3::SQLite3
        Threads::Threads
)

if(TARGET nlohmann_json::nlohmann_json)
    target_link_libraries(flooda_server PRIVATE nlohmann_json::nlohmann_json)
endif()

if(WIN32)
    target_compile_definitions(flooda_server PRIVATE _WIN32_WINNT=0x0601)
    target_link_libraries(flooda_server PRIVATE ws2_32 mswsock)
endif()
