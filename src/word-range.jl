# Copyright (c) 2026, James W. Swent
#
# Distributed under the terms of the GPL license version 3.

"""
word-range.jl - WordRange wrapper

Lex/shortlex enumeration of words over an alphabet of a given size, bounded
by min/max length and optional first/last bookends. Uses `_word_to_cpp` /
`_word_from_cpp` helpers defined in `order.jl` to convert 1-based Julia
letter indices to/from 0-based C++ letter indices at the boundary.
"""

# ============================================================================
# Type alias
# ============================================================================

"""
    WordRange

An iterable range over words in an alphabet, in a user-selected order.

Configure with [`set_alphabet_size!`](@ref), [`set_min!`](@ref),
[`set_max!`](@ref), [`set_first!`](@ref), [`set_last!`](@ref),
[`set_order!`](@ref), [`set_upper_bound!`](@ref), then iterate with
[`Base.get(::WordRange)`](@ref) / [`next!`](@ref) / [`at_end`](@ref)
or the standard Julia iteration protocol (`for w in r`, `collect(r)`, etc.).

A default-constructed `WordRange` is empty, with alphabet size `0`, order
[`ORDER_SHORTLEX`](@ref), and empty first/last bookends.

# Example
```jldoctest
julia> using Semigroups

julia> r = WordRange();

julia> set_alphabet_size!(r, 2);

julia> set_min!(r, 1);

julia> set_max!(r, 3);

julia> collect(r)
6-element Vector{Vector{Int64}}:
 [1]
 [2]
 [1, 1]
 [1, 2]
 [2, 1]
 [2, 2]
```
"""
const WordRange = LibSemigroups.WordRange

# ============================================================================
# Iteration protocol primitives
# ============================================================================

"""
    Base.get(r::WordRange) -> Vector{Int}

Get the current word from the range.

Returns the current word in a [`WordRange`](@ref) object as a `Vector{Int}`
of 1-based letter indices.
"""
Base.get(r::WordRange) = _word_from_cpp(LibSemigroups.get(r))

"""
    next!(r::WordRange) -> WordRange

Advance the range to the next word (if any).

# See also
- [`at_end`](@ref)
"""
next!(r::WordRange) = (LibSemigroups.next!(r); r)

"""
    at_end(r::WordRange) -> Bool

Check if the range has been exhausted.

Returns `true` if a [`WordRange`](@ref) object is exhausted, and `false`
otherwise.
"""
at_end(r::WordRange) = LibSemigroups.at_end(r)

"""
    size_hint(r::WordRange) -> Int

The possible size of the range.

Returns the number of words in a [`WordRange`](@ref) object if its order is
[`ORDER_SHORTLEX`](@ref). If the order is not shortlex, then the return value
of this function is meaningless.
"""
size_hint(r::WordRange) = Int(LibSemigroups.size_hint(r))

"""
    count(r::WordRange) -> Int

The actual size of the range.

Returns the number of words in a [`WordRange`](@ref) object. If the order is
[`ORDER_SHORTLEX`](@ref) then [`size_hint`](@ref) is used. If the order is not
shortlex then a copy of the range may have to be looped over in order to
compute the return value.
"""
Base.count(r::WordRange) = Int(LibSemigroups.count(r))

"""
    valid(r::WordRange) -> Bool

Return whether the settings have not changed since the last call to
[`next!`](@ref) or [`Base.get(::WordRange)`](@ref).

Other than by calling [`next!`](@ref), the value returned by
[`Base.get(::WordRange)`](@ref) may be altered by a call to any of:
[`set_order!`](@ref), [`set_alphabet_size!`](@ref), [`set_min!`](@ref),
[`set_max!`](@ref), [`set_first!`](@ref), [`set_last!`](@ref),
[`set_upper_bound!`](@ref).

Returns `true` if none of these settings have changed since the last
[`next!`](@ref) or [`Base.get(::WordRange)`](@ref) call, and `false`
otherwise.
"""
valid(r::WordRange) = LibSemigroups.valid(r)

"""
    init!(r::WordRange) -> WordRange

Re-initialize an existing [`WordRange`](@ref) object.

Puts `r` back into the same state as if it had been newly default-constructed.
"""
init!(r::WordRange) = (LibSemigroups.init!(r); r)

# ============================================================================
# Configuration getters and setters
# ============================================================================

"""
    alphabet_size(r::WordRange) -> Int

Return the current number of letters in the alphabet of `r`.
"""
alphabet_size(r::WordRange) = Int(LibSemigroups.alphabet_size(r))

