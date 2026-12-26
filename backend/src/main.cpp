#include "database.hpp"
#include "routes.hpp"

#include <cstdlib>
#include <iostream>
#include <string>

int main(int argc, char* argv[]) {
    bool checkOnly = false;
    int port = 8080;
    std::string dbPath = "flooda.db";

    if (const char* envPort = std::getenv("FLOODA_PORT")) {
        port = std::atoi(envPort);
    }
    if (const char* envDb = std::getenv("FLOODA_DB_PATH")) {
        dbPath = envDb;
    }

    for (int i = 1; i < argc; ++i) {
        const std::string arg = argv[i];
        if (arg == "--check") {
            checkOnly = true;
            dbPath = ":memory:";
        } else if (arg == "--port" && i + 1 < argc) {
            port = std::atoi(argv[++i]);
        } else if (arg == "--db" && i + 1 < argc) {
            dbPath = argv[++i];
        }
    }

    flooda::Database db(dbPath);
    std::string errorMessage;
    if (!db.initSchemaAndSeed(errorMessage)) {
        std::cerr << "Database initialization failed: " << errorMessage
                  << std::endl;
        return 1;
    }

    std::cout << "FLOODA Backend Server (v0.2.0)" << std::endl;
    std::cout << "SQLite version: " << db.sqliteVersion() << std::endl;
    std::cout << "Database: " << dbPath << std::endl;

    if (checkOnly) {
        std::cout << "SQLite schema & seed check: OK" << std::endl;
        return 0;
    }

    flooda::FloodaCrowApp app;
    auto& cors = app.get_middleware<crow::CORSHandler>();
    cors.global()
        .headers("Content-Type", "Authorization")
        .methods("GET"_method, "POST"_method, "PATCH"_method, "OPTIONS"_method);

    flooda::registerRoutes(app, db);

    std::cout << "Listening on http://0.0.0.0:" << port << std::endl;
    app.port(static_cast<uint16_t>(port)).multithreaded().run();
    return 0;
}
