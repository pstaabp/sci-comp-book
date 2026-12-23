module Poly

import StaticArrays: SVector

export Polynomial

struct Polynomial{N,T<:Number}
    powers::SVector{N,Int}
    coeffs::SVector{N,T}

    function Polynomial{N,T}(_powers::AbstractVector{<:Integer},
        _coeffs::AbstractVector{<:Number}) where {N,T<:Number}
        length(_powers) == N && length(_coeffs) == N ||
            error("Both vectors must have length $N.")

        for i in eachindex(_powers)
            _powers[i] >= 0 || error("All powers must be nonnegative.")
            i == 1 && continue
            _powers[i] > _powers[i-1] || error("Powers must be strictly increasing and unique.")
        end

        return new{N,T}(
            SVector{N,Int}(Tuple(Int(p) for p in _powers)),
            SVector{N,T}(Tuple(convert(T, c) for c in _coeffs))
        )
    end
end

# Helper to filter zeros and sort descending by power before N is fixed
function _clean_terms(_powers::AbstractVector{<:Integer}, _coeffs::AbstractVector{<:Number})
    length(_powers) == length(_coeffs) || error("The length of both vectors must be equal.")
    T = isempty(_coeffs) ? Float64 : reduce(promote_type, typeof.(_coeffs))

    perm = sortperm(_powers)
    s_power = Int[]
    s_coeff = T[]
    for k in perm
        _powers[k] >= 0 || error("all powers must be nonnegative")

        # Don't add any terms with zero coefficients.
        if !iszero(_coeffs[k])
            push!(s_power, Int(_powers[k]))
            push!(s_coeff, convert(T, _coeffs[k]))
        end
    end
    return s_power, s_coeff, T
end

# Outer constructor: explicit powers & coefficients
function Polynomial(_powers::AbstractVector{<:Integer}, _coeffs::AbstractVector{<:Number})
    s_power, s_coeff, T = _clean_terms(_powers, _coeffs)
    Polynomial{length(s_power),T}(s_power, s_coeff)
end

# Outer constructor: dense coefficient vector [c0, c1, c2, ...]
function Polynomial(c::AbstractVector{<:Number})
    Polynomial(0:(length(c)-1), c)
end

# Outer constructor: Dict of power => coefficient
function Polynomial(d::AbstractDict{<:Integer,<:Number})
    pairs = collect(d)
    return Polynomial([k for (k, _) in pairs], [v for (_, v) in pairs])
end

# Outer constructor: string
function Polynomial(str::AbstractString)
  poly_terms = map(parseTerm, splitPoly(str))
  Polynomial(Int[p.pow for p in poly_terms],[p.coeff for p in poly_terms])
end

function Base.:(==)(poly1::Polynomial{N1,<:Number}, poly2::Polynomial{N2,<:Number}) where {N1,N2}
    N1 == N2 && poly1.coeffs == poly2.coeffs && poly1.powers == poly2.powers
end


function termToString(c::Number, pow::Int, first=false)
    (first ? (typeof(c) <: Complex || typeof(c) <: Rational ? "($c)" : "$c")
     : typeof(c) <: Complex || typeof(c) <: Rational ? " +($c)" : c < 0 ?
                                                                " $c" : " +$c") *
        (pow == 0 ? "" : pow == 1 ? "x" : "x^$pow")
end

function Base.show(io::IO, p::Polynomial)
    str = ""
    for (k, pow, coeff) in zip(eachindex(p.powers), p.powers, p.coeffs)
        str *= termToString(coeff, pow, k==1)
    end
    print(io, str)
end

# Scalar multiplication
function Base.:*(c::Number, p::Polynomial{N,<:Number}) where {N}
    Polynomial(p.powers, c*p.coeffs)
end

# Negation
function Base.:-(p::Polynomial{N,<:Number}) where {N}
    Polynomial(p.powers, -1*p.coeffs)
end

function getCoefficient(p::Polynomial{N,T}, pow::Integer) where {N,T<:Number}
    pow >= 0 || error("The requested power must be nonnegative")
    k = findfirst(==(pow), p.powers)
    isnothing(k) ? zero(T) : p.coeffs[k]
end

