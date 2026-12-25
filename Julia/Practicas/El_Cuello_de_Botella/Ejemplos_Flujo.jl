#=
Ejemplos_Flujo.jl — prácticas del capítulo «El cuello de botella»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Separar una figura del fondo
  2. ¿Puede ganar todavía la liga mi equipo?
  3. Cuántas parejas se forman cuando todo el mundo tiene pocas opciones
  4. Qué tubos sirve de algo ensanchar
=#

## Preparación
include("../../Librerias/Flujo.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Separar una figura del fondo
#=
Una imagen de 10 × 20 puntos con una figura clara y mucho ruido. Cada punto se une a la fuente (cuanto más claro, más) y a
la ciudad (cuanto más oscuro, más), y a sus vecinos: separar dos vecinos cuesta. El corte más barato limpia el ruido.
=#
F, C = 10, 20
figura = [hypot((f - 5.5) / 3.2, (c - 10.5) / 6) < 1 for f in 1:F, c in 1:C]
imagen = clamp.(0.7 .* figura .+ 0.15 .+ 0.27 .* randn(F, C), 0, 1)
lugar(f, c) = (f - 1) * C + c
s, t = F * C + 1, F * C + 2
tubos = Tuple{Int, Int, Int}[]
for f in 1:F, c in 1:C
    push!(tubos, (s, lugar(f, c), round(Int, 100 * imagen[f, c])), (lugar(f, c), t, round(Int, 100 * (1 - imagen[f, c]))))
    for (g, d) in ((f + 1, c), (f, c + 1))
        g <= F && d <= C && push!(tubos, (lugar(f, c), lugar(g, d), 45), (lugar(g, d), lugar(f, c), 45))
    end
end
lado = Set(flujo_maximo(t, tubos, s, t).lado)
for f in 1:F
    println(join(imagen[f, c] > 0.5 ? "█" : "·" for c in 1:C), "    ", join(lugar(f, c) in lado ? "█" : "·" for c in 1:C))
end
println("puntos mal, sin más: ", count((imagen .> 0.5) .!= figura), "    con el corte: ",
        count((lugar(f, c) in lado) != figura[f, c] for f in 1:F, c in 1:C))

## 2. ¿Puede ganar todavía la liga mi equipo?
#=
Quedan partidos por jugar entre los demás. Si mi equipo ganara todos los suyos llegaría a M victorias. ¿Se pueden repartir
las victorias que faltan sin que nadie pase de M? Cada partido es un litro que va a uno de sus dos equipos.
=#
function aun_puede(victorias, quedan, M)
    p, e = length(quedan), length(victorias)
    any(>(M), victorias) && return false
    s, t = p + e + 1, p + e + 2
    tubos = [[(s, k, q[3]) for (k, q) in enumerate(quedan)];
             [(k, p + q[j], q[3]) for (k, q) in enumerate(quedan) for j in 1:2];
             [(p + i, t, M - victorias[i]) for i in 1:e]]
    return flujo_maximo(t, tubos, s, t).total == sum(q -> q[3], quedan)
end
# tres rivales con 80, 79 y 78 victorias, y los partidos que quedan entre ellos
quedan = [(1, 2, 4), (1, 3, 3), (2, 3, 4)]
for M in 80:84
    println("si llegamos a ", M, ": ", aun_puede([80, 79, 78], quedan, M) ? "aún es posible" : "eliminados")
end

## 3. Cuántas parejas se forman cuando todo el mundo tiene pocas opciones
# 100 personas y 100 tareas; cada persona sabe hacer k, elegidas al azar.
for k in 1:4
    medio = mean(count(>(0), emparejar([randperm(100)[1:k] for _ in 1:100], 100)) for _ in 1:3)
    @printf("con %d %s por persona, tienen tarea %.0f de 100\n", k, k == 1 ? "opción" : "opciones", medio)
end

## 4. Qué tubos sirve de algo ensanchar
# Se ensancha cada uno en 1 y se mira si llega más. Con dos cuellos de botella en fila, puede que no sirva ninguno.
red = [(1, 2, 7), (1, 3, 5), (2, 4, 6), (2, 5, 5), (3, 4, 4), (4, 5, 2), (4, 6, 6), (5, 6, 7)]
antes = flujo_maximo(6, red, 1, 6).total
for k in eachindex(red)
    otra = copy(red)
    otra[k] = (red[k][1], red[k][2], red[k][3] + 1)
    println(red[k], flujo_maximo(6, otra, 1, 6).total > antes ? "  sirve" : "")
end
