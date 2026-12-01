# Copyright (c) 2026, James W. Swent
#
# Distributed under the terms of the GPL license version 3.
#
# The full license is in the file LICENSE, distributed with this software.

"""
test_inverse_presentation.jl - InversePresentation{W} as a Presentation{W}

Regression tests for InversePresentation being a subtype of Presentation:
it must be accepted in every argument position of the Presentation
interface and by every consumer (conversions, solver constructors, init!,
redundancy helpers), for both word types.
"""

using Test
using Semigroups
using Dates: Millisecond

# a^2 = a, b^2 = b, ab = ba: the semigroup {a, b, ab}, so 3 classes.
function _ip_word_presentation()
    p = Presentation()
    set_alphabet!(p, [1, 2])
    add_rule!(p, [1, 1], [1])
    add_rule!(p, [2, 2], [2])
    add_rule!(p, [1, 2], [2, 1])
    return p
end

function _ip_string_presentation()
    p = Presentation("ab")
    add_rule!(p, "aa", "a")
    add_rule!(p, "bb", "b")
    add_rule!(p, "ab", "ba")
    return p
end

function _ip_word()
    ip = InversePresentation(_ip_word_presentation())
    set_inverses!(ip, [2, 1])
    return ip
end

function _ip_string()
    ip = InversePresentation(_ip_string_presentation())
    set_inverses!(ip, "ba")
    return ip
end

