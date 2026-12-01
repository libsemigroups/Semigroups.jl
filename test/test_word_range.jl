# Copyright (c) 2026, James W. Swent
#
# Distributed under the terms of the GPL license version 3.

using Test
using Semigroups

@testset verbose = true "WordRange" begin

    @testset "construction and basic accessors" begin
        r = WordRange()
        @test r isa WordRange
        @test alphabet_size(r) == 0
        @test order(r) isa Order      # default is shortlex upstream, but don't pin it
        @test at_end(r)                # empty by default
    end

    @testset "alphabet size and setters are chainable" begin
        r = WordRange()
        set_alphabet_size!(r, 2)
        set_min!(r, 1)
        set_max!(r, 5)
        @test alphabet_size(r) == 2
        @test count(r) == 30  # 2^1 + 2^2 + 2^3 + 2^4 = 30
    end

    @testset "shortlex enumeration" begin
        r = WordRange()
        set_alphabet_size!(r, 2)
        set_order!(r, ORDER_SHORTLEX)
        set_min!(r, 1)
        set_max!(r, 3)

        words = Vector{Int}[]
        while !at_end(r)
            push!(words, copy(get(r)))
            next!(r)
        end
        # 1-based alphabet: letters 1 and 2
        # length 1: [1], [2]
        # length 2: [1,1], [1,2], [2,1], [2,2]
        @test words == [[1], [2], [1, 1], [1, 2], [2, 1], [2, 2]]
    end

    @testset "shortlex enumeration with bookends" begin
        r = WordRange()
        set_alphabet_size!(r, 2)
        set_order!(r, ORDER_SHORTLEX)
        set_first!(r, [1])              # 0_w in C++
        set_last!(r, [1, 1, 1, 1])      # 0000_w in C++ (length 4 -> stops before length 4)
        # Shortlex over alphabet 2, words of length 1..3: 2 + 4 + 8 = 14.
        @test count(r) == 14
        @test first_word(r) == [1]
        @test last_word(r) == [1, 1, 1, 1]
    end

    @testset "iteration via Julia protocol" begin
        r = WordRange()
        set_alphabet_size!(r, 2)
        set_min!(r, 1)
        set_max!(r, 3)
        collected = collect(r)
        @test length(collected) == 6
        @test first(collected) == [1]
    end

    @testset "number_of_words free function" begin
        @test number_of_words(3, 1, 4) == 39
        @test number_of_words(2, 5, 6) == 32
    end

    @testset "random_word" begin
        w = random_word(5, 3)
        @test length(w) == 5
        @test all(1 <= l <= 3 for l in w)
    end
end

@testset verbose = true "ToWord and ToString" begin
    @testset "ToWord" begin
        t = ToWord("bac")
        @test t("bac") == [1, 2, 3]
        @test t("cab") == [3, 2, 1]
        @test t("bababbbcbc") == [1, 2, 1, 2, 1, 1, 1, 3, 1, 3]
        @test t("") == Int[]
        @test alphabet(t) == "bac"
        @test !isempty(t)
        @test can_convert_letter(t, 'a')
        @test !can_convert_letter(t, 'd')
        @test !can_convert_letter(t, 'é')
        @test sprint(show, t) == "<ToWord object with alphabet \"bac\">"

        # Letters outside the alphabet, repeated letters, and non-ASCII input
        @test_throws LibsemigroupsError t("abd")
        @test_throws LibsemigroupsError ToWord("aba")
        @test_throws ArgumentError ToWord("aé")
        @test_throws ArgumentError t("é")

        # An empty alphabet uses the default letters a, b, c, ...
        d = ToWord()
        @test isempty(d)
        @test alphabet(d) == ""
        @test d("abc") == [1, 2, 3]
        @test d("cab") == [3, 1, 2]
        # can_convert_letter only looks at the alphabet, which is empty here.
        @test !can_convert_letter(d, 'a')

        # init! clears or replaces the alphabet and returns t
        @test init!(t) === t
        @test isempty(t)
        @test init!(t, "xy") === t
        @test t("yx") == [2, 1]
        @test_throws LibsemigroupsError init!(t, "xx")
        @test alphabet(t) == "xy"   # a failed init! leaves t unchanged

        # copy starts with the same alphabet and is independent of the original
        c = copy(t)
        @test c !== t
        @test alphabet(c) == "xy"
        init!(c, "ab")
        @test alphabet(t) == "xy"
        @test alphabet(c) == "ab"
    end

    @testset "ToString" begin
        t = ToString("bac")
        @test t([1, 2, 3]) == "bac"
        @test t([3, 2, 1]) == "cab"
        @test t([1, 2, 1, 2, 1, 1, 1, 3, 1, 3]) == "bababbbcbc"
        @test t(Int[]) == ""
        @test alphabet(t) == "bac"
        @test !isempty(t)
        @test can_convert_letter(t, 3)
        @test !can_convert_letter(t, 4)
        @test !can_convert_letter(t, 0)
        @test sprint(show, t) == "<ToString object with alphabet \"bac\">"

        @test_throws LibsemigroupsError t([4])
        @test_throws ArgumentError t([0])
        # Repeated letters are accepted by libsemigroups ToString.
        @test ToString("aba")([1, 2, 3]) == "aba"
        @test_throws ArgumentError ToString("aé")

        d = ToString()
        @test isempty(d)
        @test d([1, 2, 3]) == "abc"
        @test !can_convert_letter(d, 1)
        # Default letters past the ASCII range are rejected.
        @test_throws ArgumentError d([200])

        # libsemigroups' ToString::init also accepts repeated letters.
        @test init!(ToString(), "aa")([1, 2]) == "aa"

        @test init!(t, "xy") === t
        @test t([2, 1]) == "yx"

        # copy starts with the same alphabet and is independent of the original
        c = copy(t)
        @test c !== t
        @test alphabet(c) == "xy"
        init!(c)
        @test alphabet(t) == "xy"
        @test isempty(c)
    end

    @testset "round trip" begin
        alphabet_ = "zyx"
        tw, ts = ToWord(alphabet_), ToString(alphabet_)
        for s in ("", "z", "xyz", "zzyxxyz")
            @test ts(tw(s)) == s
        end
        for w in ([1], [3, 2, 1], [1, 1, 2, 3, 3])
            @test tw(ts(w)) == w
        end
    end
end
