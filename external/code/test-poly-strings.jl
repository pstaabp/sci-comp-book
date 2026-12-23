using Test

@testset "Base.show" begin
    @test string(poly1a) == "1 +2x +3x^2"
    @test string(poly2a) == "1.0 +2.0x +3.0x^2"
    @test string(poly3a) == "(2//3) +(3//4)x +(5//8)x^2"
    @test string(poly4a) == "(0 + 1im) +(2 + 0im)x +(3 - 2im)x^2 +(0 - 1im)x^3"
    @test string(poly5a) == "1 +2x +3x^2 +4x^3 +5x^4 +6x^5"
    @test string(poly6a) == "3x^10 -2x^100 +5x^1000"
    @test string(poly7a) == "1.0 +1.5x +0.6666666666666666x^2"
end

@testset "Testing parseConstant" begin
    @test Poly.parseConstant("+") == 1
    @test Poly.parseConstant("") == 1
    @test Poly.parseConstant("-") == -1

    @test Poly.parseConstant("1") == 1
    @test Poly.parseConstant("-7") == -7

    @test Poly.parseConstant("2.0") == 2.0
    @test Poly.parseConstant("-3.25") == -3.25

    @test Poly.parseConstant("3//8") == 3//8
    @test Poly.parseConstant("-1//3") == -1//3
    @test Poly.parseConstant("5//1") == 5//1

    @test Poly.parseConstant("im") == im
    @test Poly.parseConstant("2im") == 2im
    @test Poly.parseConstant("-3im") == -3im
    @test Poly.parseConstant("1.5im") == 1.5im
    @test Poly.parseConstant("-3.3im") == -3.3im

    @test Poly.parseConstant("3+2im") == 3+2im
    @test Poly.parseConstant("3-3im") == 3-3im
    @test Poly.parseConstant("3.0+2.5im") == 3.0+2.5im
    @test Poly.parseConstant("-7.2+2.3im") == -7.2+2.3im

    # wrap () around everything
    @test Poly.parseConstant("(3)") == 3
    @test Poly.parseConstant("(-4)") == -4
    @test Poly.parseConstant("(5.0)") == 5.0
    @test Poly.parseConstant("(-6.5)") == -6.5
    @test Poly.parseConstant("(3//4)") == 3//4
    @test Poly.parseConstant("(-9//4)") == -9//4
    @test Poly.parseConstant("(im)") == im
    @test Poly.parseConstant("(2im)") == 2im
    @test Poly.parseConstant("(-3im)") == -3im
    @test Poly.parseConstant("(1.5im)") == 1.5im
    @test Poly.parseConstant("(-3.3im)") == -3.3im
    @test Poly.parseConstant("(3+2im)") == 3+2im
    @test Poly.parseConstant("(3-3im)") == 3-3im
    @test Poly.parseConstant("(3.0+2.5im)") == 3.0+2.5im
    @test Poly.parseConstant("(-7.2+2.3im)") == -7.2+2.3im
end

@testset "Testing errors for parseConstant" begin
  @test_throws ErrorException Poly.parseConstant("0.3.2")
  @test_throws ErrorException Poly.parseConstant("(3")
end

@testset "Testing parseTerm" begin
  @test Poly.parseTerm("1") == (coeff = 1, pow = 0)
  @test Poly.parseTerm("3x") == (coeff = 3, pow = 1)
  @test Poly.parseTerm("3*x") == (coeff = 3, pow = 1)
  @test Poly.parseTerm("-3.5x") == (coeff = -3.5, pow = 1)
  @test Poly.parseTerm("-3.5*x") == (coeff = -3.5, pow = 1)
  @test Poly.parseTerm("3//4x") == (coeff = 3//4, pow = 1)
  @test Poly.parseTerm("3//4*x") == (coeff = 3//4, pow = 1)
  @test Poly.parseTerm("(3//4)x") == (coeff = 3//4, pow = 1)
  @test Poly.parseTerm("(3//4)*x") == (coeff = 3//4, pow = 1)
  @test Poly.parseTerm("+(3//4)x") == (coeff = 3//4, pow = 1)
  @test Poly.parseTerm("imx") == (coeff = im, pow = 1)
  @test Poly.parseTerm("im*x") == (coeff = im, pow = 1)
  @test Poly.parseTerm("(2+im)x") == (coeff = 2+im, pow = 1)
  @test Poly.parseTerm("(2+im)*x") == (coeff = 2+im, pow = 1)
end

@testset "Testing splitPoly" begin
    @test Poly.splitPoly("1+2x-3x^2") == ["1", "+2x", "-3x^2"]
    @test Poly.splitPoly("-1+2x-3x^2") == ["-1", "+2x", "-3x^2"]
    @test Poly.splitPoly("1+(2//3)x+(3//5)x^2") == ["1", "+(2//3)x", "+(3//5)x^2"]
    @test Poly.splitPoly("im + (2-im)x +(3-2im)x^2") == ["im", "+(2-im)x", "+(3-2im)x^2"]
end