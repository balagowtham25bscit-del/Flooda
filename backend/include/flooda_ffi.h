#pragma once

#ifdef __cplusplus
extern "C" {
#endif

#if defined(__GNUC__) || defined(__clang__)
#define FLOODA_EXPORT __attribute__((visibility("default"))) __attribute__((used))
#else
#define FLOODA_EXPORT
#endif

FLOODA_EXPORT const char* flooda_init(const char* db_path);
FLOODA_EXPORT const char* flooda_get_alerts(const char* severity);
FLOODA_EXPORT const char* flooda_get_shelters(int only_open, int only_medical);
FLOODA_EXPORT const char* flooda_get_checklist(void);
FLOODA_EXPORT const char* flooda_update_checklist_item(
    const char* id,
    int is_completed);
FLOODA_EXPORT const char* flooda_reset_checklist(const char* mode);
FLOODA_EXPORT const char* flooda_get_articles(
    const char* query,
    const char* category,
    const char* phase);
FLOODA_EXPORT const char* flooda_get_community_posts(const char* category);
FLOODA_EXPORT const char* flooda_create_community_post(const char* json_payload);
FLOODA_EXPORT const char* flooda_increment_helpful(int id);
FLOODA_EXPORT const char* flooda_submit_incident(const char* json_payload);
FLOODA_EXPORT const char* flooda_submit_sos(const char* json_payload);
FLOODA_EXPORT const char* flooda_get_activity(void);
FLOODA_EXPORT const char* flooda_log_activity(
    const char* action_type,
    const char* detail);
FLOODA_EXPORT void flooda_free_string(const char* ptr);

#ifdef __cplusplus
}
#endif
