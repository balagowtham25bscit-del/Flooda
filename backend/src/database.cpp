#include "database.hpp"

#include <algorithm>
#include <chrono>
#include <ctime>
#include <iomanip>
#include <sstream>
#include <stdexcept>

namespace flooda {

namespace {

class Statement {
public:
    Statement(sqlite3* db, const std::string& sql) {
        if (sqlite3_prepare_v2(db, sql.c_str(), -1, &stmt_, nullptr) !=
            SQLITE_OK) {
            throw std::runtime_error(sqlite3_errmsg(db));
        }
    }
    ~Statement() {
        if (stmt_) {
            sqlite3_finalize(stmt_);
        }
    }
    Statement(const Statement&) = delete;
    Statement& operator=(const Statement&) = delete;

    sqlite3_stmt* get() const { return stmt_; }

private:
    sqlite3_stmt* stmt_ = nullptr;
};

std::string colText(sqlite3_stmt* stmt, int index) {
    const unsigned char* txt = sqlite3_column_text(stmt, index);
    return txt ? reinterpret_cast<const char*>(txt) : "";
}

std::string toLower(std::string s) {
    std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) {
        return static_cast<char>(std::tolower(c));
    });
    return s;
}

}  // namespace

Database::Database(const std::string& dbPath) : dbPath_(dbPath) {}

Database::~Database() {
    if (db_) {
        sqlite3_close(db_);
        db_ = nullptr;
    }
}

std::string Database::sqliteVersion() const {
    return sqlite3_libversion();
}

std::string Database::currentTimestamp() {
    const auto now = std::chrono::system_clock::now();
    const std::time_t t = std::chrono::system_clock::to_time_t(now);
    std::tm tmBuf{};
#ifdef _WIN32
    gmtime_s(&tmBuf, &t);
#else
    gmtime_r(&t, &tmBuf);
#endif
    std::ostringstream oss;
    oss << std::put_time(&tmBuf, "%Y-%m-%dT%H:%M:%SZ");
    return oss.str();
}

bool Database::execSql(const std::string& sql, std::string& errorMessage) {
    char* errMsg = nullptr;
    const int rc = sqlite3_exec(db_, sql.c_str(), nullptr, nullptr, &errMsg);
    if (rc != SQLITE_OK) {
        errorMessage = errMsg ? errMsg : "SQLite execution failed";
        sqlite3_free(errMsg);
        return false;
    }
    return true;
}

bool Database::isTableEmpty(const std::string& tableName) {
    Statement stmt(db_, "SELECT COUNT(*) FROM " + tableName + ";");
    if (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        return sqlite3_column_int(stmt.get(), 0) == 0;
    }
    return true;
}

