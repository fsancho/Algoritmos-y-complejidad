/* La pieza «doble»: cuánto tarda un programa cuando se doblan los datos (capítulo «El doble de datos»).

       :::pieza doble

   Con mil datos tarda un segundo, sea cual sea su manera de crecer. Se elige cómo crece y se doblan los datos; cada barra
   es el tiempo de un tamaño. Sin azar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('doble', function (div) {
        var lg = Math.log2, F = [
            ['log₂ n', function (n) { return Math.log10(lg(n) / lg(1000)); }], ['n', function (n) { return Math.log10(n / 1000); }],
            ['n·log₂ n', function (n) { return Math.log10(n * lg(n) / (1000 * lg(1000))); }], ['n²', function (n) { return 2 * Math.log10(n / 1000); }],
            ['n³', function (n) { return 3 * Math.log10(n / 1000); }], ['2ⁿ', function (n) { return (n - 1000) * Math.log10(2); }]], cual = 3, d = 3;
        // (los tiempos, por su logaritmo decimal: 2ⁿ no cabe de otra manera)
        function tiempo(l) {
            if (l > 17.6) { return l > 40 ? 'un número de años de ' + Math.round(l - 7.5).toLocaleString('es') + ' cifras' : 'más que la edad del universo'; }
            var s = Math.pow(10, l), U = [[31557600, 'año', 'años'], [86400, 'día', 'días'], [3600, 'hora', 'horas'], [60, 'minuto', 'minutos'], [1, 'segundo', 'segundos']];
            for (var i = 0; i < 5; i++) { if (s >= U[i][0] * 0.9999) { var v = s / U[i][0], t = v < 9.95 ? String(Math.round(v * 10) / 10) : Math.round(v).toLocaleString('es'); return t + ' ' + U[i][t === '1' ? 1 : 2]; } }
        }
        var mesa = window.mesaDeCuentas(div, {
            alto: function () { return 24 + 24 * 8; },
            dibujar: function (g, ancho, alto, c) {
                var f = F[cual][1], x0 = 74, lleno = ancho - x0 - 130, max = Math.pow(10, Math.min(300, f(1000 * Math.pow(2, d))));
                for (var k = 0; k <= d; k++) {
                    var n = 1000 * Math.pow(2, k), l = f(n), y = 22 + 24 * k, w = Math.max(1.5, lleno * Math.min(1, Math.pow(10, Math.min(300, l)) / max));
                    g.fillStyle = c.texto; g.textAlign = 'right'; g.fillText(n.toLocaleString('es'), x0 - 8, y);
                    g.fillStyle = k === d ? c.rojo : c.acento; g.fillRect(x0, y - 8, w, 16);
                    g.fillStyle = c.texto; g.textAlign = 'left'; g.fillText(tiempo(l), Math.min(x0 + w + 6, l > 17.6 ? x0 + 8 : 1e9), l > 17.6 ? y : y);
                    if (l > 17.6) { g.fillStyle = '#fff'; g.fillText(tiempo(l), x0 + 8, y); }
                }
                g.textAlign = 'center';
            },
            info: function () {
                var f = F[cual][1], n = 1000 * Math.pow(2, d), r = d ? Math.pow(10, Math.min(300, f(n) - f(n / 2))) : 1;
                return 'El coste crece como <b>' + F[cual][0] + '</b>. Con 1000 datos tarda 1 segundo; con <b>' + n.toLocaleString('es') + '</b>, <b>' + tiempo(f(n)) + '</b>.' +
                    (d ? '<br>El último doble ha multiplicado el tiempo por <b>' + (r > 1e6 ? 'más de un millón' : String(Math.round(r * 100) / 100)) + '</b>.' : '');
            },
            botones: [['El doble de datos', function () { d = Math.min(7, d + 1); }], ['La mitad', function () { d = Math.max(0, d - 1); }]]
                .concat(F.map(function (f, i) { return [f[0], function () { cual = i; }]; }))
        });
        mesa.dibujar();
    });
})();
