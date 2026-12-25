#=
Ejemplos_Reducciones.jl — prácticas del capítulo «El mismo problema, disfrazado»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. De la fiesta a la fórmula
  2. De la suma al reparto
  3. De 3-SAT a una suma: las cifras hacen de condiciones
  4. Un circuito que multiplica, al revés
=#

## Preparación
include("../../Librerias/Reducciones.jl")
include("../../Librerias/Certificados.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. De la fiesta a la fórmula
#=
El camino contrario al del capítulo. «¿Hay k invitados sin roces?», como fórmula: x(p, v) dice que el invitado número p es
la persona v. Cada número tiene alguna persona, nadie ocupa dos números, y no hay roces.
=#
function de_fiesta_a_formula(n, parejas, k)
    x(p, v) = (p - 1) * n + v
    f = [[x(p, v) for v in 1:n] for p in 1:k]
    for p in 1:k, q in p+1:k
        append!(f, [[-x(p, v), -x(q, v)] for v in 1:n])
        append!(f, [[-x(p, a), -x(q, b)] for (u, w) in parejas for (a, b) in ((u, w), (w, u))])
    end
    return f
end
pentagono = [(1, 2), (2, 3), (3, 4), (4, 5), (5, 1)]
for k in 1:3
    v = una_solucion(de_fiesta_a_formula(5, pentagono, k), 5k)
    println(k, " invitados en el pentágono: ", v === nothing ? "imposible" : [findfirst(v[5p-4:5p]) for p in 1:k])
end

## 2. De la suma al reparto
# «¿Hay unos que sumen s?» se convierte en «¿hay reparto justo?» añadiendo dos números.
de_suma_a_reparto(l, s) = [l; 2 * sum(l) - s; sum(l) + s]
l = [3, 34, 4, 12, 5, 2]
for s in (9, 30)
    println("sumar ", s, ": ", repartir(de_suma_a_reparto(l, s)) === nothing ? "no" : "sí")
end

## 3. De 3-SAT a una suma: las cifras hacen de condiciones
#=
Un número por cada variable verdadera y otro por cada falsa. Una cifra por variable (obliga a elegir una de las dos) y una
por condición (cuenta cuántas la cumplen). Dos números de relleno por condición completan hasta 4. Los números tienen
tantas cifras que la tabla de sumas no sirve: por eso no contradice que con números pequeños sea fácil.
=#
function de_formula_a_suma(f, n)
    m = length(f)
    cifra(k) = big(10)^(k - 1)
    numeros = BigInt[]
    for v in 1:n, signo in (1, -1)
        push!(numeros, cifra(m + v) + sum(cifra(j) for j in 1:m if signo * v in f[j]; init = big(0)))
    end
    for j in 1:m
        push!(numeros, cifra(j), 2cifra(j))
    end
    return numeros, sum(cifra(m + v) for v in 1:n) + sum(4cifra(j) for j in 1:m)
end
f = [[1, 2, 3], [-1, -2, 3], [1, -2, -3]]
numeros, s = de_formula_a_suma(f, 3)
foreach(x -> println(lpad(x, 8)), numeros)
println(lpad(s, 8), "  ← la suma que se busca")
hay(l, s) = s == 0 || (!isempty(l) && s > 0 && (hay(l[2:end], s - l[1]) || hay(l[2:end], s)))
println("¿se consigue? ", hay(numeros, s), "    ¿se cumple la fórmula? ", una_solucion(f, 3) !== nothing)

## 4. Un circuito que multiplica, al revés
#=
Las condiciones pueden describir cualquier circuito. Este multiplica dos números de 3 bits. Si se fija el RESULTADO y se
pregunta si hay unas entradas que lo den, la fórmula factoriza. (Con números de 600 cifras, nadie sabe resolverla.)
=#
f, total = Vector{Int}[], Ref(6)                               # 1:3, un factor; 4:6, el otro
nueva() = (total[] += 1)
y(a, b) = (c = nueva(); push!(f, [-c, a], [-c, b], [c, -a, -b]); c)
xo(a, b) = (c = nueva(); push!(f, [-c, a, b], [-c, -a, -b], [c, -a, b], [c, a, -b]); c)
o(a, b) = -y(-a, -b)
sumador(a, b, c) = (s = xo(a, b); (xo(s, c), o(y(a, b), y(s, c))))
p = [y(i, 3 + j) for i in 1:3, j in 1:3]
s1, c1 = xo(p[2, 1], p[1, 2]), y(p[2, 1], p[1, 2])
a2, d1 = sumador(p[3, 1], p[2, 2], p[1, 3]); s2, d2 = xo(a2, c1), y(a2, c1)
a3, e1 = sumador(p[3, 2], p[2, 3], d1); s3, e2 = xo(a3, d2), y(a3, d2)
s4, s5 = sumador(p[3, 3], e1, e2)
resultado = [p[1, 1], s1, s2, s3, s4, s5]
println("el circuito, como fórmula: ", total[], " variables y ", length(f), " condiciones")

# para resolverla: se prueban los factores (1:6) y lo demás se deduce solo
function deducir(f, valor)
    cambia = true
    while cambia
        cambia = false
        for c in f
            any(l -> get(valor, abs(l), nothing) === (l > 0), c) && continue
            libres = [l for l in c if !haskey(valor, abs(l))]
            isempty(libres) && return false
            length(libres) == 1 && (valor[abs(libres[1])] = libres[1] > 0; cambia = true)
        end
    end
    return true
end
for N in (35, 15, 13)
    fijado = [f; [[(N >> (k - 1)) & 1 == 1 ? resultado[k] : -resultado[k]] for k in 1:6]]
    r = nothing
    for k in 0:63
        valor = Dict(i => (k >> (i - 1)) & 1 == 1 for i in 1:6)
        a, b = k & 7, k >> 3
        a > 1 && b > 1 && deducir(fijado, valor) && (r = (a, b); break)
    end
    println(N, r === nothing ? " no es producto de dos números de 3 bits mayores que 1" : " = $(r[1]) · $(r[2])")
end