"""
    set_alphabet_size!(r::WordRange, n::Integer) -> WordRange

Set the number of letters in the alphabet of `r` to `n`.

# Arguments
- `n::Integer`: the number of letters.
"""
set_alphabet_size!(r::WordRange, n::Integer) =
    (LibSemigroups.set_alphabet_size!(r, UInt(n)); r)

# first_word / last_word expose the lower/upper bookends of the range.
# Renamed from upstream `first()` / `last()` to avoid colliding with
# Base.first(itr) / Base.last(itr) whose semantics are iteration-based.
"""
    first_word(r::WordRange) -> Vector{Int}

Return the current first word (lower bookend) of `r`.

Returned as a `Vector{Int}` of 1-based letter indices. See
[`set_first!`](@ref) to configure.
"""
first_word(r::WordRange) = _word_from_cpp(LibSemigroups.first(r))

"""
    set_first!(r::WordRange, w::AbstractVector{<:Integer}) -> WordRange

Set the first word (lower bookend) of `r` to `w`.

Performs no checks on its arguments. If `w` contains letters greater than
[`alphabet_size`](@ref), then `r` will be empty. Similarly, if the first word
is greater than the last word with respect to the current order, `r` will be
empty.

# Arguments
- `w::AbstractVector{<:Integer}`: the first word (1-based letter indices).
"""
set_first!(r::WordRange, w::AbstractVector{<:Integer}) =
    (LibSemigroups.set_first!(r, _word_to_cpp(w)); r)

"""
    last_word(r::WordRange) -> Vector{Int}

Return the current one-past-the-last word (upper bookend) of `r`.

Returned as a `Vector{Int}` of 1-based letter indices. See
[`set_last!`](@ref) to configure.
"""
last_word(r::WordRange) = _word_from_cpp(LibSemigroups.last(r))

"""
    set_last!(r::WordRange, w::AbstractVector{<:Integer}) -> WordRange

Set the one-past-the-last word (upper bookend) of `r` to `w`.

Performs no checks on its arguments. If `w` contains letters greater than
[`alphabet_size`](@ref), then `r` will be empty.

# Arguments
- `w::AbstractVector{<:Integer}`: one past the last word (1-based letter indices).
"""
set_last!(r::WordRange, w::AbstractVector{<:Integer}) =
    (LibSemigroups.set_last!(r, _word_to_cpp(w)); r)

"""
    order(r::WordRange) -> Order

Return the current [`Order`](@ref) of the words in `r`.
"""
AbstractAlgebra.order(r::WordRange) = LibSemigroups.order(r)

"""
    set_order!(r::WordRange, o::Order) -> WordRange

Set the order of the words in `r` to `o`.

# Arguments
- `o::Order`: the order; must be [`ORDER_SHORTLEX`](@ref) or [`ORDER_LEX`](@ref).

# Throws
- `LibsemigroupsError`: if `o` is not [`ORDER_SHORTLEX`](@ref) or
  [`ORDER_LEX`](@ref).
"""
set_order!(r::WordRange, o::Order) = (LibSemigroups.set_order!(r, o); r)

"""
    upper_bound(r::WordRange) -> Int

Return the current upper bound on the length of a word in `r`.

This setting is only used when the order of `r` is [`ORDER_LEX`](@ref).
"""
upper_bound(r::WordRange) = Int(LibSemigroups.upper_bound(r))

"""
    set_upper_bound!(r::WordRange, n::Integer) -> WordRange

Set an upper bound for the length of a word in `r`.

This setting is only used when the order of `r` is [`ORDER_LEX`](@ref).

# Arguments
- `n::Integer`: the upper bound.
"""
set_upper_bound!(r::WordRange, n::Integer) = (LibSemigroups.set_upper_bound!(r, UInt(n)); r)

"""
    set_min!(r::WordRange, n::Integer) -> WordRange

Set the minimum word length of `r` to `n`.

Sets the first word of `r` to the word consisting of `n` copies of letter `1`.

# Arguments
- `n::Integer`: the minimum length.
"""
set_min!(r::WordRange, n::Integer) = (LibSemigroups.set_min!(r, UInt(n)); r)

"""
    set_max!(r::WordRange, n::Integer) -> WordRange

Set one past the maximum word length of `r` to `n`.

Sets the one-past-the-last word of `r` to the word consisting of `n` copies of
letter `1`. So, after `set_max!(r, n)`, `r` contains words of length strictly
less than `n`.

# Arguments
- `n::Integer`: one greater than the maximum length.
"""
set_max!(r::WordRange, n::Integer) = (LibSemigroups.set_max!(r, UInt(n)); r)

