/* La pieza «edicion»: la tabla de la distancia entre dos palabras, casilla a casilla (capítulo «No calcular dos veces»).

       :::pieza edicion

   Cada casilla se calcula con tres vecinas. Al acabar, el camino (en rojo) dice qué cambios hay que hacer.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('edicion', function (div) {
        var P = [['ALGORITMO', 'LOGARITMO'], ['TEJADO', 'TECLADO'], ['SÁBADO', 'DOMINGO'], ['MURCIÉLAGO', 'CIÉNAGA']], cual = 0, D, hechas, a, b;
        function empezar() {
            a = P[cual][0]; b = P[cual][1]; hechas = 0; D = [];
            for (var i = 0; i <= a.length; i++) { D.push([]); for (var j = 0; j <= b.length; j++) { D[i].push(i && j ? Math.min(D[i - 1][j] + 1, D[i][j - 1] + 1, D[i - 1][j - 1] + (a[i - 1] !== b[j - 1])) : i + j); } }
        }
        function total() { return a.length * b.length; }
        function camino() {
            var i = a.length, j = b.length, C = [[i, j]], t = [];
            while (i || j) {
                if (i && j && D[i][j] === D[i - 1][j - 1] + (a[i - 1] !== b[j - 1])) { if (a[i - 1] !== b[j - 1]) { t.push('cambiar ' + a[i - 1] + ' por ' + b[j - 1]); } i--; j--; }
                else if (i && D[i][j] === D[i - 1][j] + 1) { t.push('borrar ' + a[i - 1]); i--; }
                else { t.push('añadir ' + b[j - 1]); j--; }
                C.push([i, j]);
            }
            return [C, t.reverse()];
        }
        empezar(); hechas = 31;
        var mesa = window.mesaDeCuentas(div, {
            alto: function () { return 12 * 23 + 6; },
            dibujar: function (g, ancho, alto, c) {
                var w = Math.min(34, (ancho - 10) / (b.length + 2)), h = 23, x0 = (ancho - w * (b.length + 2)) / 2, fin = hechas >= total(), en = {};
                if (fin) { camino()[0].forEach(function (p) { en[p] = 1; }); }
                var i1 = Math.floor(hechas / b.length) + 1, j1 = hechas % b.length + 1;
                g.font = '13px system-ui, sans-serif';
                for (var i = -1; i <= a.length; i++) {
                    for (var j = -1; j <= b.length; j++) {
                        var x = x0 + w * (j + 1), y = 3 + h * (i + 1), k = (i - 1) * b.length + j - 1;
                        if (i < 0 || j < 0) {
                            var l = i < 0 ? (j > 0 ? b[j - 1] : '') : (i > 0 ? a[i - 1] : '');
                            g.fillStyle = c.acento; g.font = 'bold 13px system-ui, sans-serif'; g.fillText(l, x + w / 2, y + h / 2); g.font = '13px system-ui, sans-serif'; continue;
                        }
                        var lista = !i || !j || k < hechas, usa = !fin && ((i === i1 - 1 && (j === j1 || j === j1 - 1)) || (i === i1 && j === j1 - 1)), esta = !fin && i === i1 && j === j1;
                        g.fillStyle = en[[i, j]] ? c.rojo : esta ? '#f6d9d5' : usa ? '#c9d6e6' : lista ? '#eef1f5' : '#fafafa';
                        g.fillRect(x + 1, y + 1, w - 2, h - 2);
                        if (lista) { g.fillStyle = en[[i, j]] ? '#fff' : c.texto; g.fillText(D[i][j], x + w / 2, y + h / 2); }
                    }
                }
            },
            info: function () {
                if (hechas < total()) { return '<b>' + hechas + '</b> casillas de ' + total() + '. La siguiente (en rosa) sale de las tres azules: el menor de «arriba + 1», «izquierda + 1» y «diagonal, + 1 si las letras son distintas».'; }
                return 'De ' + a + ' a ' + b + ' hay <b>' + D[a.length][b.length] + '</b> cambios: ' + camino()[1].join(', ') + '.';
            },
            botones: [['Una casilla', function () { hechas = Math.min(total(), hechas + 1); }], ['Una fila', function () { hechas = Math.min(total(), hechas + b.length); }],
                ['Hasta el final', function () { hechas = total(); }], ['Desde el principio', function () { hechas = 0; }], ['Otras palabras', function () { cual = (cual + 1) % P.length; empezar(); hechas = total(); }]]
        });
        mesa.dibujar();
    });
})();
