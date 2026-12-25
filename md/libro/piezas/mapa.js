/* La pieza «mapa»: el algoritmo de Dijkstra en un mapa de casillas (capítulo «El camino más corto»).

       :::pieza mapa

   Las casillas oscuras son monte: cruzarlas cuesta más. La mancha azul crece desde la salida por orden de distancia; al
   llegar al destino, en rojo, el camino. Se pulsa en una casilla para cambiar el destino.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('mapa', function (div) {
        var C = 26, F = 13, azar = window.mesaDeCuentas.fijo(31), llano = false, monte, dist, previo, cerrado, orden, s = 6 * C + 3, t = 4 * C + 22, w = 10, x0 = 0;
        function terreno() {
            monte = []; for (var i = 0; i < C * F; i++) { monte.push(1); }
            for (var k = 0; k < 9; k++) { var c = Math.floor(azar() * C), f = Math.floor(azar() * F), r = 1.5 + 2.5 * azar(), q = 3 + Math.floor(azar() * 5);
                for (i = 0; i < C * F; i++) { var d = Math.hypot(i % C - c, Math.floor(i / C) - f); if (d < r) { monte[i] = Math.max(monte[i], Math.round(q * (1 - d / r) + 2)); } } }
        }
        function coste(i) { return llano ? 1 : monte[i]; }
        function empezar() { dist = monte.map(function () { return Infinity; }); previo = monte.map(function () { return -1; }); cerrado = monte.map(function () { return false; }); orden = 0; dist[s] = 0; }
        function paso() {
            if (cerrado[t]) { return false; }
            var u = -1; for (var i = 0; i < C * F; i++) { if (!cerrado[i] && dist[i] < Infinity && (u < 0 || dist[i] < dist[u])) { u = i; } }
            cerrado[u] = true; orden++;
            [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) {
                var c = u % C + d[0], f = Math.floor(u / C) + d[1], v = f * C + c;
                if (c >= 0 && c < C && f >= 0 && f < F && dist[u] + coste(v) < dist[v]) { dist[v] = dist[u] + coste(v); previo[v] = u; }
            });
            return true;
        }
        function pasos(n) { for (var i = 0; i < n && paso(); i++) { } }
        terreno(); empezar(); pasos(90);
        var mesa = window.mesaDeCuentas(div, {
            alto: function (ancho) { return Math.min(24, (ancho - 10) / C) * F + 4; },
            dibujar: function (g, ancho, alto, c) {
                w = Math.min(24, (ancho - 10) / C); x0 = (ancho - w * C) / 2;
                var max = 1; dist.forEach(function (d, i) { if (cerrado[i]) { max = Math.max(max, d); } });
                for (var i = 0; i < C * F; i++) {
                    var x = x0 + w * (i % C), y = 2 + w * Math.floor(i / C), m = coste(i);
                    g.fillStyle = 'rgb(' + [246 - 17 * m, 243 - 17 * m, 234 - 19 * m].join(',') + ')'; g.fillRect(x, y, w - 0.5, w - 0.5);
                    if (cerrado[i]) { g.globalAlpha = 0.2 + 0.4 * dist[i] / max; g.fillStyle = c.acento; g.fillRect(x, y, w - 0.5, w - 0.5); g.globalAlpha = 1; }
                }
                function centro(i) { return [x0 + w * (i % C + 0.5) - 0.25, 2 + w * (Math.floor(i / C) + 0.5) - 0.25]; }
                if (cerrado[t]) { g.strokeStyle = c.rojo; g.lineWidth = Math.max(2.5, w / 6); g.lineJoin = 'round'; g.beginPath(); for (var v = t; v >= 0; v = previo[v]) { g.lineTo.apply(g, centro(v)); } g.stroke(); }
                [s, t].forEach(function (v, k) { var p = centro(v); g.fillStyle = k ? c.rojo : c.acento; g.strokeStyle = '#fff'; g.lineWidth = 2; g.beginPath(); g.arc(p[0], p[1], w * 0.38, 0, 7); g.fill(); g.stroke(); });
            },
            info: function () {
                return '<b>' + orden + '</b> casillas cerradas de ' + C * F + (cerrado[t] ? '. El camino más corto cuesta <b>' + dist[t] + '</b>.' : '. Se cierra siempre la más cercana de las que faltan.') + '<br>Pulsa en una casilla para llevar allí el destino.';
            },
            pulsar: function (x, y) { var c = Math.floor((x - x0) / w), f = Math.floor((y - 2) / w); if (c >= 0 && c < C && f >= 0 && f < F && f * C + c !== s) { t = f * C + c; empezar(); pasos(1e4); } },
            botones: [['Diez casillas', function () { pasos(10); }], ['Hasta llegar', function () { pasos(1e4); }], ['Desde el principio', empezar],
                ['Todo llano', function (b) { llano = !llano; b.textContent = llano ? 'Con monte' : 'Todo llano'; empezar(); pasos(1e4); }], ['Otro mapa', function () { terreno(); empezar(); pasos(1e4); }]]
        });
        mesa.dibujar();
    });
})();
