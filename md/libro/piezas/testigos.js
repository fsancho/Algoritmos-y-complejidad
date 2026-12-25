/* La pieza «testigos»: qué números delatan que otro es compuesto (capítulo «Dudar un poco»).

       :::pieza testigos

   Cada casilla es un número a, de 1 a n − 1. En color, los que delatan que n es compuesto; en gris, los que callan. Al
   pulsar en una se ve qué ha pasado; «Preguntar a uno al azar» lleva la cuenta.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('testigos', function (div) {
        var LISTA = [91, 97, 221, 341, 561, 703], k = 0, fermat = false, preguntas = [], w = 600, C, L, azar = window.mesaDeCuentas.fijo(5);
        function pot(a, e, n) { var r = 1; a %= n; while (e > 0) { if (e & 1) { r = r * a % n; } a = a * a % n; e >>= 1; } return r; }
        function delata(a) { // los números son pequeños: sin problemas de tamaño
            var n = LISTA[k]; if (fermat) { return pot(a, n - 1, n) !== 1; }
            var d = n - 1, s = 0; while (d % 2 === 0) { d /= 2; s++; }
            var x = pot(a, d, n); if (x === 1 || x === n - 1) { return false; }
            while (--s > 0) { x = x * x % n; if (x === n - 1) { return false; } } return true;
        }
        function medir(a) { w = a; var n = LISTA[k] - 1; L = 24; while (L > 9 && Math.ceil(n / Math.floor(w / L)) * L > 260) { L--; } C = Math.floor(w / L); return Math.ceil(n / C) * L + 4; }
        var mesa = window.mesaDeCuentas(div, {
            alto: medir,
            dibujar: function (g, ancho, alto, c) {
                medir(ancho); var x0 = (ancho - C * L) / 2; g.textAlign = 'center'; g.font = '10px sans-serif';
                for (var a = 1; a < LISTA[k]; a++) {
                    var x = x0 + ((a - 1) % C) * L, y = 2 + Math.floor((a - 1) / C) * L, s = delata(a);
                    g.fillStyle = s ? c.acento : '#d5d8dd'; g.fillRect(x, y, L - 1.5, L - 1.5);
                    if (L > 20) { g.fillStyle = s ? '#fff' : c.texto; g.fillText(a, x + L / 2 - 1, y + L / 2 + 3); }
                    if (preguntas.indexOf(a) >= 0) { g.strokeStyle = c.rojo; g.lineWidth = 2.5; g.strokeRect(x, y, L - 1.5, L - 1.5); }
                }
            },
            info: function () {
                var n = LISTA[k], t = 0; for (var a = 2; a < n - 1; a++) { if (delata(a)) { t++; } }
                var s = '¿Es primo <b>' + n + '</b>? ', u = preguntas[preguntas.length - 1];
                if (u) { s += 'El ' + u + (delata(u) ? ' lo delata: <b>es compuesto</b>, seguro. ' : ' calla. '); if (!preguntas.some(delata)) { s += 'Han callado los ' + preguntas.length + ' que has probado. '; } }
                return s + 'Entre 2 y ' + (n - 2) + ', lo delatan <b>' + t + '</b> de ' + (n - 3) + ' (' + Math.round(100 * t / (n - 3)) + ' %).';
            },
            pulsar: function (x, y) { var i = Math.floor((x - (w - C * L) / 2) / L), a = 1 + i + Math.floor((y - 2) / L) * C; if (i >= 0 && i < C && a >= 1 && a < LISTA[k]) { preguntas.push(a); } },
            botones: [['Preguntar a uno al azar', function () { preguntas.push(2 + Math.floor(azar() * (LISTA[k] - 3))); }], ['Con la prueba de Fermat', function (b) { fermat = !fermat; preguntas = []; b.textContent = fermat ? 'Con la de Miller y Rabin' : 'Con la prueba de Fermat'; }], ['Otro número', function () { k = (k + 1) % LISTA.length; preguntas = []; }]]
        });
        mesa.dibujar();
    });
})();
