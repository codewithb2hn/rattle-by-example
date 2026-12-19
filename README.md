# Rattle by Example

[Watch the YouTube Short](https://youtube.com/shorts/640B_2d6VQc)

What changes when you replace ≤ with < in a function contract? Both versions add one to an unsigned byte. Only one can keep its promise for every allowed input.

Start with [the working function](01-contracts/examples/b2hn_good/src/lib.rt), then compare [the stricter contract](01-contracts/examples/b2hn_bad/src/lib.rt). The two source files differ by one symbol.

| Input | Result | result ≤ 255 | result < 255 |
| --- | --- | --- | --- |
| 253 | 254 | true | true |
| 254 | 255 | true | false |

The caller must establish `x < 255`. The input 255 is excluded. The result 255 is possible. The upper bound alone would also allow a function that always returns zero, so it does not specify the exact answer.

## Rattle video series

[Watch the Rattle playlist](https://www.youtube.com/playlist?list=PLFJ-Qnj3IhtY)

Follow the [setup and verification guide](series/README.md) to run all ten examples. Six should pass and four should produce specific counterexamples.

| Lesson | Source and commands |
| --- | --- |
| [01 · What is Rattle?](https://youtu.be/UC-sH4eJNhU) | [Inclusive bound](series/b2hn_good/src/lib.rt) · [Strict bound](series/b2hn_bad/src/lib.rt) |
| [02 · Build Rattle on Linux](https://youtu.be/ZAM6AQxuNkQ) | [Setup](series/README.md#run-the-lessons) · [First checks](01-contracts/check.sh) |
| [03 · How a broken counter passes](https://youtu.be/URzea32WLnE) | [Weak contract](series/b2hn_weak/src/lib.rt) · [Broken counter](series/b2hn_wrong/src/lib.rt) · [Exact successor](series/b2hn_exact/src/lib.rt) |
| [04 · Read a failed proof](https://youtu.be/h5Wk-_zZM1g) | [Narrow inputs](series/b2hn_narrow/src/lib.rt) · [Failing caller](series/b2hn_caller/src/lib.rt) · [Corrected caller](series/b2hn_guard/src/lib.rt) |
| [05 · Prevent overbooking](https://youtu.be/xjlr5VWbNZk) | [Overbooking](series/b2hn_over/src/lib.rt) · [Seat counter](series/b2hn_seats/src/lib.rt) · [Python cross-check](series/count.py) |

## Run the two checks

Rattle is [Anthropic’s research preview](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56). Use a local x86-64 Linux environment with AVX2. Follow the [build prerequisites](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/README.md#getting-started), including Rustup, GCC, GNU tools and Bazelisk as `bazel`. Allow 32 GiB of memory and several hours for the initial bootstrap. Use the research toolchain only with trusted examples.

From a fresh working directory, run

```bash
git clone https://github.com/codewithb2hn/rattle-by-example.git
git clone https://github.com/anthropics/rattle.git
git -C rattle checkout --detach 3237c1496bb7566637d2bacf51c67d8c984d4e56
(cd rattle/antt && rustup target add x86_64-unknown-linux-musl)
(cd rattle/rattle && ./bootstrap.sh)
bash rattle-by-example/01-contracts/check.sh "$PWD/rattle"
```

If you already have that revision built, run the last line with the path to your Anthropic checkout. The script adds two example directories, checks each target and refuses to overwrite different files.

The first build should succeed. The second should fail during the proof of the return condition on line 6. Look for the counterexample at `known.args.x` equal to 254. The wrapper succeeds only when **both** outcomes match. [Recorded output](01-contracts/run.json) includes excerpts, the revision and the hash of our local compiler.

Read [the contract guide](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/GUIDE.md#contracts) for the meaning of each clause.

Code with B2HN