@testset verbose = true "InversePresentation is a Presentation" begin
    @testset "type hierarchy" begin
        @test isabstracttype(Presentation)
        @test PlainPresentation{Vector{Int}} <: Presentation{Vector{Int}}
        @test InversePresentation{Vector{Int}} <: Presentation{Vector{Int}}
        @test InversePresentation{String} <: Presentation{String}
        @test !(InversePresentation{String} <: Presentation{Vector{Int}})

        @test Presentation() isa PlainPresentation{Vector{Int}}
        @test Presentation{String}() isa PlainPresentation{String}
        @test PlainPresentation{String}() isa PlainPresentation{String}
        @test InversePresentation() isa InversePresentation{Vector{Int}}
        @test InversePresentation{String}() isa InversePresentation{String}
        @test isempty(InversePresentation{String}())

        # Presentation examples are wrapped through the abstract type.
        @test Semigroups.symmetric_group(3) isa PlainPresentation{Vector{Int}}
    end

    @testset "Presentation functions return the inverse presentation itself" begin
        ip = _ip_word()
        @test add_rule!(ip, [1, 2, 1], [1, 2]) === ip
        @test number_of_rules(ip) == 4
        @test rule(ip, 4) == ([1, 2, 1], [1, 2])
        @test reverse!(ip) === ip
        @test rule(ip, 4) == ([1, 2, 1], [2, 1])
        @test sort_rules!(ip) === ip
        @test inverses(ip) == [2, 1]       # untouched by Presentation functions
        @test !isempty(ip)
    end

    @testset "add_rules! in every argument position" begin
        # plain <- inverse
        p = Presentation()
        set_alphabet!(p, [1, 2])
        add_rule!(p, [2, 1, 2], [2])
        ip = _ip_word()
        @test add_rules!(p, ip) === p
        @test p isa PlainPresentation
        @test rules(p) == [([2, 1, 2], [2]), ([1, 1], [1]), ([2, 2], [2]), ([1, 2], [2, 1])]

        # inverse <- plain
        ip = _ip_word()
        q = Presentation()
        set_alphabet!(q, [1, 2])
        add_rule!(q, [2, 1, 2], [2])
        @test add_rules!(ip, q) === ip
        @test rules(ip) ==
              [([1, 1], [1]), ([2, 2], [2]), ([1, 2], [2, 1]), ([2, 1, 2], [2])]
        @test inverses(ip) == [2, 1]

        # inverse <- inverse
        ip = _ip_word()
        jp = InversePresentation(q)
        set_inverses!(jp, [1, 2])
        @test add_rules!(ip, jp) === ip
        @test rules(ip)[end] == ([2, 1, 2], [2])
        @test inverses(ip) == [2, 1]      # the target keeps its own inverses

        # Strings, both directions
        ps = Presentation("ab")
        add_rule!(ps, "bab", "b")
        add_rules!(ps, _ip_string())
        @test rules(ps) == [("bab", "b"), ("aa", "a"), ("bb", "b"), ("ab", "ba")]
        ips = _ip_string()
        add_rules!(ips, Presentation([("bab", "b")]))
        @test rules(ips)[end] == ("bab", "b")
        @test inverses(ips) == "ba"

        # Mismatched word types are rejected.
        @test_throws MethodError add_rules!(_ip_word(), _ip_string())
    end

    @testset "Presentation(ip) and to(Presentation, ip)" begin
        ip = _ip_word()

        p = Presentation(ip)
        @test p isa PlainPresentation{Vector{Int}}
        @test alphabet(p) == [1, 2]
        @test rules(p) == rules(ip)

        q = Semigroups.to(Presentation, ip)
        @test q isa PlainPresentation{Vector{Int}}
        @test rules(q) == rules(ip)

        r = Semigroups.to(Presentation{Vector{Int}}, ip)
        @test r isa PlainPresentation{Vector{Int}}
        @test rules(r) == rules(ip)

        s = Semigroups.to(Presentation{String}, ip)
        @test s isa PlainPresentation{String}
        @test alphabet(s) == "ab"
        @test rules(s) == [("aa", "a"), ("bb", "b"), ("ab", "ba")]

        # And from an InversePresentation{String}
        t = Semigroups.to(Presentation{Vector{Int}}, _ip_string())
        @test t isa PlainPresentation{Vector{Int}}
        @test rules(t) == rules(_ip_word_presentation())
    end

    @testset "solver constructors accept an inverse presentation" begin
        for (ip, W) in ((_ip_word(), Vector{Int}), (_ip_string(), String))
            kb = KnuthBendix(twosided, ip)
            @test kb isa KnuthBendix{W}
            @test number_of_classes(kb) == 3

            tc = ToddCoxeter(twosided, ip)
            @test tc isa ToddCoxeter{W}
            @test number_of_classes(tc) == 3

            c = Congruence(twosided, ip)
            @test c isa Congruence{W}
            @test number_of_classes(c) == 3

            @test Kambites(twosided, ip) isa Kambites{W}

            # The solver stores a plain copy: changing ip later has no effect.
            @test presentation(kb) isa PlainPresentation{W}
        end
    end

    @testset "init! accepts an inverse presentation" begin
        ip = _ip_word()

        kb = KnuthBendix(twosided, Presentation([([1], [1])]))
        @test init!(kb, twosided, ip) === kb
        @test number_of_classes(kb) == 3

        tc = ToddCoxeter(twosided, Presentation([([1], [1])]))
        @test init!(tc, twosided, ip) === tc
        @test number_of_classes(tc) == 3

        k = Kambites(twosided, Presentation([([1], [1])]))
        @test init!(k, twosided, ip) === k
        @test rules(presentation(k)) == rules(ip)
    end

    @testset "redundancy helpers accept an inverse presentation" begin
        ip = _ip_word()
        add_rule!(ip, [2, 1], [1, 2])    # duplicates ab = ba
        @test redundant_rule(ip, Millisecond(100)) isa Int
        idx = tc_redundant_rule(ip, Millisecond(100))
        @test idx isa Int
        @test 1 <= idx <= number_of_rules(ip)

        ips = _ip_string()
        add_rule!(ips, "ba", "ab")
        @test redundant_rule(ips, Millisecond(100)) isa Int
    end

    @testset "copy and deepcopy keep the inverses and are independent" begin
        for (ip, w, inv) in ((_ip_word(), [1, 2, 2], [1, 2]), (_ip_string(), "abb", "ab"))
            for c in (copy(ip), deepcopy(ip))
                @test c isa typeof(ip)
                @test c == ip
                @test inverses(c) == inverses(ip)

                add_rule!(c, w, w)
                set_inverses!(c, inv)
                @test number_of_rules(ip) == 3
                @test inverses(ip) != inv
            end
        end

        # copy of a plain presentation stays plain
        p = _ip_word_presentation()
        @test copy(p) isa PlainPresentation{Vector{Int}}
    end

    @testset "equality and hashing" begin
        for ip in (_ip_word(), _ip_string())
            jp = InversePresentation(ip)
            @test jp == ip
            @test hash(jp) == hash(ip)
            @test Dict(ip => 1)[jp] == 1
            @test length(Set([ip, jp])) == 1

            # Inverses take part in equality between inverse presentations ...
            kp = InversePresentation(Presentation(ip))
            @test kp != ip

            # ... but a plain presentation compares alphabet and rules only, as
            # in C++, and hashing is consistent with that.
            p = Presentation(ip)
            @test p == ip
            @test ip == p
            @test hash(p) == hash(ip)
            @test length(Set([p, ip])) == 1
        end
    end

    @testset "InversePresentation{String}" begin
        ip = _ip_string()
        @test ip isa InversePresentation{String}
        @test alphabet(ip) == "ab"
        @test inverses(ip) == "ba"
        @test inverse_of(ip, 'a') == 'b'
        @test inverse_of(ip, 'b') == 'a'
        throw_if_bad_alphabet_rules_or_inverses(ip)
        @test occursin("presentation", lowercase(sprint(show, ip)))

        # Inverses are checked against the alphabet, and must be ASCII.
        @test_throws LibsemigroupsError set_inverses!(ip, "aa")
        @test_throws ArgumentError set_inverses!(ip, "é")
        @test_throws MethodError set_inverses!(ip, [2, 1])
        @test_throws MethodError inverse_of(_ip_word(), 'a')
    end

    @testset "to(InversePresentation, p) for both word types" begin
        # Vector{Int}
        p = _ip_word_presentation()
        ip = Semigroups.to(InversePresentation, p)
        @test ip isa InversePresentation{Vector{Int}}
        @test alphabet(ip) == [1, 2, 3, 4]
        @test inverses(ip) == [3, 4, 1, 2]
        @test rules(ip) == rules(p)

        # String
        ps = _ip_string_presentation()
        ips = Semigroups.to(InversePresentation, ps)
        @test ips isa InversePresentation{String}
        @test alphabet(ips) == "abcd"
        @test inverses(ips) == "cdab"
        @test rules(ips) == rules(ps)
        throw_if_bad_alphabet_rules_or_inverses(ips)

        # Copying an inverse presentation keeps its inverses rather than
        # doubling the alphabet again.
        @test Semigroups.to(InversePresentation, ips) == ips
        @test inverses(Semigroups.to(InversePresentation, ips)) == "cdab"

        # A String alphabet that would not fit once doubled is rejected.
        big = Presentation{String}()
        set_alphabet!(big, 16)
        @test_throws ArgumentError Semigroups.to(InversePresentation, big)
    end
end
