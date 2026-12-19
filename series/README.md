# Rattle by Example · Watch and run

The ten examples follow one question. Which facts must a caller establish, and what does the function promise in return?

## Run the lessons

Use a separate x86-64 Linux environment with AVX2, Bash, Git, Python 3 and the [pinned Rattle build prerequisites](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/README.md#building-from-source). Allow 32 GiB and several hours for the initial build. Use trusted sources for this experimental compiler.

From the folder containing this README, run the following in an isolated workspace.

```bash
git clone https://github.com/anthropics/rattle.git
git -C rattle checkout --detach 3237c1496bb7566637d2bacf51c67d8c984d4e56
(cd rattle/antt && rustup target add x86_64-unknown-linux-musl)
(cd rattle/rattle && ./bootstrap.sh)
bash verify.sh "$PWD/rattle"
```

With an existing build at that revision, pass its outer checkout directory to verify.sh. The script copies the examples into the upstream examples directory. Different existing files stop the script. If a different compiler revision produces a different witness, compare the actual return goal and assumptions before drawing conclusions.

## What to expect

| Episode | Directory | Expected behaviour |
|---|---|---|
| 1–2 | b2hn_good | Pass. Equality with 255 is allowed. |
| 1–2 | b2hn_bad | Fail. At 254 the returned 255 violates the strict bound. |
| 3 | b2hn_weak | Pass. Zero satisfies the weak bound. |
| 3 | b2hn_wrong | Fail. Zero does not equal the successor of zero. |
| 3 | b2hn_exact | Pass. Return the successor under the original precondition. |
| 4 | b2hn_narrow | Pass. Exclude the input 254. |
| 4 | b2hn_caller | Fail. The caller can still forward 254 on line 14. |
| 4 | b2hn_guard | Pass. Propagate the stricter entry condition. |
| 5 | b2hn_over | Fail. A full venue admits a request for one more ticket. |
| 5 | b2hn_seats | Pass. Require the request to fit the remaining space. |

Open src/lib.rt inside a directory to follow its source. After the wrapper copies the files, run a single example from the inner rattle directory with `bazel build //examples/b2hn_seats`. The four intentional failures demonstrate how to read diagnostics. The wrapper only succeeds when all expected results match.

## Without the toolchain

Run `python3 count.py` to enumerate the booking model independently. Among 10,201 pairs, 5,050 exceed capacity under the original rules. The new rules admit 5,151 pairs, none over capacity. This arithmetic check is separate from the Rattle proofs.

Try changing the venue size to 80. What happens to an empty request at a full venue? Decide which behaviour you need before adding another requirement. Concurrent updates and persistence lie outside this single-call model.

Read the [contract guide](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/GUIDE.md#contracts) and the [scope of the guarantees](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL.md).
