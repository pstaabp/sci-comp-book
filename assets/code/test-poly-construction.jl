using Test

## test the creation polynomials

poly1a = Polynomial([1, 2, 3])
poly1b = Polynomial([0, 1, 2], [1, 2, 3])
poly1c = Polynomial(Dict(0=>1, 1=>2, 2=>3))

poly2a = Polynomial([1.0, 2.0, 3.0])
poly2b = Polynomial([0, 1, 2], [1.0, 2.0, 3.0])
poly2c = Polynomial(Dict(0=>1.0, 1=>2.0, 2=>3.0))

poly3a = Polynomial([2//3, 3//4, 5//8])
poly3b = Polynomial([0, 1, 2], [2//3, 3//4, 5//8])
poly3c = Polynomial(Dict(0=>2//3, 1 => 3//4, 2=>5//8))

poly4a = Polynomial([im, 2+0im, 3-2im, -im])
poly4b = Polynomial([0, 1, 2, 3], [im, 2+0im, 3-2im, -im])
poly4c = Polynomial(Dict(0=>im, 1=>2+0im, 2 => 3-2im, 3 => -im))

poly5a = Polynomial([n for n=1:6])
poly5b = Polynomial(0:5, [n for n=1:6])
poly5c = Polynomial(Dict(n => n+1 for n=0:5))

coeffs6 = zeros(Int, 1001);
coeffs6[11] = 3;
coeffs6[101] = -2;
coeffs6[1001] = 5
poly6a = Polynomial(coeffs6)
poly6b = Polynomial([10, 100, 1000], [3, -2, 5])
poly6c = Polynomial(Dict(10=>3, 100 => -2, 1000 => 5))

poly7a = Polynomial([1, 1.5, 2//3])
poly7b = Polynomial([0, 1, 2], [1, 1.5, 2//3])
poly7c = Polynomial(Dict(0 => 1, 1 => 1.5, 2 => 2//3));

@testset "Creating polynomials" begin
    for (a, b, c, expected_type) in (
        (poly1a, poly1b, poly1c, Polynomial{3,Int}),
        (poly2a, poly2b, poly2c, Polynomial{3,Float64}),
        (poly3a, poly3b, poly3c, Polynomial{3,Rational{Int}}),
        (poly4a, poly4b, poly4c, Polynomial{4,Complex{Int}}),
        (poly5a, poly5b, poly5c, Polynomial{6,Int}),
        (poly6a, poly6b, poly6c, Polynomial{3,Int}),
        (poly7a, poly7b, poly7c, Polynomial{3,Float64}),
    )
        @test a isa Polynomial
        @test b isa Polynomial
        @test c isa Polynomial
        @test typeof(a) == expected_type
        @test typeof(b) == expected_type
        @test typeof(c) == expected_type
        @test a == b && b == c
    end
end



@testset "Invalid polynomial construction" begin
    @test_throws ErrorException Polynomial([0, 1], [1])
    @test_throws ErrorException Polynomial([-1], [1])
    @test_throws ErrorException Polynomial([1, 1], [2, 3])
    @test_throws ErrorException Polynomial{2,Int}([0], [1])
end