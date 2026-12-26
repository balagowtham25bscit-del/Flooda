#include "routes.hpp"

#include <nlohmann/json.hpp>
#include <optional>
#include <string>

namespace flooda {

namespace {

crow::response jsonResponse(int statusCode, const nlohmann::json& body) {
    crow::response res(statusCode, body.dump());
    res.set_header("Content-Type", "application/json");
    return res;
}

crow::response errorResponse(int statusCode, const std::string& message) {
    return jsonResponse(statusCode, {{"error", message}});
}

std::optional<std::string> queryParam(
    const crow::request& req,
    const char* key) {
    const char* val = req.url_params.get(key);
    if (!val || std::string(val).empty()) {
        return std::nullopt;
    }
    return std::string(val);
}

bool queryBool(const crow::request& req, const char* key) {
    const auto val = queryParam(req, key);
    return val.has_value() && (*val == "true" || *val == "1");
}

}  // namespace

void registerRoutes(FloodaCrowApp& app, Database& db) {
    CROW_ROUTE(app, "/api/health")
        .methods(crow::HTTPMethod::GET)([&db]() {
            return jsonResponse(200, {
                {"status", "ok"},
                {"service", "flooda_server"},
                {"version", "0.2.0"},
                {"sqlite_version", db.sqliteVersion()},
            });
        });

    // Alerts
    CROW_ROUTE(app, "/api/alerts")
        .methods(crow::HTTPMethod::GET)([&db](const crow::request& req) {
            const auto severity = queryParam(req, "severity");
            return jsonResponse(200, {{"alerts", db.getAlerts(severity)}});
        });

    CROW_ROUTE(app, "/api/alerts")
        .methods(crow::HTTPMethod::POST)([&db](const crow::request& req) {
            try {
                const auto body = nlohmann::json::parse(req.body);
                if (!body.contains("title") || !body.contains("zone") ||
                    !body.contains("description")) {
                    return errorResponse(
                        400, "Missing required fields: title, zone, description");
                }
                return jsonResponse(201, db.createAlert(body));
            } catch (const std::exception& e) {
                return errorResponse(400, std::string("Invalid JSON: ") + e.what());
            }
        });

    // Shelters
    CROW_ROUTE(app, "/api/shelters")
        .methods(crow::HTTPMethod::GET)([&db](const crow::request& req) {
            const bool onlyOpen = queryBool(req, "open");
            const bool onlyMedical = queryBool(req, "medical");
            return jsonResponse(
                200, {{"shelters", db.getShelters(onlyOpen, onlyMedical)}});
        });

    CROW_ROUTE(app, "/api/shelters/<string>")
        .methods(crow::HTTPMethod::PATCH)(
            [&db](const crow::request& req, const std::string& id) {
                try {
                    const auto body = nlohmann::json::parse(req.body);
                    const auto updated = db.updateShelter(id, body);
                    if (!updated) {
                        return errorResponse(404, "Shelter not found");
                    }
                    return jsonResponse(200, *updated);
                } catch (const std::exception& e) {
                    return errorResponse(
                        400, std::string("Invalid JSON: ") + e.what());
                }
            });

    // Checklist
    CROW_ROUTE(app, "/api/checklist")
        .methods(crow::HTTPMethod::GET)([&db]() {
            return jsonResponse(200, db.getChecklist());
        });

    CROW_ROUTE(app, "/api/checklist/<string>")
        .methods(crow::HTTPMethod::PATCH)(
            [&db](const crow::request& req, const std::string& id) {
                try {
                    const auto body = nlohmann::json::parse(req.body);
                    if (!body.contains("is_completed") ||
                        !body["is_completed"].is_boolean()) {
                        return errorResponse(
                            400, "Field 'is_completed' (boolean) is required");
                    }
                    const auto updated = db.updateChecklistItem(
                        id, body["is_completed"].get<bool>());
                    if (!updated) {
                        return errorResponse(404, "Checklist item not found");
                    }
                    return jsonResponse(200, *updated);
                } catch (const std::exception& e) {
                    return errorResponse(
                        400, std::string("Invalid JSON: ") + e.what());
                }
            });

    CROW_ROUTE(app, "/api/checklist/reset")
        .methods(crow::HTTPMethod::POST)([&db](const crow::request& req) {
            std::string mode = "defaults";
            if (!req.body.empty()) {
                try {
                    const auto body = nlohmann::json::parse(req.body);
                    mode = body.value("mode", "defaults");
                } catch (const std::exception& e) {
                    return errorResponse(
                        400, std::string("Invalid JSON: ") + e.what());
                }
            }
            return jsonResponse(200, db.resetChecklist(mode));
        });

    // Safety Articles Search & Filter
    CROW_ROUTE(app, "/api/articles")
        .methods(crow::HTTPMethod::GET)([&db](const crow::request& req) {
            const auto q = queryParam(req, "q");
            const auto category = queryParam(req, "category");
            const auto phase = queryParam(req, "phase");
            const auto articles = db.getArticles(q, category, phase);
            return jsonResponse(200, {
                {"count", articles.size()},
                {"articles", articles},
            });
        });

    // Incident Reports
    CROW_ROUTE(app, "/api/incidents")
        .methods(crow::HTTPMethod::GET)([&db]() {
            return jsonResponse(200, {{"incidents", db.getIncidents()}});
        });

    CROW_ROUTE(app, "/api/incidents")
        .methods(crow::HTTPMethod::POST)([&db](const crow::request& req) {
            try {
                const auto body = nlohmann::json::parse(req.body);
                if (!body.contains("zone") || !body.contains("description")) {
                    return errorResponse(
                        400, "Missing required fields: zone, description");
                }
                return jsonResponse(201, db.createIncident(body));
            } catch (const std::exception& e) {
                return errorResponse(400, std::string("Invalid JSON: ") + e.what());
            }
        });

    // Emergency SOS
    CROW_ROUTE(app, "/api/sos")
        .methods(crow::HTTPMethod::GET)([&db]() {
            return jsonResponse(200, {{"sos_requests", db.getSosRequests()}});
        });

    CROW_ROUTE(app, "/api/sos")
        .methods(crow::HTTPMethod::POST)([&db](const crow::request& req) {
            try {
                const auto body = nlohmann::json::parse(req.body);
                if (!body.contains("zone")) {
                    return errorResponse(400, "Missing required field: zone");
                }
                return jsonResponse(201, db.createSosRequest(body));
            } catch (const std::exception& e) {
                return errorResponse(400, std::string("Invalid JSON: ") + e.what());
            }
        });

    // User Activity Log
    CROW_ROUTE(app, "/api/activity")
        .methods(crow::HTTPMethod::GET)([&db]() {
            return jsonResponse(200, {{"activity", db.getUserActivity()}});
        });

    CROW_ROUTE(app, "/api/activity")
        .methods(crow::HTTPMethod::POST)([&db](const crow::request& req) {
            try {
                const auto body = nlohmann::json::parse(req.body);
                if (!body.contains("action_type") || !body.contains("detail")) {
                    return errorResponse(
                        400, "Missing required fields: action_type, detail");
                }
                return jsonResponse(
                    201,
                    db.logUserActivity(
                        body.at("action_type").get<std::string>(),
                        body.at("detail").get<std::string>()));
            } catch (const std::exception& e) {
                return errorResponse(400, std::string("Invalid JSON: ") + e.what());
            }
        });

    // Community Flood Safety Posts
    CROW_ROUTE(app, "/api/community")
        .methods(crow::HTTPMethod::GET)([&db](const crow::request& req) {
            const auto category = queryParam(req, "category");
            const auto posts = db.getCommunityPosts(category);
            return jsonResponse(200, {
                {"count", posts.size()},
                {"posts", posts},
            });
        });

    CROW_ROUTE(app, "/api/community")
        .methods(crow::HTTPMethod::POST)([&db](const crow::request& req) {
            try {
                const auto body = nlohmann::json::parse(req.body);
                if (!body.contains("title") || !body.contains("message") ||
                    !body.contains("zone")) {
                    return errorResponse(
                        400, "Missing required fields: title, message, zone");
                }
                return jsonResponse(201, db.createCommunityPost(body));
            } catch (const std::exception& e) {
                return errorResponse(400, std::string("Invalid JSON: ") + e.what());
            }
        });

    CROW_ROUTE(app, "/api/community/<int>/helpful")
        .methods(crow::HTTPMethod::POST)([&db](int id) {
            const auto updated = db.incrementCommunityPostHelpful(id);
            if (!updated) {
                return errorResponse(404, "Community post not found");
            }
            return jsonResponse(200, *updated);
        });
}

}  // namespace flooda
