using Test

## test the creation polynomials

poly1 = Polynomial(Dict(0=>1, 1=>2, 2=>3))
poly2 = Polynomial([0,1,2],[-7,3,-2])
poly3 = Polynomial(Dict(0=>1.0, 1=>2.0, 2=>3.0))
poly4 = Polynomial(Dict(0=>2//3, 1 => 3//4, 2=>5//8))
poly5 = Polynomial(Dict(0=>im, 1=>2+0im, 2 => 3-2im, 3 => -im))
poly6 = Polynomial(Dict(n => n+1 for n=0:5))
poly7 = Polynomial(Dict(10=>3, 100 => -2, 1000 => 5))

@testset "getCoefficient" begin
    @test Poly.getCoefficient(poly1, 0) == 1
    @test Poly.getCoefficient(poly1, 1) == 2
    @test Poly.getCoefficient(poly1, 2) == 3
    @test Poly.getCoefficient(poly7, 100) == -2
    @test Poly.getCoefficient(poly7, 11) == 0
    @test_throws ErrorException Poly.getCoefficient(poly1, -1)
end

@testset "Scalar Multiplication" begin
    @test 2 * poly1 == Polynomial([2, 4, 6])
    @test -2 * poly1 == Polynomial([-2, -4, -6])
    @test (3//4) * poly4 == Polynomial([1//2, 9//16, 15//32])
    @test (-3//2) * poly4 == Polynomial([-1, -9//8, -15//16])
    @test 0 * poly1 == Polynomial([0])
end

@testset "Polynomial Addition" begin
    @test poly1 + poly2 == Polynomial([-6, 5, 1])
    @test poly1 + poly3 == Polynomial([2.0, 4.0, 6.0])

    short = Polynomial([1, 2])
    sparse = Polynomial([0, 2], [3, 4])
    @test short + sparse == Polynomial([4, 2, 4])
    @test poly1 + (-1 * poly1) == Polynomial([0])
end

@testset "Polynomial Subtraction" begin
    @test poly1 - poly2 == Polynomial([8, -1, 5])
    @test poly2 - poly1 == Polynomial([-8, 1, -5])

    short = Polynomial([1, 2])
    sparse = Polynomial([0, 2], [3, 4])
    @test short - sparse == Polynomial([-2, 2, -4])
    @test poly1 - poly1 == Polynomial([0])
end

@testset "Polynomial Multiplication" begin
    @test poly1 * poly1 == Polynomial([1, 4, 10, 12, 9])
    @test poly1 * poly2 == Polynomial([-7, -11, -17, 5, -6])
    @test poly1 * poly3 == Polynomial([1.0, 4.0, 10.0, 12.0, 9.0])

    short = Polynomial([1, 2])
    sparse = Polynomial([0, 2], [3, 4])
    @test short * sparse == Polynomial([3, 6, 4, 8])
    @test Polynomial([1, 1]) * Polynomial([-3, 1]) == Polynomial([-3, -2, 1])

    @test poly7 * poly1 == Polynomial(
        [10, 11, 12, 100, 101, 102, 1000, 1001, 1002],
        [3, 6, 9, -2, -4, -6, 5, 10, 15],
    )
    @test poly7 * poly7 == Polynomial(
        [20, 110, 200, 1010, 1100, 2000],
        [9, -12, 4, 30, -20, 25],
    )
end