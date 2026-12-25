/* La pieza «pueblos»: unirlos todos con el menor cable posible (capítulo «Unir todos los pueblos»).

       :::pieza pueblos

   Se unen dos pueblos pulsando en uno y luego en otro (y se separan igual), o se deja elegir al algoritmo de Kruskal. En
   rojo, lo último que ha puesto.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('pueblos', function (div) {
        var N = 12, azar = window.mesaDeCuentas.fijo(17), P, E, marcado = -1, ultimo = -1, ancho0 = 600, H = 230;
        function dist(a, b) { return Math.round(100 * Math.hypot((P[a][0] - P[b][0]) * 2.4, P[a][1] - P[b][1])); }
        function otros() {
            P = []; E = []; marcado = ultimo = -1;
            for (var k = 0; P.length < N && k < 2000; k++) { var q = [0.04 + 0.92 * azar(), 0.08 + 0.84 * azar()]; if (P.every(function (p) { return Math.hypot((p[0] - q[0]) * 2.4, p[1] - q[1]) > 0.24; })) { P.push(q); } }
        }
        function grupos(L) { var g = P.map(function (_, i) { return i; }); L.forEach(function (e) { var a = g[e[0]], b = g[e[1]]; g = g.map(function (x) { return x === b ? a : x; }); }); return g; }
        function todos() { var T = []; for (var i = 0; i < P.length; i++) { for (var j = i + 1; j < P.length; j++) { T.push([i, j]); } } return T.sort(function (x, y) { return dist(x[0], x[1]) - dist(y[0], y[1]); }); }
        function paso() { var g = grupos(E), T = todos(); for (var k = 0; k < T.length; k++) { if (g[T[k][0]] !== g[T[k][1]]) { E.push(T[k]); ultimo = E.length - 1; return true; } } return false; }
        function suma(L) { return L.reduce(function (s, e) { return s + dist(e[0], e[1]); }, 0); }
        function mejor() { var g = E; E = []; while (paso()) { } var s = suma(E); E = g; return s; }
        otros(); for (var z = 0; z < 6; z++) { paso(); }
        var mesa = window.mesaDeCuentas(div, {
            alto: function (a) { ancho0 = a; return H; },
            dibujar: function (g, ancho, alto, c) {
                E.forEach(function (e, k) {
                    var a = P[e[0]], b = P[e[1]]; g.strokeStyle = k === ultimo ? c.rojo : c.acento; g.lineWidth = 3;
                    g.beginPath(); g.moveTo(a[0] * ancho, a[1] * alto); g.lineTo(b[0] * ancho, b[1] * alto); g.stroke();
                    var t = String(dist(e[0], e[1])), x = (a[0] + b[0]) / 2 * ancho, y = (a[1] + b[1]) / 2 * alto;
                    g.lineWidth = 4; g.strokeStyle = '#fff'; g.strokeText(t, x, y - 8); g.fillStyle = c.texto; g.fillText(t, x, y - 8);
                });
                P.forEach(function (p, i) { g.beginPath(); g.arc(p[0] * ancho, p[1] * alto, i === marcado ? 10 : 7, 0, 7); g.fillStyle = i === marcado ? c.rojo : c.acento; g.fill(); g.lineWidth = 2; g.strokeStyle = '#fff'; g.stroke(); });
            },
            info: function () {
                var g = grupos(E), n = g.filter(function (x, i) { return g.indexOf(x) === i; }).length, s = suma(E), m = mejor();
                return '<b>' + E.length + '</b> tramos, <b>' + s + '</b> metros de cable. ' + (n > 1 ? 'Quedan <b>' + n + '</b> grupos separados.' : s === m ? 'Están todos unidos, y no se puede con menos.' : 'Están todos unidos, pero se puede con <b>' + m + '</b>.') +
                    '<br>Pulsa en un pueblo y luego en otro para unirlos o separarlos.';
            },
            pulsar: function (x, y) {
                var i = -1, d = 22; P.forEach(function (p, k) { var r = Math.hypot(p[0] * ancho0 - x, p[1] * H - y); if (r < d) { d = r; i = k; } });
                ultimo = -1;
                if (i < 0 || i === marcado) { marcado = -1; return; }
                if (marcado < 0) { marcado = i; return; }
                var a = Math.min(i, marcado), b = Math.max(i, marcado), n = E.length;
                E = E.filter(function (e) { return e[0] !== a || e[1] !== b; }); if (E.length === n) { E.push([a, b]); }
                marcado = -1;
            },
            botones: [['El más barato que une', paso], ['Hasta el final', function () { while (paso()) { } ultimo = -1; }], ['Quitar todo', function () { E = []; ultimo = -1; }], ['Otros pueblos', otros]]
        });
        mesa.dibujar();
    });
})();