bool Database::initSchemaAndSeed(std::string& errorMessage) {
    std::lock_guard<std::mutex> lock(mutex_);
    if (sqlite3_open(dbPath_.c_str(), &db_) != SQLITE_OK) {
        errorMessage = db_ ? sqlite3_errmsg(db_) : "Failed to open SQLite DB";
        return false;
    }

    const std::string schemaSql = R"SQL(
        PRAGMA journal_mode=WAL;
        CREATE TABLE IF NOT EXISTS alerts (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            zone TEXT NOT NULL,
            description TEXT NOT NULL,
            severity TEXT NOT NULL,
            water_level_meters REAL NOT NULL,
            created_at TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS shelters (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            address TEXT NOT NULL,
            zone TEXT NOT NULL,
            distance_km REAL NOT NULL,
            occupied INTEGER NOT NULL,
            capacity INTEGER NOT NULL,
            has_medical INTEGER NOT NULL,
            has_food_water INTEGER NOT NULL,
            is_open INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS checklist_items (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL,
            category TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE IF NOT EXISTS articles (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            summary TEXT NOT NULL,
            content TEXT NOT NULL,
            category TEXT NOT NULL,
            phase TEXT NOT NULL,
            read_time_minutes INTEGER NOT NULL,
            source TEXT NOT NULL,
            tags TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS incident_reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            zone TEXT NOT NULL,
            description TEXT NOT NULL,
            water_level_meters REAL NOT NULL,
            reporter_name TEXT NOT NULL,
            created_at TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS sos_requests (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            reporter_name TEXT NOT NULL,
            phone TEXT NOT NULL,
            zone TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            notes TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'queued',
            created_at TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS user_activity (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            action_type TEXT NOT NULL,
            detail TEXT NOT NULL,
            created_at TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS community_posts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            author_name TEXT NOT NULL,
            zone TEXT NOT NULL,
            category TEXT NOT NULL,
            title TEXT NOT NULL,
            message TEXT NOT NULL,
            helpful_count INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
        );
    )SQL";

    if (!execSql(schemaSql, errorMessage)) {
        return false;
    }

    seedInitialData();
    return true;
}

void Database::seedInitialData() {
    std::string ignored;

    if (isTableEmpty("alerts")) {
        execSql(R"SQL(
            INSERT INTO alerts (id, title, zone, description, severity, water_level_meters, created_at) VALUES
            ('a1', 'River Basin Water Level Rising', 'Zone B • East Riverbank', 'Upstream gauge rose +0.45m in the last 2 hours. Low-lying roads may flood.', 'warning', 3.4, '2026-12-24T12:00:00Z'),
            ('a2', 'Flash Flood Emergency Advisory', 'Zone A • Harbor District', 'Heavy rainfall (>65 mm/hr) coinciding with high tide. Move vehicles to higher ground.', 'critical', 4.2, '2026-12-24T11:45:00Z'),
            ('a3', 'Storm Drain Maintenance Complete', 'Zone C • Central Market', 'Primary drainage pumps operating at 100% capacity. Water receding steadily.', 'watch', 1.8, '2026-12-24T11:00:00Z'),
            ('a4', 'North Ridge Reservoir Normal', 'Zone D • North Ridge', 'Spillway gates remain closed. Outflow within normal seasonal limits.', 'safe', 1.1, '2026-12-24T09:00:00Z');
        )SQL", ignored);
    }

    if (isTableEmpty("shelters")) {
        execSql(R"SQL(
            INSERT INTO shelters (id, name, address, zone, distance_km, occupied, capacity, has_medical, has_food_water, is_open) VALUES
            ('s1', 'Central High School Relief Camp', '142 Oakridge Ave, Zone C', 'Zone C', 1.2, 145, 250, 1, 1, 1),
            ('s2', 'St. Jude Community Hall', '88 Highland Rd, Zone D', 'Zone D', 2.4, 92, 120, 1, 1, 1),
            ('s3', 'Municipal Indoor Stadium', '15 Civic Center Blvd, Zone B', 'Zone B', 3.8, 410, 500, 1, 1, 1),
            ('s4', 'Harbor Youth Center', '4 Pier Road, Zone A', 'Zone A', 4.5, 80, 80, 0, 1, 0);
        )SQL", ignored);
    }

    if (isTableEmpty("checklist_items")) {
        execSql(R"SQL(
            INSERT INTO checklist_items (id, title, subtitle, category, is_completed) VALUES
            ('c1', '72-Hour Drinking Water (1 gal / person / day)', 'Ready.gov: Store 1 gallon (~3.8 L) per person per day for at least 3 days.', 'Essentials', 1),
            ('c2', 'Waterproof Document Pouch & Small Cash', 'IDs, flood/home insurance copies, medical records, and emergency cash.', 'Documents', 1),
            ('c3', '3-Day Non-Perishable Food & Can Opener', 'Ready-to-eat canned or dry foods plus a manual can opener.', 'Essentials', 0),
            ('c4', 'NOAA / Hand-Crank Radio, Flashlight & Power Bank', 'Battery or hand-crank weather radio, extra batteries, and phone chargers.', 'Power', 0),
            ('c5', 'First-Aid Kit & 7-Day Medications', 'Prescription medicines, bandages, antiseptic, ORS, and sanitation supplies.', 'Medical', 0),
            ('c6', 'Multi-Tool, Whistle & Utility Shutoff Check', 'Wrench/pliers for gas & water valves; know main electrical breaker location.', 'Home Safety', 0),
            ('c7', '2 Mapped Evacuation Routes & Meeting Point', 'Identify two higher-ground routes away from floodplains and low bridges.', 'Evacuation', 0);
        )SQL", ignored);
    }

    if (isTableEmpty("articles")) {
        execSql(R"SQL(
            INSERT INTO articles (id, title, summary, content, category, phase, read_time_minutes, source, tags) VALUES
            ('art1', 'Turn Around, Don''t Drown: Water Depth Hazards', 'Why 6 inches of moving water can knock you down and 12 inches can float a car.', 'According to the National Weather Service (NWS), just 6 inches (15 cm) of fast-moving floodwater can knock an adult off their feet and stall most passenger vehicles. At 12 inches (30 cm), rushing water can float and carry away small cars.', 'During Flood', 'During', 3, 'National Weather Service (NWS)', 'driving,water depth,barricades,safety'),
            ('art2', 'Building a 72-Hour Flood Emergency Go-Bag', 'Exact FEMA & Ready.gov quantities for water, food, documents, power, and first aid.', 'Ready.gov recommends preparing to be self-sufficient for at least 72 hours (3 days). Pack at least 1 gallon (~3.8 liters) of drinking water per person per day, 3-day food with manual can opener, weather radio, flashlight, power banks, 7-day medications, cash, and waterproof documents.', 'Preparedness', 'Before', 4, 'Ready.gov / FEMA', 'kit,go-bag,water,food,documents'),
            ('art3', 'Pre-Mapping Two Evacuation Routes to Higher Ground', 'How to plan alternate exits away from floodplains, bridges, and low-lying roads.', 'Identify at least two evacuation routes from your home and workplace to higher ground. Avoid low bridges, drainage canals, and coastal causeways.', 'Evacuation', 'Before', 3, 'Ready.gov / Red Cross', 'routes,shelter,family plan,evacuation'),
            ('art4', 'Electrical & Gas Safety When Water Enters Your Home', 'Critical rules for shutting off utilities without risking electrocution.', 'Never touch electrical panels, circuit breakers, or plugged-in appliances while standing in water or on a wet floor.', 'During Flood', 'During', 3, 'Ready.gov / FEMA', 'electricity,gas,breaker,home safety'),
            ('art5', 'Safe Drinking Water & Food After a Flood', 'How to disinfect tap water and identify contaminated food and medicine.', 'Boil tap water vigorously for at least 1 minute until authorities declare it safe. Discard perishable food or medicines exposed to floodwater.', 'Health & Water', 'After', 4, 'CDC / Red Cross', 'water,boil,food,hygiene,contamination'),
            ('art6', 'Post-Flood Cleanup, Mold Prevention & Claims', '24–48 hour drying guidelines and documenting property damage safely.', 'Return home only after officials declare the area safe. Photograph damage before cleanup and dry wet areas within 24–48 hours to prevent mold.', 'Recovery', 'After', 5, 'Ready.gov / FEMA', 'recovery,mold,insurance,cleanup');
        )SQL", ignored);
    }

    if (isTableEmpty("community_posts")) {
        execSql(R"SQL(
            INSERT INTO community_posts (author_name, zone, category, title, message, helpful_count, created_at) VALUES
            ('Meera K.', 'Zone B • East Riverbank', 'Road Update', 'East Bridge Underpass Closed — Use North Bypass', 'Water is ~10 inches deep under East Bridge. Police barricades are up. Take North Bypass toward Central High School.', 14, '2026-12-24T12:10:00Z'),
            ('Civic Volunteers', 'Zone C • Central Market', 'Supplies', 'Free Sandbags & Clean Water Bottles Available', 'Community volunteers are distributing filled sandbags and 5L drinking water jugs at Central Market Gate 2 until 7 PM.', 22, '2026-12-24T11:30:00Z'),
            ('Dr. Arjun R.', 'Zone D • North Ridge', 'Safety Tip', 'Check Seniors & Keep Power Banks Charged', 'Please check on elderly neighbors before dusk and keep emergency flashlights and power banks topped up.', 9, '2026-12-24T10:15:00Z');
        )SQL", ignored);
    }
}

nlohmann::json Database::getAlerts(const std::optional<std::string>& severityFilter) {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();

    std::string sql =
        "SELECT id, title, zone, description, severity, water_level_meters, created_at "
        "FROM alerts";
    if (severityFilter && !severityFilter->empty()) {
        sql += " WHERE LOWER(severity) = ?";
    }
    sql += " ORDER BY created_at DESC;";

    Statement stmt(db_, sql);
    if (severityFilter && !severityFilter->empty()) {
        const std::string sev = toLower(*severityFilter);
        sqlite3_bind_text(stmt.get(), 1, sev.c_str(), -1, SQLITE_TRANSIENT);
    }

    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        items.push_back({
            {"id", colText(stmt.get(), 0)},
            {"title", colText(stmt.get(), 1)},
            {"zone", colText(stmt.get(), 2)},
            {"description", colText(stmt.get(), 3)},
            {"severity", colText(stmt.get(), 4)},
            {"water_level_meters", sqlite3_column_double(stmt.get(), 5)},
            {"created_at", colText(stmt.get(), 6)},
        });
    }
    return items;
}

nlohmann::json Database::createAlert(const nlohmann::json& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string id = payload.value("id", "a_" + std::to_string(std::time(nullptr)));
    const std::string title = payload.at("title").get<std::string>();
    const std::string zone = payload.at("zone").get<std::string>();
    const std::string description = payload.at("description").get<std::string>();
    const std::string severity = toLower(payload.value("severity", "watch"));
    const double waterLevel = payload.value("water_level_meters", 0.0);
    const std::string createdAt = currentTimestamp();

    Statement stmt(
        db_,
        "INSERT INTO alerts (id, title, zone, description, severity, water_level_meters, created_at) "
        "VALUES (?, ?, ?, ?, ?, ?, ?);");
    sqlite3_bind_text(stmt.get(), 1, id.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 2, title.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 3, zone.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 4, description.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 5, severity.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_double(stmt.get(), 6, waterLevel);
    sqlite3_bind_text(stmt.get(), 7, createdAt.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(stmt.get());

    return {
        {"id", id},
        {"title", title},
        {"zone", zone},
        {"description", description},
        {"severity", severity},
        {"water_level_meters", waterLevel},
        {"created_at", createdAt},
    };
}

nlohmann::json Database::getShelters(bool onlyOpen, bool onlyMedical) {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();

    std::string sql =
        "SELECT id, name, address, zone, distance_km, occupied, capacity, has_medical, has_food_water, is_open "
        "FROM shelters WHERE 1=1";
    if (onlyOpen) sql += " AND is_open = 1";
    if (onlyMedical) sql += " AND has_medical = 1";
    sql += " ORDER BY distance_km ASC;";

    Statement stmt(db_, sql);
    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        const int occupied = sqlite3_column_int(stmt.get(), 5);
        const int capacity = sqlite3_column_int(stmt.get(), 6);
        items.push_back({
            {"id", colText(stmt.get(), 0)},
            {"name", colText(stmt.get(), 1)},
            {"address", colText(stmt.get(), 2)},
            {"zone", colText(stmt.get(), 3)},
            {"distance_km", sqlite3_column_double(stmt.get(), 4)},
            {"occupied", occupied},
            {"capacity", capacity},
            {"available_beds", std::max(0, capacity - occupied)},
            {"has_medical", sqlite3_column_int(stmt.get(), 7) != 0},
            {"has_food_water", sqlite3_column_int(stmt.get(), 8) != 0},
            {"is_open", sqlite3_column_int(stmt.get(), 9) != 0},
        });
    }
    return items;
}

std::optional<nlohmann::json> Database::updateShelter(
    const std::string& id,
    const nlohmann::json& payload) {
    std::lock_guard<std::mutex> lock(mutex_);

    Statement checkStmt(
        db_,
        "SELECT occupied, capacity, is_open FROM shelters WHERE id = ?;");
    sqlite3_bind_text(checkStmt.get(), 1, id.c_str(), -1, SQLITE_TRANSIENT);
    if (sqlite3_step(checkStmt.get()) != SQLITE_ROW) {
        return std::nullopt;
    }

    const int occupied =
        payload.value("occupied", sqlite3_column_int(checkStmt.get(), 0));
    const int capacity = sqlite3_column_int(checkStmt.get(), 1);
    const bool isOpen = payload.value(
        "is_open", sqlite3_column_int(checkStmt.get(), 2) != 0);

    Statement updateStmt(
        db_,
        "UPDATE shelters SET occupied = ?, is_open = ? WHERE id = ?;");
    sqlite3_bind_int(updateStmt.get(), 1, std::clamp(occupied, 0, capacity));
    sqlite3_bind_int(updateStmt.get(), 2, isOpen ? 1 : 0);
    sqlite3_bind_text(updateStmt.get(), 3, id.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(updateStmt.get());

    return nlohmann::json{
        {"id", id},
        {"occupied", std::clamp(occupied, 0, capacity)},
        {"capacity", capacity},
        {"is_open", isOpen},
    };
}

nlohmann::json Database::getChecklist() {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();
    int completedCount = 0;

    Statement stmt(
        db_,
        "SELECT id, title, subtitle, category, is_completed FROM checklist_items ORDER BY id ASC;");
    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        const bool done = sqlite3_column_int(stmt.get(), 4) != 0;
        if (done) ++completedCount;
        items.push_back({
            {"id", colText(stmt.get(), 0)},
            {"title", colText(stmt.get(), 1)},
            {"subtitle", colText(stmt.get(), 2)},
            {"category", colText(stmt.get(), 3)},
            {"is_completed", done},
        });
    }

    const int total = static_cast<int>(items.size());
    const int percentage = total == 0 ? 0 : (completedCount * 100) / total;
    return {
        {"completed", completedCount},
        {"total", total},
        {"percentage", percentage},
        {"items", items},
    };
}

std::optional<nlohmann::json> Database::updateChecklistItem(
    const std::string& id,
    bool isCompleted) {
    std::lock_guard<std::mutex> lock(mutex_);
    Statement stmt(
        db_,
        "UPDATE checklist_items SET is_completed = ? WHERE id = ?;");
    sqlite3_bind_int(stmt.get(), 1, isCompleted ? 1 : 0);
    sqlite3_bind_text(stmt.get(), 2, id.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(stmt.get());

    if (sqlite3_changes(db_) == 0) {
        return std::nullopt;
    }
    recordActivityUnlocked(
        "checklist_toggle",
        id + (isCompleted ? " marked completed" : " marked pending"));
    return nlohmann::json{{"id", id}, {"is_completed", isCompleted}};
}

nlohmann::json Database::resetChecklist(const std::string& mode) {
    {
        std::lock_guard<std::mutex> lock(mutex_);
        std::string ignored;
        if (mode == "clear") {
            execSql("UPDATE checklist_items SET is_completed = 0;", ignored);
            recordActivityUnlocked("checklist_reset", "Cleared all progress");
        } else {
            execSql(
                "UPDATE checklist_items SET is_completed = CASE WHEN id IN ('c1', 'c2') THEN 1 ELSE 0 END;",
                ignored);
            recordActivityUnlocked(
                "checklist_reset", "Restored default checklist");
        }
    }
    return getChecklist();
}

nlohmann::json Database::getArticles(
    const std::optional<std::string>& query,
    const std::optional<std::string>& category,
    const std::optional<std::string>& phase) {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();

    const std::string q = query ? toLower(*query) : "";
    const std::string cat = category ? toLower(*category) : "";
    const std::string ph = phase ? toLower(*phase) : "";

    Statement stmt(
        db_,
        "SELECT id, title, summary, content, category, phase, read_time_minutes, source, tags "
        "FROM articles ORDER BY id ASC;");

    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        const std::string id = colText(stmt.get(), 0);
        const std::string title = colText(stmt.get(), 1);
        const std::string summary = colText(stmt.get(), 2);
        const std::string content = colText(stmt.get(), 3);
        const std::string artCat = colText(stmt.get(), 4);
        const std::string artPhase = colText(stmt.get(), 5);
        const int readMin = sqlite3_column_int(stmt.get(), 6);
        const std::string source = colText(stmt.get(), 7);
        const std::string tags = colText(stmt.get(), 8);

        if (!cat.empty() && cat != "all" && toLower(artCat) != cat) continue;
        if (!ph.empty() && ph != "all" && ph != "all phases" &&
            toLower(artPhase) != ph) {
            continue;
        }
        if (!q.empty()) {
            const std::string haystack =
                toLower(title + " " + summary + " " + content + " " + artCat +
                        " " + source + " " + tags);
            if (haystack.find(q) == std::string::npos) continue;
        }

        items.push_back({
            {"id", id},
            {"title", title},
            {"summary", summary},
            {"content", content},
            {"category", artCat},
            {"phase", artPhase},
            {"read_time_minutes", readMin},
            {"source", source},
            {"tags", tags},
        });
    }
    return items;
}

nlohmann::json Database::getIncidents() {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();
    Statement stmt(
        db_,
        "SELECT id, zone, description, water_level_meters, reporter_name, created_at "
        "FROM incident_reports ORDER BY id DESC;");
    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        items.push_back({
            {"id", sqlite3_column_int(stmt.get(), 0)},
            {"zone", colText(stmt.get(), 1)},
            {"description", colText(stmt.get(), 2)},
            {"water_level_meters", sqlite3_column_double(stmt.get(), 3)},
            {"reporter_name", colText(stmt.get(), 4)},
            {"created_at", colText(stmt.get(), 5)},
        });
    }
    return items;
}

nlohmann::json Database::createIncident(const nlohmann::json& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string zone = payload.at("zone").get<std::string>();
    const std::string description = payload.at("description").get<std::string>();
    const double waterLevel = payload.value("water_level_meters", 0.0);
    const std::string reporter = payload.value("reporter_name", "Anonymous");
    const std::string createdAt = currentTimestamp();

    Statement stmt(
        db_,
        "INSERT INTO incident_reports (zone, description, water_level_meters, reporter_name, created_at) "
        "VALUES (?, ?, ?, ?, ?);");
    sqlite3_bind_text(stmt.get(), 1, zone.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 2, description.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_double(stmt.get(), 3, waterLevel);
    sqlite3_bind_text(stmt.get(), 4, reporter.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 5, createdAt.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(stmt.get());

    return {
        {"id", sqlite3_last_insert_rowid(db_)},
        {"zone", zone},
        {"description", description},
        {"water_level_meters", waterLevel},
        {"reporter_name", reporter},
        {"created_at", createdAt},
    };
}

nlohmann::json Database::getSosRequests() {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();
    Statement stmt(
        db_,
        "SELECT id, reporter_name, phone, zone, latitude, longitude, notes, status, created_at "
        "FROM sos_requests ORDER BY id DESC;");
    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        items.push_back({
            {"id", sqlite3_column_int(stmt.get(), 0)},
            {"reporter_name", colText(stmt.get(), 1)},
            {"phone", colText(stmt.get(), 2)},
            {"zone", colText(stmt.get(), 3)},
            {"latitude", sqlite3_column_double(stmt.get(), 4)},
            {"longitude", sqlite3_column_double(stmt.get(), 5)},
            {"notes", colText(stmt.get(), 6)},
            {"status", colText(stmt.get(), 7)},
            {"created_at", colText(stmt.get(), 8)},
        });
    }
    return items;
}

nlohmann::json Database::createSosRequest(const nlohmann::json& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string reporter = payload.value("reporter_name", "Resident");
    const std::string phone = payload.value("phone", "");
    const std::string zone = payload.at("zone").get<std::string>();
    const double lat = payload.value("latitude", 0.0);
    const double lon = payload.value("longitude", 0.0);
    const std::string notes = payload.value("notes", "");
    const std::string status = "queued";
    const std::string createdAt = currentTimestamp();

    Statement stmt(
        db_,
        "INSERT INTO sos_requests (reporter_name, phone, zone, latitude, longitude, notes, status, created_at) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?);");
    sqlite3_bind_text(stmt.get(), 1, reporter.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 2, phone.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 3, zone.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_double(stmt.get(), 4, lat);
    sqlite3_bind_double(stmt.get(), 5, lon);
    sqlite3_bind_text(stmt.get(), 6, notes.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 7, status.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 8, createdAt.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(stmt.get());

    recordActivityUnlocked("sos_dispatched", "SOS queued for " + zone);

    return {
        {"id", sqlite3_last_insert_rowid(db_)},
        {"reporter_name", reporter},
        {"phone", phone},
        {"zone", zone},
        {"latitude", lat},
        {"longitude", lon},
        {"notes", notes},
        {"status", status},
        {"created_at", createdAt},
    };
}

void Database::recordActivityUnlocked(
    const std::string& actionType,
    const std::string& detail) {
    const std::string createdAt = currentTimestamp();
    Statement stmt(
        db_,
        "INSERT INTO user_activity (action_type, detail, created_at) VALUES (?, ?, ?);");
    sqlite3_bind_text(stmt.get(), 1, actionType.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 2, detail.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 3, createdAt.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(stmt.get());
}

nlohmann::json Database::getUserActivity() {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();
    Statement stmt(
        db_,
        "SELECT id, action_type, detail, created_at FROM user_activity ORDER BY id DESC LIMIT 50;");
    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        items.push_back({
            {"id", sqlite3_column_int(stmt.get(), 0)},
            {"action_type", colText(stmt.get(), 1)},
            {"detail", colText(stmt.get(), 2)},
            {"created_at", colText(stmt.get(), 3)},
        });
    }
    return items;
}

nlohmann::json Database::logUserActivity(
    const std::string& actionType,
    const std::string& detail) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string createdAt = currentTimestamp();
    Statement stmt(
        db_,
        "INSERT INTO user_activity (action_type, detail, created_at) VALUES (?, ?, ?);");
    sqlite3_bind_text(stmt.get(), 1, actionType.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 2, detail.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 3, createdAt.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(stmt.get());
    return {
        {"id", sqlite3_last_insert_rowid(db_)},
        {"action_type", actionType},
        {"detail", detail},
        {"created_at", createdAt},
    };
}

nlohmann::json Database::getCommunityPosts(
    const std::optional<std::string>& category) {
    std::lock_guard<std::mutex> lock(mutex_);
    nlohmann::json items = nlohmann::json::array();

    std::string sql =
        "SELECT id, author_name, zone, category, title, message, helpful_count, created_at "
        "FROM community_posts";
    if (category && !category->empty() && toLower(*category) != "all") {
        sql += " WHERE LOWER(category) = ?";
    }
    sql += " ORDER BY id DESC;";

    Statement stmt(db_, sql);
    if (category && !category->empty() && toLower(*category) != "all") {
        const std::string cat = toLower(*category);
        sqlite3_bind_text(stmt.get(), 1, cat.c_str(), -1, SQLITE_TRANSIENT);
    }

    while (sqlite3_step(stmt.get()) == SQLITE_ROW) {
        items.push_back({
            {"id", sqlite3_column_int(stmt.get(), 0)},
            {"author_name", colText(stmt.get(), 1)},
            {"zone", colText(stmt.get(), 2)},
            {"category", colText(stmt.get(), 3)},
            {"title", colText(stmt.get(), 4)},
            {"message", colText(stmt.get(), 5)},
            {"helpful_count", sqlite3_column_int(stmt.get(), 6)},
            {"created_at", colText(stmt.get(), 7)},
        });
    }
    return items;
}

nlohmann::json Database::createCommunityPost(const nlohmann::json& payload) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string author = payload.value("author_name", "Community Member");
    const std::string zone = payload.at("zone").get<std::string>();
    const std::string category = payload.value("category", "Safety Tip");
    const std::string title = payload.at("title").get<std::string>();
    const std::string message = payload.at("message").get<std::string>();
    const std::string createdAt = currentTimestamp();

    Statement stmt(
        db_,
        "INSERT INTO community_posts (author_name, zone, category, title, message, helpful_count, created_at) "
        "VALUES (?, ?, ?, ?, ?, 0, ?);");
    sqlite3_bind_text(stmt.get(), 1, author.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 2, zone.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 3, category.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 4, title.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 5, message.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt.get(), 6, createdAt.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_step(stmt.get());

    const auto id = sqlite3_last_insert_rowid(db_);
    recordActivityUnlocked("community_post", title);

    return {
        {"id", id},
        {"author_name", author},
        {"zone", zone},
        {"category", category},
        {"title", title},
        {"message", message},
        {"helpful_count", 0},
        {"created_at", createdAt},
    };
}

std::optional<nlohmann::json> Database::incrementCommunityPostHelpful(int id) {
    std::lock_guard<std::mutex> lock(mutex_);
    Statement updateStmt(
        db_,
        "UPDATE community_posts SET helpful_count = helpful_count + 1 WHERE id = ?;");
    sqlite3_bind_int(updateStmt.get(), 1, id);
    sqlite3_step(updateStmt.get());

    if (sqlite3_changes(db_) == 0) {
        return std::nullopt;
    }

    Statement selectStmt(
        db_,
        "SELECT id, helpful_count FROM community_posts WHERE id = ?;");
    sqlite3_bind_int(selectStmt.get(), 1, id);
    if (sqlite3_step(selectStmt.get()) == SQLITE_ROW) {
        return nlohmann::json{
            {"id", sqlite3_column_int(selectStmt.get(), 0)},
            {"helpful_count", sqlite3_column_int(selectStmt.get(), 1)},
        };
    }
    return std::nullopt;
}

}  // namespace flooda
