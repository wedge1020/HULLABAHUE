/* sim.c -- plays many games of one bag of pieces and prints what happens:
   sim GAMES PAIRS SLOPPY "bag" GLASS   bag: kinds, e.g. 1 1 2 2 4 4; GLASS: pieces of glass every eight pairs
   SLOPPY 0 always takes the best landing; otherwise a random error of that size is added. */
#include "rules.h"
static unsigned rs = 1; static int rnd(int n) { rs = rs * 1103515245u + 12345u; return (rs >> 16) % n; }
static double value(const Tank *t, int c, int r, int a, int b, int sloppy) {
    Tank u = *t; if (!drop(&u, c, r, a, b)) return -1e9; Found F = {0}; 
    double v = 0; for (int i = 0; i < N; i++) if (u.g[i] && u.g[i] != t->g[i]) { int row = i / W; v += row * 3; if (row < 4) v -= 60; if (i % W == 2 && row < 6) v -= 40;
        for (int d = 0; d < 4; d++) { int j = nb(i, d); if (j >= 0 && u.g[j]) v += u.g[j] == u.g[i] ? 10 : (u.g[j] | u.g[i]) == u.g[j] ? 2 : -2; } }
    int k = resolve(&u, &F); v += F.cells * 8 + k * 12;
    return v + (sloppy ? rnd(sloppy) : 0);
}
int main(int c, char **v) {
    int G = atoi(v[1]), P = atoi(v[2]), sl = atoi(v[3]), bag[64], nb_ = 0, air = atoi(v[5]); for (char *s = strtok(v[4], " "); s; s = strtok(0, " ")) bag[nb_++] = atoi(s);
    long lost = 0, pairs = 0, stars = 0, cells = 0, cnt[10] = {0}, hist[12] = {0}; int fills = 0; double h = 0;
    for (int g = 0; g < G; g++) { rs = g * 7919 + 5; Tank t = {0}; int o[64], op = nb_; int p; 
        for (p = 0; p < P; p++) { int q[2]; for (int z = 0; z < 2; z++) { if (op == nb_) { memcpy(o, bag, sizeof o); for (int i = nb_ - 1; i > 0; i--) { int k = rnd(i + 1), x = o[i]; o[i] = o[k]; o[k] = x; } op = 0; } q[z] = o[op++]; }
            if (p % 8 == 7) { int s = rnd(6); for (int z = 0; z < air; z++) { int i = (s + z) % 6; if (!t.g[i]) t.g[i] = GLASS; } settle(&t); }
            if (t.g[14] || t.g[15]) { lost++; break; }
            double bv = -1e8; int bc = 2, br = 1; for (int r = 0; r < 4; r++) for (int c = 0; c < 6; c++) { double x = value(&t, c, r, q[0], q[1], sl); if (x > bv) { bv = x; bc = c; br = r; } }
            drop(&t, bc, br, q[0], q[1]); Found F = {0}; int k = resolve(&t, &F); hist[k > 11 ? 11 : k]++; stars += F.stars; cells += F.cells; for (int i = 0; i < 10; i++) cnt[i] += F.count[i];
            for (int i = 0; i < N; i++) h += t.g[i] != 0; fills++; pairs++; } }
    printf("lost %ld/%d  pairs/game %.0f  mean fill %.0f/66  stars/10p %.1f | chain:", lost, G, (double)pairs / G, h / fills, stars * 10. / pairs);
    for (int i = 1; i < 12; i++) printf(" %ld", hist[i]); printf(" | per 10 pairs R%.1f Y%.1f O%.1f B%.1f P%.1f G%.1f ink%.1f\n", cnt[1]*10./pairs, cnt[2]*10./pairs, cnt[3]*10./pairs, cnt[4]*10./pairs, cnt[5]*10./pairs, cnt[6]*10./pairs, cnt[9]*10./pairs);
}