# ============================================================================
# Julia iteration protocol
# ============================================================================

Base.IteratorSize(::Type{<:WordRange}) = Base.SizeUnknown()
Base.eltype(::Type{<:WordRange}) = Vector{Int}

function Base.iterate(r::WordRange, state = nothing)
    at_end(r) && return nothing
    w = Base.get(r)
    next!(r)
    return (w, nothing)
end

# ============================================================================
# Free functions
# ============================================================================

"""
    number_of_words(n::Integer, min::Integer, max::Integer) -> Int

Return the number of words over an alphabet of `n` letters with length in the
range `[min, max)`, i.e. ``\\sum_{i=\\min}^{\\max-1} n^i``.

# Arguments
- `n::Integer`: the number of letters in the alphabet.
- `min::Integer`: the minimum word length.
- `max::Integer`: one greater than the maximum word length.

!!! warning
    If the resulting count exceeds `2^64 - 1` the return value will not be
    correct.
"""
number_of_words(n::Integer, min::Integer, max::Integer) =
    Int(LibSemigroups.number_of_words(UInt(n), UInt(min), UInt(max)))

"""
    random_word(length::Integer, nr_letters::Integer) -> Vector{Int}

Return a uniformly random word of the given `length` over an alphabet of
`nr_letters` letters, with 1-based letter indices.

# Arguments
- `length::Integer`: the length of the word.
- `nr_letters::Integer`: the size of the alphabet.

# Throws
- `LibsemigroupsError`: if `nr_letters` is `0`.
"""
random_word(length::Integer, nr_letters::Integer) =
    _word_from_cpp(LibSemigroups.random_word(UInt(length), UInt(nr_letters)))

# ============================================================================
# ToWord / ToString: converting between String words and Vector{Int} words
# ============================================================================
#
# libsemigroups works with std::string byte by byte, so (as for
# Presentation{String}) only ASCII strings are accepted: a non-ASCII character
# would otherwise be split into several "letters".

function _ascii_string(s::AbstractString, what::AbstractString)
    isascii(s) || throw(ArgumentError("$what must be ASCII, got $(repr(s))"))
    return String(s)
end

"""
    ToWord()
    ToWord(alphabet::AbstractString)

A callable object converting `String` words into `Vector{Int}` words.

If `t = ToWord(alphabet)`, then `t(s)` replaces each character of `s` by its
1-based position in `alphabet`. If `t = ToWord()` has an empty alphabet, then
libsemigroups' default letters are used instead: `'a'` becomes `1`, `'b'`
becomes `2`, and so on.

Only ASCII alphabets and strings are supported.

# Throws

- [`LibsemigroupsError`](@ref Semigroups.LibsemigroupsError) if `alphabet`
  contains repeated letters, or (when calling `t`) if a character of `s` is not
  in the alphabet.
- `ArgumentError` if `alphabet` or `s` is not ASCII.

# Example
```jldoctest
julia> using Semigroups

julia> t = ToWord("bac");

julia> t("bac")
3-element Vector{Int64}:
 1
 2
 3

julia> t("cab")
3-element Vector{Int64}:
 3
 2
 1
```

# See also

[`ToString`](@ref Semigroups.ToString)
"""
mutable struct ToWord
    cxx_obj::LibSemigroups.ToWordCxx
end

ToWord() = ToWord(LibSemigroups.ToWordCxx())

# The ASCII check runs before @wrap_libsemigroups_call, which would otherwise
# report its ArgumentError as a LibsemigroupsError.
function ToWord(alphabet::AbstractString)
    a = _ascii_string(alphabet, "alphabet")
    return ToWord(@wrap_libsemigroups_call LibSemigroups.ToWordCxx(a))
end

Base.copy(t::ToWord) = ToWord(LibSemigroups.ToWordCxx(t.cxx_obj))

function (t::ToWord)(s::AbstractString)
    input = _ascii_string(s, "the input")
    return _word_from_cpp(@wrap_libsemigroups_call LibSemigroups.call(t.cxx_obj, input))
end

