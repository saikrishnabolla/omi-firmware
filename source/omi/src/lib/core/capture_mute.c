#include "capture_mute.h"

#include <zephyr/logging/log.h>

#include "mic.h"
#include "settings.h"
#ifdef CONFIG_OMI_ENABLE_OFFLINE_STORAGE
#include "sd_card.h"
#endif

LOG_MODULE_REGISTER(capture_mute, CONFIG_LOG_DEFAULT_LEVEL);

void capture_mute_apply_runtime(void)
{
#ifdef CONFIG_OMI_ENABLE_OFFLINE_STORAGE
    sd_write_pause(capture_mute_is_set());
#endif
}

static volatile bool live_only_active;

void capture_mute_set_live_only(bool live_only)
{
    live_only_active = live_only && capture_mute_is_set();
    LOG_INF("Live-only %s", live_only_active ? "on" : "off");
    if (live_only_active) {
        mic_wake();
    }
}

bool capture_mute_live_only(void)
{
    return live_only_active && capture_mute_is_set();
}

bool capture_mute_should_tx(void)
{
    return !capture_mute_is_set() || live_only_active;
}

int capture_mute_set(bool muted)
{
    live_only_active = false;
    int err = app_settings_save_muted(muted ? 1U : 0U);
    if (err) {
        LOG_ERR("Failed to persist mute=%u (err %d)", muted ? 1U : 0U, err);
    } else {
        LOG_INF("Capture mute %s", muted ? "set" : "cleared");
    }
    capture_mute_apply_runtime();
    return err;
}

bool capture_mute_is_set(void)
{
    return app_settings_get_muted() != 0;
}

bool capture_mute_should_capture(void)
{
    /* Issue #5054: muted devices must not store or TX, even when BLE drops. */
    return !capture_mute_is_set();
}
