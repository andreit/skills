#!/usr/bin/env python3
"""sample-size.py — sample-size and margin-of-error calculator (stdlib only).

Two modes:

  Size for a target MoE (default):
    sample-size.py --moe 0.05 [--ci 0.95] [--p 0.5] [--population N]

  MoE for a given sample size:
    sample-size.py --moe-from-n --n 400 [--ci 0.95] [--p 0.5] [--population N]

Notes:
  - For proportions; uses the normal approximation with z from --ci.
  - p defaults to 0.5 (conservative / max variance).
  - --population applies finite-population correction (FPC). Omit for "large
    / unknown" populations.
  - --ci accepts 0.90, 0.95, 0.99 (others use the inverse-normal approximation).

Examples:
  sample-size.py --moe 0.05                       # n for ±5% at 95% CL, p=0.5
  sample-size.py --moe 0.03 --ci 0.95             # n for ±3% at 95% CL
  sample-size.py --moe 0.05 --population 50000    # with FPC
  sample-size.py --moe-from-n --n 400             # achieved MoE for n=400
"""
from __future__ import annotations

import argparse
import math
import sys


def z_for_ci(ci: float) -> float:
    """Return the z-score for a two-sided confidence level.

    Uses table values for common CLs, otherwise an Acklam-style inverse
    normal approximation."""
    table = {
        0.80: 1.2816,
        0.85: 1.4395,
        0.90: 1.6449,
        0.95: 1.9600,
        0.98: 2.3263,
        0.99: 2.5758,
    }
    if ci in table:
        return table[ci]
    if not 0 < ci < 1:
        raise SystemExit(f"error: --ci must be between 0 and 1 (got {ci})")
    # Two-tailed: solve for z s.t. P(-z < Z < z) = ci  ⇒  z = Φ^-1((1+ci)/2)
    p = (1 + ci) / 2
    # Acklam's approximation (truncated form)
    # https://web.archive.org/web/20150910044759/http://home.online.no/~pjacklam/notes/invnorm/
    a = [-3.969683028665376e+01,  2.209460984245205e+02,
         -2.759285104469687e+02,  1.383577518672690e+02,
         -3.066479806614716e+01,  2.506628277459239e+00]
    b = [-5.447609879822406e+01,  1.615858368580409e+02,
         -1.556989798598866e+02,  6.680131188771972e+01,
         -1.328068155288572e+01]
    c = [-7.784894002430293e-03, -3.223964580411365e-01,
         -2.400758277161838e+00, -2.549732539343734e+00,
          4.374664141464968e+00,  2.938163982698783e+00]
    d = [ 7.784695709041462e-03,  3.224671290700398e-01,
          2.445134137142996e+00,  3.754408661907416e+00]
    plow = 0.02425
    phigh = 1 - plow
    if p < plow:
        q = math.sqrt(-2 * math.log(p))
        return (((((c[0]*q+c[1])*q+c[2])*q+c[3])*q+c[4])*q+c[5]) / \
               ((((d[0]*q+d[1])*q+d[2])*q+d[3])*q+1)
    if p <= phigh:
        q = p - 0.5
        r = q * q
        return (((((a[0]*r+a[1])*r+a[2])*r+a[3])*r+a[4])*r+a[5]) * q / \
               (((((b[0]*r+b[1])*r+b[2])*r+b[3])*r+b[4])*r+1)
    q = math.sqrt(-2 * math.log(1 - p))
    return -(((((c[0]*q+c[1])*q+c[2])*q+c[3])*q+c[4])*q+c[5]) / \
            ((((d[0]*q+d[1])*q+d[2])*q+d[3])*q+1)


def n_for_moe(moe: float, ci: float, p: float, population: int | None) -> int:
    z = z_for_ci(ci)
    n0 = (z * z * p * (1 - p)) / (moe * moe)
    if population and population > 0:
        n = n0 / (1 + ((n0 - 1) / population))
    else:
        n = n0
    return int(math.ceil(n))


def moe_for_n(n: int, ci: float, p: float, population: int | None) -> float:
    z = z_for_ci(ci)
    if population and population > 0 and n < population:
        fpc = (population - n) / (population - 1)
    else:
        fpc = 1.0
    var = p * (1 - p) / n * fpc
    return z * math.sqrt(var)


def parse_args() -> argparse.Namespace:
    ap = argparse.ArgumentParser(
        description="Sample-size / margin-of-error calculator (stdlib only).",
    )
    ap.add_argument("--moe", type=float, help="target margin of error, e.g. 0.05 for ±5%%")
    ap.add_argument("--moe-from-n", action="store_true",
                    help="invert: compute MoE given --n")
    ap.add_argument("--n", type=int, help="sample size (with --moe-from-n)")
    ap.add_argument("--ci", type=float, default=0.95,
                    help="confidence level (default 0.95)")
    ap.add_argument("--p", type=float, default=0.5,
                    help="expected proportion (default 0.5 = max variance)")
    ap.add_argument("--population", type=int, default=None,
                    help="finite population size for FPC (omit if large/unknown)")
    return ap.parse_args()


def main() -> int:
    args = parse_args()

    if not 0 < args.p < 1:
        print("error: --p must be strictly between 0 and 1", file=sys.stderr)
        return 2

    if args.moe_from_n:
        if not args.n or args.n <= 0:
            print("error: --n must be a positive integer with --moe-from-n", file=sys.stderr)
            return 2
        moe = moe_for_n(args.n, args.ci, args.p, args.population)
        print(f"n             = {args.n}")
        print(f"CI            = {args.ci:.0%}")
        print(f"p             = {args.p}")
        if args.population:
            print(f"population    = {args.population} (FPC applied)")
        print(f"margin of err = ±{moe:.4f}  (±{moe * 100:.2f}%)")
        return 0

    if not args.moe or args.moe <= 0 or args.moe >= 1:
        print("error: --moe must be > 0 and < 1 (e.g. 0.05 for ±5%)", file=sys.stderr)
        return 2

    n = n_for_moe(args.moe, args.ci, args.p, args.population)
    print(f"target MoE    = ±{args.moe:.4f}  (±{args.moe * 100:.2f}%)")
    print(f"CI            = {args.ci:.0%}")
    print(f"p             = {args.p}")
    if args.population:
        print(f"population    = {args.population} (FPC applied)")
    print(f"required n    = {n}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
