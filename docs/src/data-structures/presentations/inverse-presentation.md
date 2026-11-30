# The InversePresentation type

This page documents the type
[`InversePresentation`](@ref Semigroups.InversePresentation), a
[`Presentation`](@ref Semigroups.Presentation) equipped with per-generator
inverses.

`InversePresentation{W}` is a subtype of `Presentation{W}`, where `W` is
`Vector{Int}` (1-based letter indices) or `String` (ASCII letters), so every
function on the [Presentation](presentation.md) page, and every algorithm that
takes a presentation, also accepts an inverse presentation. The functions
below additionally read or set the inverses.

```@docs
Semigroups.InversePresentation
```

## Contents

| Function                                                                                                             | Description                                                            |
| -------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| [`set_inverses!`](@ref Semigroups.set_inverses!(::InversePresentation, ::AbstractVector{<:Integer}))                 | Set the inverses, one per generator.                                   |
| [`inverses`](@ref Semigroups.inverses(::InversePresentation))                                                        | Return the inverses as a `W`.                                          |
| [`inverse_of`](@ref Semigroups.inverse_of(::InversePresentation, ::Integer))                                         | Return the inverse of a given letter.                                  |
| [`throw_if_bad_alphabet_rules_or_inverses`](@ref Semigroups.throw_if_bad_alphabet_rules_or_inverses(::InversePresentation)) | Validate the alphabet, rules, and inverses jointly.                    |

## Full API

```@docs
Semigroups.set_inverses!(::InversePresentation, ::AbstractVector{<:Integer})
Semigroups.inverses(::InversePresentation)
Semigroups.inverse_of(::InversePresentation, ::Integer)
Semigroups.throw_if_bad_alphabet_rules_or_inverses(::InversePresentation)
```
