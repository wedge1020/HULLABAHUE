/* solve.c -- makes the puzzle boards and proves they can be solved.
   solve make SEED [FROM TO]   prints 15 boards, or those FROM to TO - 1 (plays every possible line; minutes)
   solve check       reads boards on stdin, prints winning lines, all lines, longest chain, one solution */
#define NEED 3
#include "rules.h"
#include <math.h>
static unsigned rs = 12345; static int rnd(int n) { rs = rs * 1103515245u + 12345u; return (rs >> 16) % n; }
static int np, pc[8][2]; static long leaves, wins; static int path[8][2], best[8][2], bestv; static Found bestF;
static void play(const Tank *t, int d, int ch, Found F) {
    if (d == np) { leaves++; for (int i = 0; i < N; i++) if (t->g[i]) return; int v = ch * 10 + F.stars * 4 + F.painted; if (!wins++ || v > bestv) { memcpy(best, path, sizeof path); bestv = v; bestF = F; bestF.groups = ch; } return; }
    for (int r = 0; r < 4; r++) { if (pc[d][0] == pc[d][1] && r > 1) break;
        for (int c = 0; c < W; c++) { Tank u = *t; if (!drop(&u, c, r, pc[d][0], pc[d][1])) continue;
            path[d][0] = c; path[d][1] = r; Found G = F; int k = resolve(&u, &G); play(&u, d + 1, k > ch ? k : ch, G); } }
}
static void solve(const Tank *t) { Found F = {0}; leaves = wins = 0; bestv = 0; memset(&bestF, 0, sizeof bestF); play(t, 0, 0, F); }
/* pairs, gems on the board, kinds that fall, kinds on the board, share of lines that should win, what the solution must hold: stars, painted */
typedef struct { int np, nb; const char *fall, *lie; double hit; int stars, painted; } Job;
static const Job J[15] = {
  {2, 5,"12","12",.06,0,2}, {3, 7,"12","12",.015,0,3}, {3, 9,"124","124",.004,0,4},
  {2, 6,"124","1243",.05,1,1}, {3, 9,"124","12435",.01,1,2}, {4,10,"124","12456",.0015,2,3},
  {2, 7,"124","1248",.05,0,2}, {3,10,"124","12488",.01,0,4}, {4,12,"124","1248887",.0015,1,5},
  {2, 7,"123456","123456",.04,0,2}, {3,10,"123456","123456",.008,1,2}, {4,12,"123456","123456",.0012,1,3},
  {2, 7,"124","12479",.03,1,0}, {3,10,"124","1247899",.006,1,1}, {4,13,"1243","12435699",.001,2,2},
};
int main(int argc, char **argv) {
    if (argc > 1 && !strcmp(argv[1], "check")) { int x;
        while (scanf("%d", &np) == 1) { for (int i = 0; i < np; i++) if (scanf("%d %d", &pc[i][0], &pc[i][1]) != 2) return 1;
            Tank t = {0}; for (int i = N - 24; i < N; i++) { if (scanf("%d", &x) != 1) return 1; t.g[i] = x; }
            Tank u = t; int quiet = resolve(&u, 0) == 0 && !memcmp(&u, &t, sizeof t);
            solve(&t); printf("%ld %ld %d %d ", wins, leaves, bestF.groups, quiet); for (int i = 0; i < np; i++) printf("%d %d ", best[i][0], best[i][1]); puts(""); fflush(stdout); }
        return 0; }
    int seed = argc > 2 ? atoi(argv[2]) : 1, from = argc > 4 ? atoi(argv[3]) : 0, to = argc > 4 ? atoi(argv[4]) : 15;
    for (int j = from; j < to; j++) {
        const Job *q = &J[j]; double bs = -1e9; Tank bt = {0}; int bp[8][2], bb[8][2], bc = 0; double bf = 0; np = q->np; rs = seed * 777 + j * 1009; int found = 0;
        int tries = np == 2 ? 40000 : np == 3 ? 2000 : 160;
        for (int n = 0; n < tries; n++) {
            Tank t = {0}; for (int i = 0; i < q->nb; i++) { int c; do c = rnd(W); while (t.g[N - 24 + c]); int a = c; while (a + W < N && !t.g[a + W]) a += W; t.g[a] = q->lie[rnd(strlen(q->lie))] - '0'; }
            Tank u = t; if (resolve(&u, 0)) continue;
            if (q->lie[strlen(q->lie)-1] == '9') { int ink = 0; for (int i = 0; i < N; i++) ink += t.g[i] == INK; if (!ink) continue; }
            for (int i = 0; i < np; i++) for (int z = 0; z < 2; z++) pc[i][z] = q->fall[rnd(strlen(q->fall))] - '0';
            solve(&t); if (!wins || bestF.stars < q->stars || bestF.painted < q->painted) continue; found++;
            double f = (double)wins / leaves, sc = bestF.groups * 1.6 + bestF.stars * .4 - fabs(log(f) - log(q->hit)) * 1.2;
            if (sc > bs) { bs = sc; bt = t; memcpy(bp, pc, sizeof pc); memcpy(bb, best, sizeof best); bf = f; bc = bestF.groups; }
        }
        if (!found) { fprintf(stderr, "board %d: nothing found\n", j); return 1; }
        printf(" (%d, [", j); for (int i = 0; i < np; i++) printf("(%d,%d),", bp[i][0], bp[i][1]); printf("], ["); for (int i = N - 24; i < N; i++) printf("%d,", bt.g[i]);
        printf("], ["); for (int i = 0; i < np; i++) printf("(%d,%d),", bb[i][0], bb[i][1]); printf("], %.5f, %d),\n", bf, bc); fflush(stdout);
    }
}
