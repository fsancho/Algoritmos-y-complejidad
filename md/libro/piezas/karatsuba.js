/* La pieza «karatsuba»: multiplicar dos números de 64 cifras, visto como un cuadrado (capítulo «Multiplicar con menos»).

       :::pieza karatsuba

   El cuadrado entero son los 64 × 64 productos de cifras. Al partir por la mitad salen cuatro cuadrados; con el truco de
   Karatsuba bastan tres, y dentro de cada uno pasa lo mismo.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('karatsuba', function (div) {
        var N = 64, k = 1, tres = true;
        var mesa = window.mesaDeCuentas(div, {
            alto: function (ancho) { return Math.min(ancho - 20, 280) + 12; },
            dibujar: function (g, ancho, alto, c) {
                var L = alto - 12, x0 = (ancho - L) / 2;
                g.fillStyle = '#eef0f3'; g.fillRect(x0, 6, L, L);
                (function parte(x, y, l, q) {
                    if (!q) {
                        var h = l > 12 ? 1.5 : l > 6 ? 0.8 : 0.3;
                        g.fillStyle = c.acento; g.fillRect(x + h, y + h, l - 2 * h, l - 2 * h); return;
                    }
                    var m = l / 2;
                    parte(x, y, m, q - 1); parte(x, y + m, m, q - 1); parte(x + m, y + m, m, q - 1);
                    if (!tres) { parte(x + m, y, m, q - 1); }
                })(x0, 6, L, k);
            },
            info: function () {
                var partes = Math.pow(tres ? 3 : 4, k), lado = N / Math.pow(2, k), p = partes * lado * lado;
                return 'Dos números de ' + N + ' cifras. ' + (k ? 'Tras partir ' + k + (k > 1 ? ' veces' : ' vez') + ', <b>' + partes + '</b> productos de ' + lado + (lado > 1 ? ' cifras' : ' cifra') : 'Sin partir, un producto de 64 cifras') +
                    ': en total, <b>' + p + '</b> productos de una cifra' + (p < 4096 ? ', el ' + Math.round(100 * p / 4096) + ' % de los 4096.' : '.');
            },
            botones: [['Partir otra vez', function () { k = Math.min(6, k + 1); }], ['Volver atrás', function () { k = Math.max(0, k - 1); }],
                ['Con cuatro partes', function (b) { tres = !tres; b.textContent = tres ? 'Con cuatro partes' : 'Con tres partes'; }]]
        });
        mesa.dibujar();
    });
})();
