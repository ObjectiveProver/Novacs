# Code size

The size of the Novacs source tree after each simplification, counted
as the lines in its tracked text files.  "Other" covers everything
else, such as build files, data files under `etc/` and the ChangeLogs.
"Change" is the change in the total from the previous stage, and
"Since fork" the change from the forked GNU Emacs sources.

| Stage | C | Lisp | Texinfo | Other | Total | Change | Since fork |
|---|--:|--:|--:|--:|--:|--:|--:|
| Forked (32.0.50) | 716,133 | 1,942,585 | 402,643 | 2,001,379 | 5,062,740 | — | — |
| Terminal and Unix only | 418,049 | 1,912,104 | 397,324 | 1,887,234 | 4,614,711 | -8.85% | -8.85% |
| Obsolete libraries removed | 418,049 | 1,873,026 | 392,553 | 1,887,254 | 4,570,882 | -0.95% | -9.72% |
| Games removed | 417,532 | 1,854,790 | 392,391 | 1,886,265 | 4,550,978 | -0.44% | -10.11% |
| ChangeLogs removed | 417,532 | 1,854,758 | 392,366 | 657,351 | 3,322,007 | -27.00% | -34.38% |
| EDT emulation removed | 417,532 | 1,851,330 | 391,427 | 657,360 | 3,317,649 | -0.13% | -34.47% |
| Old terminals removed | 417,532 | 1,850,434 | 391,427 | 657,301 | 3,316,694 | -0.03% | -34.49% |
| Windows and Android leftovers removed | 417,532 | 1,849,895 | 389,012 | 654,881 | 3,311,320 | -0.16% | -34.59% |
| MH-E removed | 417,532 | 1,828,583 | 379,986 | 651,340 | 3,277,441 | -1.02% | -35.26% |
| IRC clients removed | 417,532 | 1,766,538 | 375,613 | 642,486 | 3,202,169 | -2.30% | -36.75% |
| Feed reader removed | 417,532 | 1,758,945 | 374,991 | 642,476 | 3,193,944 | -0.26% | -36.91% |
| Rmail removed | 417,532 | 1,742,112 | 373,057 | 642,486 | 3,175,187 | -0.59% | -37.28% |
| Viper removed | 417,532 | 1,729,000 | 368,487 | 641,729 | 3,156,748 | -0.58% | -37.65% |
| CUA mode removed | 417,532 | 1,725,527 | 368,421 | 641,739 | 3,153,219 | -0.11% | -37.72% |
| Niche language modes removed | 417,532 | 1,673,919 | 366,939 | 639,027 | 3,097,417 | -1.77% | -38.82% |
| PostScript printing removed | 417,532 | 1,647,681 | 366,679 | 638,003 | 3,069,895 | -0.89% | -39.36% |
| Obsolete leftovers removed | 417,532 | 1,623,155 | 364,655 | 638,014 | 3,043,356 | -0.86% | -39.89% |
| Dead version control systems removed | 417,525 | 1,612,051 | 362,786 | 637,201 | 3,029,563 | -0.45% | -40.16% |
| CEDET, Speedbar and niche language modes removed | 412,816 | 1,494,424 | 348,273 | 621,372 | 2,876,885 | -5.04% | -43.18% |
| Niche applications removed | 412,816 | 1,469,195 | 342,815 | 621,155 | 2,845,981 | -1.07% | -43.79% |
| Calc removed | 412,816 | 1,412,505 | 305,741 | 620,471 | 2,751,533 | -3.32% | -45.65% |
| Package manager removed | 412,816 | 1,402,241 | 304,268 | 619,935 | 2,739,260 | -0.45% | -45.89% |
| Grammar installer removed | 412,816 | 1,401,161 | 304,268 | 619,877 | 2,738,122 | -0.04% | -45.92% |
| Org and Calendar removed | 412,816 | 1,197,500 | 299,049 | 541,797 | 2,451,162 | -10.48% | -51.58% |
| Email and web browser removed | 410,419 | 1,033,228 | 252,955 | 537,999 | 2,234,601 | -8.84% | -55.86% |
| Remote files removed | 410,404 | 985,092 | 245,411 | 537,907 | 2,178,814 | -2.50% | -56.96% |
| Bootstrap autoloads regenerated | 410,404 | 975,653 | 245,411 | 537,908 | 2,169,376 | -0.43% | -57.15% |
| Image leftovers removed | 410,404 | 972,277 | 244,665 | 537,921 | 2,165,267 | -0.19% | -57.23% |
| Android test harness removed | 410,404 | 969,270 | 244,665 | 537,510 | 2,161,849 | -0.16% | -57.30% |
| Windows, MS-DOS and Android remnants removed | 410,377 | 967,380 | 244,665 | 537,435 | 2,159,857 | -0.09% | -57.34% |
| Language modes removed | 410,332 | 785,078 | 224,074 | 510,693 | 1,930,177 | -10.63% | -61.87% |
