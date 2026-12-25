/* La pieza «charlas»: una sala y muchas charlas que se solapan (capítulo «Coger lo mejor ahora»).

       :::pieza charlas

   Se eligen pulsando en ellas, o con una regla. En claro, las que ya no caben. Dice cuántas hay y cuántas podría haber.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('charlas', function (div) {
        var dias = [
            [[9, 11.5], [9.5, 10.5], [11, 12], [10.5, 14], [12, 13], [12.5, 15], [13, 14.5], [14.5, 16], [9, 9.5], [15.5, 18], [16, 17.5], [17.5, 19]],
            [[9, 19], [9.5, 12], [11.5, 13], [12.5, 15], [14.5, 16], [15.5, 18], [9.5, 10.5], [10.5, 11.75], [17.5, 19], [13, 14.75], [16, 17.75]],
            [[9, 12.5], [12, 13.25], [13, 16.5], [16, 17.25], [17, 19], [9.5, 11], [9.25, 10.5], [14, 15], [10.5, 12.25], [15, 16.25]]], dia = 0, sel = [], regla = '';
        function choca(a, b) { return a[0] < b[1] && b[0] < a[1]; }
        function por(f) { var C = dias[dia], r = []; C.map(function (c, i) { return i; }).sort(function (i, j) { return f(C[i]) - f(C[j]); }).forEach(function (i) { if (!r.some(function (k) { return choca(C[i], C[k]); })) { r.push(i); } }); return r; }
        function fila() { var F = [], C = dias[dia]; return C.map(function (c) { for (var k = 0; ; k++) { if (!F[k]) { F[k] = []; } if (!F[k].some(function (d) { return d[0] < c[1] + 0.1 && c[0] < d[1] + 0.1; })) { F[k].push(c); return k; } } }); }
        var H = 26, X = function () { return 0; }, mesa = window.mesaDeCuentas(div, {
            alto: function () { return 5 * H + 26; },
            dibujar: function (g, ancho, alto, c) {
                X = function (t) { return 10 + (ancho - 20) * (t - 9) / 10; };
                var C = dias[dia], F = fila();
                for (var t = 9; t <= 19; t++) { g.fillStyle = c.gris; g.fillRect(X(t), 0, 1, alto - 18); g.fillStyle = c.texto; g.fillText(t, X(t), alto - 8); }
                C.forEach(function (a, i) {
                    var es = sel.indexOf(i) >= 0, no = !es && sel.some(function (k) { return choca(a, C[k]); });
                    g.globalAlpha = no ? 0.25 : 1; g.fillStyle = es ? c.rojo : c.acento;
                    g.fillRect(X(a[0]) + 1.5, 3 + H * F[i], X(a[1]) - X(a[0]) - 3, H - 7); g.globalAlpha = 1;
                });
            },
            info: function () {
                var m = por(function (c) { return c[1]; }).length;
                return (regla ? 'Regla: ' + regla + '. ' : '') + '<b>' + sel.length + '</b> charlas elegidas' + (sel.length === m ? ': no caben más.' : '; con otra elección caben <b>' + m + '</b>.');
            },
            pulsar: function (x, y) {
                var C = dias[dia], F = fila();
                C.forEach(function (a, i) {
                    if (x > X(a[0]) && x < X(a[1]) && y > 3 + H * F[i] && y < H * (F[i] + 1)) {
                        regla = ''; if (sel.indexOf(i) >= 0) { sel = sel.filter(function (k) { return k !== i; }); } else { sel = sel.filter(function (k) { return !choca(a, C[k]); }); sel.push(i); }
                    }
                });
            },
            botones: [['La que antes empieza', function () { sel = por(function (c) { return c[0] + c[1] / 1000; }); regla = 'la que antes empieza'; }],
                ['La más corta', function () { sel = por(function (c) { return c[1] - c[0]; }); regla = 'la más corta'; }],
                ['La que antes acaba', function () { sel = por(function (c) { return c[1]; }); regla = 'la que antes acaba'; }],
                ['Ninguna', function () { sel = []; regla = ''; }], ['Otro día', function () { dia = (dia + 1) % dias.length; sel = []; regla = ''; }]]
        });
        mesa.dibujar();
    });
})();
