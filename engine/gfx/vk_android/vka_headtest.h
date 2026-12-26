// The first part's test (vka_exec.c DM_VK_FIRST_PART, vka_perf.c head_tick; DM_VK_FIRST_PART_AB=<seconds>): the switch goes on and off by itself every that many
// seconds while the game runs, so one session compares both in the same scenes. Only frames of play count: enough draws, no hitch, and none of the first after a turn,
// whose work began before it. A frame's GPU times come VKHT_LATE frames after it. Free of Android and Vulkan for the unit test (engine/host/tests/t_android_headtest.c)
#ifndef VKA_HEADTEST_H
#define VKA_HEADTEST_H
#include <stdint.h>

enum { VKHT_RING = 32, VKHT_LATE = 10, VKHT_SETTLE = 12, VKHT_DRAWS = 500 };
#define VKHT_HITCH_MS 60.0
typedef struct { uint64_t n, ngpu; double ms, gpu_ms, span_ms, sync_ms, event_ms; } vkht_sum;   // sums over the counted frames, and over those with GPU times
typedef struct {
    int on, settle;                 // the switch now; frames left that do not count
    uint64_t t_turn;                // when it last turned (ns)
    uint64_t frame[VKHT_RING]; int8_t side[VKHT_RING];   // which side a frame counted for (-1: not counted)
    vkht_sum s[2];
} vkht;

// A frame presented at now: how long it took, its draws, and the time the game's threads spent asking for a sync and an event. Returns the switch for the next frame
static inline int vkht_frame(vkht *h, uint64_t now, uint64_t turn_ns, uint64_t f, double ms, uint64_t draws, double sync_ms, double event_ms) {
    if (!h->t_turn) { h->t_turn = now; h->settle = VKHT_SETTLE; }
    int counts = !h->settle && draws >= VKHT_DRAWS && ms > 0 && ms < VKHT_HITCH_MS;
    if (h->settle) h->settle--;
    h->frame[f % VKHT_RING] = f; h->side[f % VKHT_RING] = (int8_t)(counts ? h->on : -1);
    if (counts) { vkht_sum *s = &h->s[h->on]; s->n++; s->ms += ms; s->sync_ms += sync_ms; s->event_ms += event_ms; }
    if (now - h->t_turn >= turn_ns) { h->t_turn = now; h->on = !h->on; h->settle = VKHT_SETTLE; }
    return h->on;
}
static inline void vkht_gpu(vkht *h, uint64_t f, double gpu_ms, double span_ms) {   // frame f's GPU times, once they are in
    if (h->frame[f % VKHT_RING] != f || h->side[f % VKHT_RING] < 0 || !(gpu_ms > 0) || !(span_ms > 0)) return;
    vkht_sum *s = &h->s[h->side[f % VKHT_RING]]; s->ngpu++; s->gpu_ms += gpu_ms; s->span_ms += span_ms;
}
static inline double vkht_mean(double sum, uint64_t n) { return n ? sum / (double)n : 0; }
#endif
