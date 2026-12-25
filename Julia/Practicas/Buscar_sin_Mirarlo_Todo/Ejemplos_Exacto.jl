#=
Ejemplos_Exacto.jl — prácticas del capítulo «Buscar sin mirarlo todo»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un sudoku, resuelto por un programa que no sabe de sudokus
  2. La vuelta, podando
  3. Un horario hecho fórmula
  4. Dos jugadores: podar cuando el otro también piensa
=#

## Preparación
include("../../Librerias/Exacto.jl")
include("../../Librerias/Aproximar.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Un sudoku, resuelto por un programa que no sabe de sudokus
#=
x(f, c, d): en la fila f y la columna c va el número d. Las reglas son 729 variables y unas doce mil condiciones. La
función `resolver` no sabe nada de sudokus: solo supone y deduce, y casi todo lo deduce.
=#
x(f, c, d) = 81(f - 1) + 9(c - 1) + d
function reglas()
    grupos = [[[(f, c) for c in 1:9] for f in 1:9]; [[(f, c) for f in 1:9] for c in 1:9];
              [[(3a + i, 3b + j) for i in 1:3 for j in 1:3] for a in 0:2 for b in 0:2]]
    F = [[x(f, c, d) for d in 1:9] for f in 1:9 for c in 1:9]                       # cada casilla, algún número
    append!(F, [[-x(f, c, d), -x(f, c, e)] for f in 1:9 for c in 1:9 for d in 1:9 for e in d+1:9])
    for g in grupos, d in 1:9
        push!(F, [x(p..., d) for p in g])                                          # cada número, en algún lugar
        append!(F, [[-x(g[i]..., d), -x(g[j]..., d)] for i in 1:9 for j in i+1:9])
    end
    return F
end
texto = "800000000003600000070090200050007000000045700000100030001000068008500010090000400"      # uno muy difícil
pistas = [[x((k - 1) ÷ 9 + 1, (k - 1) % 9 + 1, parse(Int, texto[k]))] for k in 1:81 if texto[k] != '0']
v, pruebas = resolver([pistas; reglas()], 729)
println(length(reglas()), " condiciones, y ", pruebas, " suposiciones:")
foreach(f -> println(join((findfirst(d -> v[x(f, c, d)], 1:9) for c in 1:9), " ")), 1:9)

## 2. La vuelta, podando
#=
Se construye ciudad a ciudad. La cota: lo recorrido, más el árbol que une lo que falta (con los dos extremos). Es la idea
del suelo del capítulo anterior, usada para cortar ramas.
=#
function vuelta_podando(D)
    n = size(D, 1)
    mejor, vuelta, nodos = lo_que_mide(D, desenredar(D, por_el_arbol(D))) + 1e-9, Int[], 0
    function seguir(v, mide, faltan)
        nodos += 1
        if isempty(faltan)
            total = mide + D[v[end], 1]
            total < mejor && ((mejor, vuelta) = (total, v))
            return
        end
        resto = unique([1; v[end]; faltan])
        mide + sum(first, arbol_mas_barato(D[resto, resto])) >= mejor && return
        for c in sort(faltan; by = c -> D[v[end], c])
            seguir([v; c], mide + D[v[end], c], setdiff(faltan, c))
        end
    end
    seguir([1], 0.0, collect(2:n))
    return mejor, nodos
end
for n in (8, 11, 14)
    D = distancias([(rand(), rand()) for _ in 1:n])
    mide, nodos = vuelta_podando(D)
    @printf("%2d ciudades: %.4f (Held y Karp: %.4f), mirando %d casos de %.0e\n", n, mide, mejor_vuelta(D)[1], nodos, factorial(n - 1))
end

## 3. Un horario hecho fórmula
#=
Seis asignaturas y tres franjas. Algunas comparten estudiantes y no pueden coincidir; dos no pueden ser a primera hora.
=#
asignaturas = ["Álgebra", "Cálculo", "Física", "Lógica", "Redes", "Historia"]
chocan = [(1, 2), (1, 3), (2, 3), (3, 4), (4, 5), (2, 5), (5, 6)]
franja(a, h) = 3(a - 1) + h
F = [[[franja(a, h) for h in 1:3] for a in 1:6];
     [[-franja(a, h), -franja(b, h)] for (a, b) in chocan for h in 1:3];
     [[-franja(1, 1)], [-franja(6, 1)]]]
v, _ = resolver(F, 18)
for h in 1:3
    println("franja ", h, ": ", join((asignaturas[a] for a in 1:6 if v[franja(a, h)] && !any(v[franja(a, g)] for g in 1:h-1)), ", "))
end

## 4. Dos jugadores: podar cuando el otro también piensa
#=
En el tres en raya, ¿quién gana si los dos juegan perfectamente? Si ya sé que una jugada me asegura el empate, y en otra el
contrario encuentra una respuesta con la que gana, no hace falta mirar el resto de sus respuestas. Es la poda alfa-beta.
=#
lineas = [(1, 2, 3), (4, 5, 6), (7, 8, 9), (1, 4, 7), (2, 5, 8), (3, 6, 9), (1, 5, 9), (3, 5, 7)]
gana(T, q) = any(l -> all(i -> T[i] == q, l), lineas)
function jugar(T, q, alfa, beta, podar, cuenta)                # lo mejor para quien mueve: 1, 0 o −1
    cuenta[] += 1
    gana(T, -q) && return -1
    all(!=(0), T) && return 0
    mejor = -2
    for i in 1:9
        T[i] == 0 || continue
        T[i] = q
        mejor = max(mejor, -jugar(T, -q, -beta, -max(alfa, mejor), podar, cuenta))
        T[i] = 0
        podar && mejor >= beta && break
    end
    return mejor
end
for podar in (false, true)
    cuenta = Ref(0)
    r = jugar(zeros(Int, 9), 1, -2, 2, podar, cuenta)
    println(podar ? "podando:   " : "sin podar: ", cuenta[], " posiciones; con juego perfecto, ", r == 0 ? "empate" : "gana alguien")
end
