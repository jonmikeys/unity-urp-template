# {{title}}

Related: [[feature-name/01 Architecture|Architecture]], [[dependencies/README|Dependencies]]

One paragraph: what this feature is, in plain words, and why it exists. Issue #000.

## Mental model

An analogy or a numbered walkthrough that someone new to the feature can hold in their head.

1. **Foo.** What the first piece is and does.
2. **Bar.** How it hands off to the next piece.
3. **Fizz.** What the user or the game sees as a result.

## Flow

Delete this section if the flow is clearer in words.

```mermaid
sequenceDiagram
    participant F as Foo
    participant B as Bar
    F->>B: does something
    B-->>F: returns a result
```

## Entry points

| What | Class | File |
|---|---|---|
| Short description | `FooController` | `Assets/Scripts/Runtime/Foo/FooController.cs` |

## Notes

- [[feature-name/01 Architecture|Architecture]]: components, lifetimes, data flow, design rules.
- [[feature-name/02 Usage|Usage]]: setup, how to use and extend it, examples.
- [[feature-name/03 Troubleshooting|Troubleshooting]]: symptoms, error codes, fixes.

## Limitations

- **Short name.** What doesn't work yet, and the follow-up issue (#000).
