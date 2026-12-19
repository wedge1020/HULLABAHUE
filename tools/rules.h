/* rules.h -- the rules of HULLABAHUE in C, the same as src/rules.lua.
   Used by sim.c (how hard is a stage?) and solve.c (the puzzle boards).

   A gem is a set of paints: 1 red, 2 yellow, 4 blue, so 3 orange, 5 purple,
   6 green and 7, all three, a star. 8 is clear glass (no paint yet), 9 is ink.
   - three or more touching gems of one color (1..6) burst;
   - a burst splashes: every group of gems beside it gets the paint added (glass too, ink never);
   - a star beside a burst goes off and clears its row and its column, ink too;
     a star in the way of a beam goes off as well. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define W 6
#define H 13
#define N (W*H)
#define STAR 7
#define GLASS 8
#define INK 9
#ifndef NEED
#define NEED 3
#endif
typedef struct { unsigned char g[N]; } Tank;
typedef struct { int groups, cells, stars, painted, count[10]; } Found;   /* count: what left, by kind */

static int nb(int i, int d) {            /* up, down, left, right; -1 outside */
    if (d == 0) return i >= W ? i - W : -1;
    if (d == 1) return i < N - W ? i + W : -1;
    if (d == 2) return i % W ? i - 1 : -1;
    return i % W < W - 1 ? i + 1 : -1;
}
static void settle(Tank *t) {
    for (int c = 0; c < W; c++) {
        int w = N - W + c;
        for (int i = w; i >= 0; i -= W) if (t->g[i]) { int g = t->g[i]; t->g[i] = 0; t->g[w] = g; w -= W; }
    }
}
/* one step; returns the number of groups that burst */
static int step(Tank *t, Found *F) {
    unsigned char used[N] = {0}, seen[N] = {0}; int ng = 0, S[N], ns = 0;
    for (int i0 = 0; i0 < N; i0++) {
        int c = t->g[i0]; if (c < 1 || c > 6 || seen[i0]) continue;
        int L[N], n = 1; L[0] = i0; seen[i0] = 1;
        for (int h = 0; h < n; h++) for (int d = 0; d < 4; d++) { int j = nb(L[h], d); if (j >= 0 && !seen[j] && t->g[j] == c) { seen[j] = 1; L[n++] = j; } }
        if (n >= NEED) { ng++; for (int h = 0; h < n; h++) used[L[h]] = 1; }
    }
    if (!ng) return 0;
    Tank o = *t;
    for (int i = 0; i < N; i++) if (o.g[i] == STAR) for (int d = 0; d < 4; d++) { int j = nb(i, d); if (j >= 0 && used[j] == 1 && !used[i]) { used[i] = 2; S[ns++] = i; } }
    for (int h = 0; h < ns; h++) for (int i = 0; i < N; i++) if (o.g[i] && !used[i] && (i / W == S[h] / W || i % W == S[h] % W)) { used[i] = 3; if (o.g[i] == STAR) { used[i] = 2; S[ns++] = i; } }
    for (int i = 0; i < N; i++) if (o.g[i]) {
        if (used[i]) { if (F) { F->count[o.g[i]]++; F->cells++; } t->g[i] = 0; }
    }
    /* the splash runs through the whole group it touches */
    memset(seen, 0, N);
    for (int i0 = 0; i0 < N; i0++) {
        int c = o.g[i0]; if (!c || c == INK || c == STAR || used[i0] || seen[i0]) continue;
        int L[N], n = 1, add = 0; L[0] = i0; seen[i0] = 1;
        for (int h = 0; h < n; h++) for (int d = 0; d < 4; d++) { int j = nb(L[h], d); if (j < 0) continue;
            if (used[j] == 1) add |= o.g[j]; else if (!used[j] && !seen[j] && o.g[j] == c) { seen[j] = 1; L[n++] = j; } }
        int c2 = (c == GLASS ? 0 : c) | add;
        if (add && c2 != c) { if (F) F->painted += n; for (int h = 0; h < n; h++) t->g[L[h]] = c2; }
    }
    if (F) { F->groups += ng; F->stars += ns; }
    return ng;
}
static int resolve(Tank *t, Found *F) { int c = 0; settle(t); while (step(t, F)) { c++; settle(t); } return c; }
/* rot: where the second half is: 0 above, 1 right, 2 below, 3 left of the first */
static int drop(Tank *t, int c, int rot, int a, int b) {
    int c2 = c + (rot == 1) - (rot == 3);
    if (c2 < 0 || c2 >= W) return 0;
    if (rot == 2) { int x = a; a = b; b = x; }
    int i = c; if (t->g[i]) return 0; while (i + W < N && !t->g[i + W]) i += W; t->g[i] = a;
    i = c2; if (t->g[i]) return 0; while (i + W < N && !t->g[i + W]) i += W; t->g[i] = b; return 1;
}