# Polynomial Addition 
function Base.:+(poly1::Polynomial{N1,<:Number}, poly2::Polynomial{N2,<:Number}) where {N1,N2}
    powers = union(poly1.powers, poly2.powers)
    Polynomial(powers, [getCoefficient(poly1, p) + getCoefficient(poly2, p) for p in powers])
end

# Polynomial Subtraction
function Base.:-(poly1::Polynomial{N1,<:Number}, poly2::Polynomial{N2,<:Number}) where {N1,N2}
    powers = union(poly1.powers, poly2.powers)
    Polynomial(powers, [getCoefficient(poly1, p) - getCoefficient(poly2, p) for p in powers])
end

# Polynomial Multiplication
function Base.:*(poly1::Polynomial{N1,T1}, poly2::Polynomial{N2,T2}) where {N1,N2,T1<:Number,T2<:Number}
    T = promote_type(T1, T2)
    _powers = Int[]
    _coeffs = T[]
    for (p1, c1) in zip(poly1.powers, poly1.coeffs)
        for (p2, c2) in zip(poly2.powers, poly2.coeffs)
            p = p1 + p2
            c = c1 * c2
            k = findfirst(==(p), _powers)
            if isnothing(k)
                push!(_powers, p)
                push!(_coeffs, c)
            else
                _coeffs[k] += c
            end
        end
    end
    Polynomial(_powers, _coeffs)
end

function splitPoly(polyString::String)
    polyString = replace(polyString, r"\s+" => "")
    local terms = String[]
    # if the first character is a +/-, start the index at 2
    local ind1 = polyString[1] ∈ ['+', '-'] ? 2 : 1
    local start = 1  # keep track of the index of the terms. 
    local in_parens = false  # determines if there is a set of parentheses.
    for i=ind1:length(polyString)
        if polyString[i] == '('
            in_parens = true
        elseif polyString[i] == ')'
            in_parens = false
        end
        if !in_parens && polyString[i] ∈ ['+', '-']
            push!(terms, polyString[start:(i-1)])
            start = i
        end
    end
    push!(terms, polyString[start:end])
    terms
end

function parseConstant(str::AbstractString)
    local m1 = match(r"^([+-])?$", str)
    if !isnothing(m1) # this handles cases like "x^2", "-x^2", "+x^2"
        return isnothing(m1[1]) ? 1 : m1[1] == "+" ? 1 : -1
    end

    local m2 = match(r"^(([+-])?\d+(\.\d*)?)$", str)
    if !isnothing(m2) # the number is an integer or a float.
        return isnothing(m2[3]) ? parse(Int, m2[1]) : parse(Float64, m2[1])
    end

    local m3 = match(r"^([+-]?\d+//\d+)$", str)
    if !isnothing(m3)
        return parse(Rational{Int}, m3[1])
    end

    # parse a number of the form int or float times im
    local m4 = match(r"^([+-]?[\d\/.]*)?im$", str)
    if !isnothing(m4)
        return isnothing(m4[1]) ? im : parseConstant(m4[1]) * im
    end

    # parse a number of the form a + b im 
    local m5 = match(r"^([+-]?[\d\/.*im]+)([+-])([\d\/.*im]+)$", str)
    if !isnothing(m5)
        arg1, arg2 = parseConstant(m5[1]), parseConstant(m5[3])
        return m5[2] == "+" ? arg1 + arg2 : arg1 - arg2
    end

    # If there are ( ) around the number
    local m6 = match(r"^([+-])?\(([\d/.+-im]+)\)$", str)
    if !isnothing(m6)
        return isnothing(m6[1]) ? parseConstant(m6[2]) :
               m6[1] == "+" ? parseConstant(m6[2]) :
               -1*parseConstant(m6[2])
    end

    error("The string: $str could not be parsed as a constant.")
end

function parseTerm(str::String)
    local term1_re = r"^([\(\)+\-\d\.\/im]+)?\*?(x(?:\^(\+?\d+))?)?$"
    local m1 = match(term1_re, str)

    isnothing(m1) && error("The term $str is not a polynomial term")

    isnothing(m1[2]) ? (coeff=parseConstant(m1[1]), pow=0) :  ## just a constant term.
    isnothing(m1[3]) ? (coeff=parseConstant(m1[1]), pow=1) : ## just an x
    (coeff=parseConstant(m1[1]), pow=parse(Int, m1[3]))
end

end # of module Poly