# Presentations

This section documents the [`Presentation`](@ref Semigroups.Presentation) and
[`InversePresentation`](@ref Semigroups.InversePresentation) types, the
namespace of helper free functions that operate on them, and the catalog of
standard example presentations provided by
`libsemigroups::presentation::examples`.

Both types are parameterised by the word type `W`: `Vector{Int}` (1-based
letter indices) or `String` (ASCII letters). `InversePresentation{W}` is a
subtype of `Presentation{W}`.

## Contents

| Page                                           | Description                                                    |
| ---------------------------------------------- | -------------------------------------------------------------- |
| [Presentation](presentation.md)                | The main `Presentation{W}` type.                               |
| [InversePresentation](inverse-presentation.md) | `InversePresentation{W}` with per-generator inverses.          |
| [Helper functions](helpers.md)                 | Free functions in `presentation::*`.                           |
| [Examples](examples.md)                        | Standard presentations (symmetric group, partition monoid, ...). |
