#include "flooda_ffi.h"
#include "database.hpp"

#include <cstdlib>
#include <cstring>
#include <memory>
#include <mutex>
#include <optional>
#include <string>

namespace {

std::mutex g_ffiMutex;
std::unique_ptr<flooda::Database> g_db;

const char* dupString(const std::string& s) {
    char* copy = static_cast<char*>(std::malloc(s.size() + 1));
    if (!copy) return nullptr;
    std::memcpy(copy, s.c_str(), s.size() + 1);
    return copy;
}

const char* dupJson(const nlohmann::json& j) {
    return dupString(j.dump());
}

const char* errorJson(const std::string& message) {
    return dupJson({{"error", message}});
}

std::optional<std::string> optStr(const char* s) {
    if (!s || s[0] == '\0') return std::nullopt;
    return std::string(s);
}

}  // namespace

extern "C" {

FLOODA_EXPORT const char* flooda_init(const char* db_path) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    try {
        const std::string path = (db_path && db_path[0] != '\0')
                                     ? std::string(db_path)
                                     : ":memory:";
        auto db = std::make_unique<flooda::Database>(path);
        std::string err;
        if (!db->initSchemaAndSeed(err)) {
            return errorJson("Database init failed: " + err);
        }
        g_db = std::move(db);
        return dupJson({
            {"status", "ok"},
            {"service", "flooda_native"},
            {"sqlite_version", g_db->sqliteVersion()},
        });
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_get_alerts(const char* severity) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        return dupJson({{"alerts", g_db->getAlerts(optStr(severity))}});
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_get_shelters(int only_open, int only_medical) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        return dupJson({
            {"shelters", g_db->getShelters(only_open != 0, only_medical != 0)},
        });
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_get_checklist(void) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        return dupJson(g_db->getChecklist());
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_update_checklist_item(
    const char* id,
    int is_completed) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        const auto updated =
            g_db->updateChecklistItem(id ? id : "", is_completed != 0);
        if (!updated) return errorJson("Checklist item not found");
        return dupJson(*updated);
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_reset_checklist(const char* mode) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        return dupJson(g_db->resetChecklist(mode ? mode : "defaults"));
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_get_articles(
    const char* query,
    const char* category,
    const char* phase) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        const auto list =
            g_db->getArticles(optStr(query), optStr(category), optStr(phase));
        return dupJson({{"count", list.size()}, {"articles", list}});
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_get_community_posts(const char* category) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        const auto list = g_db->getCommunityPosts(optStr(category));
        return dupJson({{"count", list.size()}, {"posts", list}});
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_create_community_post(const char* json_payload) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        const auto payload = nlohmann::json::parse(json_payload ? json_payload : "{}");
        return dupJson(g_db->createCommunityPost(payload));
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_increment_helpful(int id) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        const auto updated = g_db->incrementCommunityPostHelpful(id);
        if (!updated) return errorJson("Community post not found");
        return dupJson(*updated);
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_submit_incident(const char* json_payload) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        const auto payload = nlohmann::json::parse(json_payload ? json_payload : "{}");
        return dupJson(g_db->createIncident(payload));
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_submit_sos(const char* json_payload) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        const auto payload = nlohmann::json::parse(json_payload ? json_payload : "{}");
        return dupJson(g_db->createSosRequest(payload));
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_get_activity(void) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        return dupJson({{"activity", g_db->getUserActivity()}});
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT const char* flooda_log_activity(
    const char* action_type,
    const char* detail) {
    std::lock_guard<std::mutex> lock(g_ffiMutex);
    if (!g_db) return errorJson("Database not initialized");
    try {
        return dupJson(g_db->logUserActivity(
            action_type ? action_type : "activity", detail ? detail : ""));
    } catch (const std::exception& e) {
        return errorJson(e.what());
    }
}

FLOODA_EXPORT void flooda_free_string(const char* ptr) {
    std::free(const_cast<char*>(ptr));
}

}  // extern "C"