"""
    ToString()
    ToString(alphabet::AbstractString)

A callable object converting `Vector{Int}` words into `String` words.

If `t = ToString(alphabet)`, then `t(w)` replaces each 1-based letter `i` of
`w` by the `i`-th character of `alphabet`. If `t = ToString()` has an empty
alphabet, then libsemigroups' default letters are used instead: `1` becomes
`'a'`, `2` becomes `'b'`, and so on.

Only ASCII alphabets are supported. Unlike [`ToWord`](@ref Semigroups.ToWord),
an alphabet with repeated letters is accepted (as in libsemigroups): letter
`i` is simply mapped to the `i`-th character.

# Throws

- [`LibsemigroupsError`](@ref Semigroups.LibsemigroupsError) (when calling
  `t`) if a letter of `w` is too large for the alphabet.
- `ArgumentError` if `alphabet` is not ASCII, if a letter of `w` is less than
  `1`, or if the default letters would produce a non-ASCII character.

# Example
```jldoctest
julia> using Semigroups

julia> t = ToString("bac");

julia> t([1, 2, 3])
"bac"

julia> t([3, 2, 1])
"cab"
```

# See also

[`ToWord`](@ref Semigroups.ToWord)
"""
mutable struct ToString
    cxx_obj::LibSemigroups.ToStringCxx
end

ToString() = ToString(LibSemigroups.ToStringCxx())

function ToString(alphabet::AbstractString)
    a = _ascii_string(alphabet, "alphabet")
    return ToString(@wrap_libsemigroups_call LibSemigroups.ToStringCxx(a))
end

Base.copy(t::ToString) = ToString(LibSemigroups.ToStringCxx(t.cxx_obj))

function (t::ToString)(w::AbstractVector{<:Integer})
    all(>=(1), w) || throw(ArgumentError("letters must be at least 1, got $w"))
    s = String(@wrap_libsemigroups_call LibSemigroups.call(t.cxx_obj, _word_to_cpp(w)))
    # With an empty alphabet, large letters map to non-ASCII bytes.
    isascii(s) || throw(
        ArgumentError(
            "the word $w has a letter with no ASCII default; give ToString an alphabet",
        ),
    )
    return s
end

# ---------------------------------------------------------------------------
# Functions shared by ToWord and ToString
# ---------------------------------------------------------------------------

const _ToWordOrString = Union{ToWord,ToString}

"""
    init!(t::Union{ToWord,ToString}) -> typeof(t)
    init!(t::Union{ToWord,ToString}, alphabet::AbstractString) -> typeof(t)

Reinitialise `t`: clear its alphabet, or replace it with `alphabet`.

# Throws

- [`LibsemigroupsError`](@ref Semigroups.LibsemigroupsError) if `t` is a
  [`ToWord`](@ref Semigroups.ToWord) and `alphabet` contains repeated letters.
- `ArgumentError` if `alphabet` is not ASCII.
"""
init!(t::_ToWordOrString) = (LibSemigroups.init!(t.cxx_obj); t)

function init!(t::_ToWordOrString, alphabet::AbstractString)
    a = _ascii_string(alphabet, "alphabet")
    @wrap_libsemigroups_call LibSemigroups.init!(t.cxx_obj, a)
    return t
end

"""
    alphabet(t::Union{ToWord,ToString}) -> String

Return the alphabet used by `t` (empty if `t` uses the default letters).
"""
alphabet(t::_ToWordOrString) = String(LibSemigroups.alphabet(t.cxx_obj))

"""
    Base.isempty(t::Union{ToWord,ToString}) -> Bool

Return `true` if `t` has an empty alphabet, and so uses libsemigroups' default
letters.
"""
Base.isempty(t::_ToWordOrString) = LibSemigroups.empty(t.cxx_obj)

"""
    can_convert_letter(t::ToWord, c::Char) -> Bool
    can_convert_letter(t::ToString, i::Integer) -> Bool

Return `true` if the letter can be converted by `t`: the character `c` is in
the alphabet of a [`ToWord`](@ref Semigroups.ToWord), or the 1-based letter
`i` is in range for a [`ToString`](@ref Semigroups.ToString).

This only checks the alphabet of `t`, as in libsemigroups, so it is always
`false` when the alphabet is empty, even though `t` can still convert
libsemigroups' default letters.
"""
can_convert_letter(t::ToWord, c::Char) =
    isascii(c) && LibSemigroups.can_convert_letter(t.cxx_obj, UInt8(c))

can_convert_letter(t::ToString, i::Integer) =
    i >= 1 && LibSemigroups.can_convert_letter(t.cxx_obj, _letter_to_cpp(i))

Base.show(io::IO, t::_ToWordOrString) =
    print(io, LibSemigroups.to_human_readable_repr(t.cxx_obj))
