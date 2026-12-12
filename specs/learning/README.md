# TLA+ learning examples

Run the counter example from this directory:

```bash
java -cp ../../tools/tla2tools.jar tlc2.TLC -config counter.cfg counter
```

This model demonstrates:

- a state variable and an initial state;
- enabled and disabled actions;
- stuttering transitions;
- an invariant;
- an eventually property;
- weak fairness.
