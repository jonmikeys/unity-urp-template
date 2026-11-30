# {{title}}

Related: [[feature-name/README|Feature name]], [[feature-name/02 Usage|Usage]], [[feature-name/03 Troubleshooting|Troubleshooting]]

## Components and lifetimes

| Component | Lives in | Lifetime | Responsibility |
|---|---|---|---|
| `Foo` | Scene `Bar` | Scene | What it owns and does |
| `FooService` | Project scope | Persistent | What it owns and does |

## Data flow

How data and events move between the components. Use a Mermaid diagram when it helps.

```mermaid
flowchart LR
    Foo --> Bar --> Fizz
```

## Design rules

- Rules a change must not break, and why each exists.

## Extension points

- Where new behavior plugs in, and what it must implement.
