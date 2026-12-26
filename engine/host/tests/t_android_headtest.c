// t_android_headtest: the first part's test (vka_headtest.h): the switch turns on time, both sides get their own frames and GPU times, and menus, hitches and the
// frames after a turn do not count
#include "../../gfx/vk_android/vka_headtest.h"
#include <assert.h>
#include <math.h>
#include <stdio.h>

int main(void) {
    vkht h = {0}; uint64_t now = 1, turn = 1000000000ull; int on = 0; long turns = 0;
    for (uint64_t f = 1; f <= 6000; f++) {
        double ms = on ? 18 : 20; uint64_t draws = 1000;
        if (f % 100 == 0) ms = 300;            // a hitch
        if (f > 3000 && f <= 4000) draws = 60;  // a menu
        now += (uint64_t)(ms * 1e6);
        int was = on; on = vkht_frame(&h, now, turn, f, ms, draws, 2, 1); turns += on != was;
        if (f > VKHT_LATE) { uint64_t g = f - VKHT_LATE; int s = h.side[g % VKHT_RING]; vkht_gpu(&h, g, 15, s == 1 ? 16.5 : 18.5); }
    }
    assert(turns > 80);
    for (int k = 0; k < 2; k++) {
        const vkht_sum *s = &h.s[k];
        assert(s->n > 1000 && s->n < 2500 && s->ngpu > s->n - 40 && s->ngpu <= s->n);
        assert(fabs(vkht_mean(s->ms, s->n) - (k ? 18 : 20)) < 1e-6);           // no hitch, no frame of the other side
        assert(fabs(vkht_mean(s->span_ms, s->ngpu) - (k ? 16.5 : 18.5)) < 1e-6);
        assert(fabs(vkht_mean(s->sync_ms, s->n) - 2) < 1e-6 && fabs(vkht_mean(s->event_ms, s->n) - 1) < 1e-6);
    }
    vkht_sum was = h.s[0]; vkht_gpu(&h, 1, 99, 99);                            // a frame the ring no longer holds
    assert(h.s[0].ngpu == was.ngpu && vkht_mean(1, 0) == 0);
    printf("t_android_headtest: ok\n");
    return 0;
}
