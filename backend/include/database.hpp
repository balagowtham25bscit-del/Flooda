#pragma once

#include <nlohmann/json.hpp>
#include <sqlite3.h>

#include <mutex>
#include <optional>
#include <string>

namespace flooda {

/// Thread-safe SQLite database wrapper for FLOODA REST API persistence.
class Database {
public:
    explicit Database(const std::string& dbPath);
    ~Database();

    Database(const Database&) = delete;
    Database& operator=(const Database&) = delete;

    bool initSchemaAndSeed(std::string& errorMessage);
    std::string sqliteVersion() const;

    // Alerts
    nlohmann::json getAlerts(const std::optional<std::string>& severityFilter);
    nlohmann::json createAlert(const nlohmann::json& payload);

    // Shelters
    nlohmann::json getShelters(bool onlyOpen, bool onlyMedical);
    std::optional<nlohmann::json> updateShelter(
        const std::string& id,
        const nlohmann::json& payload);

    // Checklist
    nlohmann::json getChecklist();
    std::optional<nlohmann::json> updateChecklistItem(
        const std::string& id,
        bool isCompleted);
    nlohmann::json resetChecklist(const std::string& mode);

    // Articles (with search, category, and phase filters)
    nlohmann::json getArticles(
        const std::optional<std::string>& query,
        const std::optional<std::string>& category,
        const std::optional<std::string>& phase);

    // Incident Reports & SOS
    nlohmann::json getIncidents();
    nlohmann::json createIncident(const nlohmann::json& payload);
    nlohmann::json getSosRequests();
    nlohmann::json createSosRequest(const nlohmann::json& payload);

    // User Activity Log
    nlohmann::json getUserActivity();
    nlohmann::json logUserActivity(
        const std::string& actionType,
        const std::string& detail);

    // Community Flood Safety Posts
    nlohmann::json getCommunityPosts(const std::optional<std::string>& category);
    nlohmann::json createCommunityPost(const nlohmann::json& payload);
    std::optional<nlohmann::json> incrementCommunityPostHelpful(int id);

private:
    bool execSql(const std::string& sql, std::string& errorMessage);
    bool isTableEmpty(const std::string& tableName);
    void seedInitialData();
    void recordActivityUnlocked(
        const std::string& actionType,
        const std::string& detail);
    static std::string currentTimestamp();

    std::string dbPath_;
    sqlite3* db_ = nullptr;
    mutable std::mutex mutex_;
};

}  // namespace flooda
