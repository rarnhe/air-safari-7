#include "mbedtls/platform_time.h"

#ifdef __APPLE__
#include <mach/mach_time.h>
#include <pthread.h>

static mach_timebase_info_data_t gAirVoiceMbedTimebase;
static pthread_once_t gAirVoiceMbedTimebaseOnce = PTHREAD_ONCE_INIT;

static void AirVoiceInitMbedTimebase(void) {
    mach_timebase_info(&gAirVoiceMbedTimebase);
}

mbedtls_ms_time_t mbedtls_ms_time(void) {
    pthread_once(&gAirVoiceMbedTimebaseOnce, AirVoiceInitMbedTimebase);
    if (gAirVoiceMbedTimebase.denom == 0) {
        return 0;
    }
    uint64_t ticks = mach_absolute_time();
    uint64_t denom = gAirVoiceMbedTimebase.denom;
    uint64_t numer = gAirVoiceMbedTimebase.numer;
    uint64_t ns = (ticks / denom) * numer + ((ticks % denom) * numer) / denom;
    return (mbedtls_ms_time_t)(ns / 1000000ULL);
}
#else
#include <time.h>

mbedtls_ms_time_t mbedtls_ms_time(void) {
    struct timespec tv;
    if (clock_gettime(CLOCK_MONOTONIC, &tv) != 0) {
        return 0;
    }
    return (mbedtls_ms_time_t)tv.tv_sec * 1000 + (mbedtls_ms_time_t)(tv.tv_nsec / 1000000L);
}
#endif
