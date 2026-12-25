#============================================================================

Multiplicar.jl — multiplicar números largos y matrices con menos productos

Los números van como listas de cifras, de las unidades hacia arriba: 352 es
[2, 5, 3]. Las multiplicaciones no hacen las llevadas: devuelven cuánto hay en
cada lugar, y `numero` lo junta al final. Reciben el producto de dos números
pequeños, `por`, para poder contarlos.

    include("Multiplicar.jl")
    numero(karatsuba(cifras(1234), cifras(5678)))            # 7006652
    veces(p -> karatsuba(cifras(1234), cifras(5678); por = p), *)      # 9

============================================================================#

include("Contar.jl")

"""
    cifras(n) -> Vector{Int}

Las cifras de `n`, de las unidades hacia arriba.
"""
cifras(n) = digits(n)

"""
    numero(c) -> BigInt

El número que tiene `c[1]` unidades, `c[2]` decenas, `c[3]` centenas… (cada
cantidad puede ser mayor que 9: aquí se hacen las llevadas).
"""
numero(c) = foldr((x, resto) -> x + 10 * resto, c; init = big(0))

"""
    de_escuela(a, b; por = *) -> Vector{Int}

El método de la escuela: cada cifra de uno por cada cifra del otro.
"""
function de_escuela(a, b; por = *)
    r = zeros(Int, length(a) + length(b) - 1)
    for i in eachindex(a), j in eachindex(b)
        r[i+j-1] += por(a[i], b[j])
    end
    return r
end

"""
    karatsuba(a, b; por = *, hasta = 1) -> Vector{Int}

Parte los números por la mitad y hace tres productos de la mitad de cifras en
vez de cuatro. Con `hasta` cifras o menos usa el método de la escuela.
"""
function karatsuba(a, b; por = *, hasta = 1)
    n = max(length(a), length(b))
    n <= hasta && return de_escuela(a, b; por)
    m = cld(n, 2)
    a, b = [a; zeros(Int, 2m - length(a))], [b; zeros(Int, 2m - length(b))]
    a0, a1, b0, b1 = a[1:m], a[m+1:2m], b[1:m], b[m+1:2m]

    bajo = karatsuba(a0, b0; por, hasta)
    alto = karatsuba(a1, b1; por, hasta)
    cruzado = karatsuba(a0 + a1, b0 + b1; por, hasta) - bajo - alto

    r = zeros(Int, 4m - 1)
    r[1:2m-1] += bajo
    r[m+1:3m-1] += cruzado
    r[2m+1:4m-1] += alto
    return r
end

"""
    strassen(A, B; por = *) -> Matrix

El producto de dos matrices cuadradas de lado potencia de 2, con siete
productos de matrices de la mitad de lado en vez de ocho.
"""
function strassen(A, B; por = *)
    n = size(A, 1)
    n == 1 && return fill(por(A[1, 1], B[1, 1]), 1, 1)
    m = n ÷ 2
    P, S = 1:m, m+1:n                           # los primeros y los segundos
    x(M, N) = strassen(M, N; por)
    p1 = x(A[P, P] + A[S, S], B[P, P] + B[S, S])
    p2 = x(A[S, P] + A[S, S], B[P, P])
    p3 = x(A[P, P], B[P, S] - B[S, S])
    p4 = x(A[S, S], B[S, P] - B[P, P])
    p5 = x(A[P, P] + A[P, S], B[S, S])
    p6 = x(A[S, P] - A[P, P], B[P, P] + B[P, S])
    p7 = x(A[P, S] - A[S, S], B[S, P] + B[S, S])
    return [p1+p4-p5+p7 p3+p5; p2+p4 p1-p2+p3+p6]
end
