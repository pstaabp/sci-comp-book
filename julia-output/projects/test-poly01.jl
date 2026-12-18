using Test

## test the creation polynomials

poly1a = Polynomial([1, 2, 3])
poly1b = Polynomial([(0,1),(1,2),(2,3)])
poly2a = Polynomial([1.0, 2.0, 3.0])
poly2b = Polynomial([(0,1.0),(1,2.0),(2,3.0)])
poly3a = Polynomial([2//3, 3//4, 5//8])
poly3b = Polynomial([(0,2//3),(1,3//4),(2,5//8)])
poly4a = Polynomial([im, 2+0im, 3-2im, -im])
poly4b = Polynomial([(0,im),(1,2+0im),(2,3-2im),(3,-im)])
poly5a = Polynomial([n for n=1:6])
poly5b = Polynomial([(n-1,n) for n=1:6])
poly6a = Polynomial([1, 1.5, 2//3])
poly6b = Polynomial([(0,1),(1,1.5),(2,2//3)])

@testset "Creating a Polynomial as a Vector of Coefficients" begin
    @test isa(poly1a, Polynomial)
    @test typeof(poly1a) == Polynomial{Int64}
    @test isa(poly1b, Polynomial)
    @test typeof(poly1b) == Polynomial{Int64}
    @test isa(poly2a, Polynomial)
    @test typeof(poly2a) == Polynomial{Float64}
    @test isa(poly2b, Polynomial)
    @test typeof(poly2b) == Polynomial{Float64}
    @test isa(poly3a, Polynomial)
    @test typeof(poly3a) == Polynomial{Rational{Int64}}
    @test isa(poly3b, Polynomial)
    @test typeof(poly3b) == Polynomial{Rational{Int64}}
    @test isa(poly4a, Polynomial)
    @test typeof(poly4a) == Polynomial{Complex{Int64}}
    @test isa(poly4b, Polynomial)
    @test typeof(poly4b) == Polynomial{Complex{Int64}}
    @test isa(poly5a, Polynomial)
    @test typeof(poly5a) == Polynomial{Int64}
    @test isa(poly5b, Polynomial)
    @test typeof(poly5b) == Polynomial{Int64}
    @test isa(poly6a, Polynomial)
    @test typeof(poly6a) == Polynomial{Float64}
    @test isa(poly6b, Polynomial)
    @test typeof(poly6b) == Polynomial{Float64}
    @test typeof(poly5a) == Polynomial{Int64}
    @test isa(poly6a, Polynomial)
    @test typeof(poly6a) == Polynomial{Float64}
end

@testset "Base.show" begin
    @test string(poly1a) == "1 x^0 + 2 x^1 + 3 x^2"
    @test string(poly2a) == "1.0 x^0 + 2.0 x^1 + 3.0 x^2"
    @test string(poly3a) == "2//3 x^0 + 3//4 x^1 + 5//8 x^2"
end