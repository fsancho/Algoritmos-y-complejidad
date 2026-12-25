/* La pieza «baraja»: las mismas cartas, ordenadas a la vez por inserción y por mezcla, de comparación en comparación
   (capítulo «Ordenar una baraja»).

       :::pieza baraja

   Cada barra es una carta; en rojo, las dos que se comparan. Los dos métodos avanzan a la vez.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('baraja', function (div) {
        var N = 26, azar = window.mesaDeCuentas.fijo(11), cartas, pasos, t;
        function insercion(c) {
            var o = c.slice(), P = [];
            for (var i = 1; i < N; i++) {
                for (var h = i; h > 0; h--) {
                    P.push([o.slice(), h - 1, h]);
                    if (o[h] >= o[h - 1]) { break; }
                    var x = o[h]; o[h] = o[h - 1]; o[h - 1] = x;
                }
            }
            P.push([o.slice(), -1, -1]); return P;
        }
        function mezcla(c) {
            var o = c.slice(), P = [];
            (function parte(a, b) {
                if (b - a < 2) { return; }
                var m = a + Math.floor((b - a) / 2); parte(a, m); parte(m, b);
                var i = a, j = m;
                while (i < j && j < b) {
                    P.push([o.slice(), i, j]);
                    if (o[j] < o[i]) { var x = o.splice(j, 1)[0]; o.splice(i, 0, x); j++; }
                    i++;
                }
            })(0, N);
            P.push([o.slice(), -1, -1]); return P;
        }
        function repartir(c) { cartas = c; pasos = [insercion(c), mezcla(c)]; t = 0; }
        function barajar() {
            var c = []; for (var i = 1; i <= N; i++) { c.push(i); }
            for (i = N - 1; i > 0; i--) { var k = Math.floor(azar() * (i + 1)), x = c[i]; c[i] = c[k]; c[k] = x; }
            return c;
        }
        function hechas(k) { return Math.min(t, pasos[k].length - 1); }
        repartir(barajar()); t = 45;
        var mesa = window.mesaDeCuentas(div, {
            alto: function () { return 210; },
            dibujar: function (g, ancho, alto, c) {
                var w = Math.min(20, (ancho - 20) / N), x0 = (ancho - w * N) / 2;
                pasos.forEach(function (P, k) {
                    var p = P[hechas(k)], base = 98 + 106 * k, fin = p[1] < 0;
                    g.fillStyle = c.texto; g.textAlign = 'left';
                    g.fillText((k ? 'Por mezcla: ' : 'Por inserción: ') + hechas(k) + ' comparaciones' + (fin ? ', y ya está' : ''), x0, base - 88);
                    p[0].forEach(function (v, i) {
                        g.fillStyle = i === p[1] || i === p[2] ? c.rojo : c.acento;
                        g.globalAlpha = i === p[1] || i === p[2] || fin ? 1 : 0.55;
                        g.fillRect(x0 + w * i + 1, base - 76 * v / N, w - 2, 76 * v / N);
                    });
                    g.globalAlpha = 1;
                });
            },
            info: function () {
                var a = pasos[0].length - 1, b = pasos[1].length - 1;
                return t >= Math.max(a, b) ? N + ' cartas. Por inserción, <b>' + a + '</b> comparaciones; por mezcla, <b>' + b + '</b>.' :
                    N + ' cartas, y los dos métodos van a la vez: <b>' + t + '</b> comparaciones' + (t >= Math.min(a, b) ? ', y uno ya ha acabado.' : ' cada uno.');
            },
            botones: [['Una comparación', function () { t++; }], ['Diez', function () { t += 10; }],
                ['Hasta el final', function () { t = 1e4; }], ['Otra baraja', function () { repartir(barajar()); }],
                ['Casi ordenada', function () {
                    var c = []; for (var i = 1; i <= N; i++) { c.push(i); }
                    for (i = 0; i < 3; i++) { var k = Math.floor(azar() * (N - 1)), x = c[k]; c[k] = c[k + 1]; c[k + 1] = x; }
                    repartir(c);
                }], ['Al revés', function () { var c = []; for (var i = N; i; i--) { c.push(i); } repartir(c); }]]
        });
        mesa.dibujar();
    });
})();
