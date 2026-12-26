#pragma once

#include "database.hpp"
#include <crow.h>
#include <crow/middlewares/cors.h>

namespace flooda {

using FloodaCrowApp = crow::App<crow::CORSHandler>;

/// Registers all FLOODA REST API endpoints on the Crow application.
void registerRoutes(FloodaCrowApp& app, Database& db);

}  // namespace flooda
