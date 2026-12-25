/* La pieza «tuberias»: cuánta agua cabe de la fuente a la ciudad (capítulo «El cuello de botella»).

       :::pieza tuberias

   Cada tubo dice lo que lleva y lo que cabe. Se añade agua por un camino con sitio cada vez; al acabar, en rojo, el
   cuello de botella. Pulsando en un tubo se ensancha.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('tuberias', function (div) {
        var R = [{p: [[0.06, 0.5], [0.32, 0.16], [0.32, 0.84], [0.68, 0.16], [0.68, 0.84], [0.94, 0.5]], n: ['F', 'A', 'B', 'C', 'D', 'X'],
            t: [[0, 1, 7], [0, 2, 5], [1, 3, 6], [1, 4, 5], [2, 3, 4], [3, 4, 2], [3, 5, 6], [4, 5, 7]]},
        {p: [[0.06, 0.5], [0.3, 0.14], [0.3, 0.86], [0.52, 0.5], [0.72, 0.14], [0.72, 0.86], [0.94, 0.5]], n: ['F', 'A', 'B', 'C', 'D', 'E', 'X'],
            t: [[0, 1, 8], [0, 2, 6], [1, 4, 3], [1, 3, 4], [2, 3, 3], [2, 5, 4], [3, 4, 2], [3, 5, 3], [4, 6, 9], [5, 6, 6]]}];
        var cual = 0, T, f, devolver = true, ruta = [], acabado, w = 600, H = 220;
        function abrir() { T = R[cual].t.map(function (t) { return t.slice(); }); cero(); }
        function cero() { f = T.map(function () { return 0; }); ruta = []; acabado = false; }
        function alcanza() {
            var prev = {0: null}, cola = [0];
            for (var k = 0; k < cola.length; k++) {
                T.forEach(function (t, i) {
                    if (t[0] === cola[k] && f[i] < t[2] && prev[t[1]] === undefined) { prev[t[1]] = [i, 1]; cola.push(t[1]); }
                    if (devolver && t[1] === cola[k] && f[i] > 0 && prev[t[0]] === undefined) { prev[t[0]] = [i, -1]; cola.push(t[0]); }
                });
            }
            return prev;
        }
        function paso() {
            var prev = alcanza(), v = R[cual].p.length - 1; ruta = [];
            if (prev[v] === undefined) { acabado = true; return false; }
            while (v) { var q = prev[v]; ruta.push(q); v = q[1] > 0 ? T[q[0]][0] : T[q[0]][1]; }
            var m = Math.min.apply(null, ruta.map(function (q) { return q[1] > 0 ? T[q[0]][2] - f[q[0]] : f[q[0]]; }));
            ruta.forEach(function (q) { f[q[0]] += q[1] * m; }); acabado = false; return true;
        }
        function total() { return T.reduce(function (s, t, i) { return s + (t[0] === 0 ? f[i] : 0); }, 0); }
        abrir(); paso();
        var mesa = window.mesaDeCuentas(div, {
            alto: function (a) { w = a; return H; },
            dibujar: function (g, ancho, alto, c) {
                var P = R[cual].p, lado = acabado && devolver ? alcanza() : {};
                T.forEach(function (t, i) {
                    var a = P[t[0]], b = P[t[1]], x = a[0] * ancho, y = a[1] * alto, X = b[0] * ancho, Y = b[1] * alto, L = Math.hypot(X - x, Y - y), u = (X - x) / L, v = (Y - y) / L;
                    var q = ruta.filter(function (r) { return r[0] === i; })[0], cuello = acabado && devolver && lado[t[0]] !== undefined && lado[t[1]] === undefined, gr = 3 + 1.6 * t[2];
                    g.strokeStyle = '#dfe3e9'; g.lineWidth = gr; g.beginPath(); g.moveTo(x, y); g.lineTo(X, Y); g.stroke();
                    if (f[i]) { g.strokeStyle = cuello ? c.rojo : c.acento; g.globalAlpha = q || cuello ? 1 : 0.5; g.lineWidth = 3 + 1.6 * f[i] - (f[i] < t[2] ? 2 : 0); g.beginPath(); g.moveTo(x, y); g.lineTo(X, Y); g.stroke(); g.globalAlpha = 1; }
                    var k = 0.66, mx = x + (X - x) * k, my = y + (Y - y) * k; g.fillStyle = f[i] ? '#fff' : c.texto; g.beginPath(); g.moveTo(mx + 6 * u, my + 6 * v); g.lineTo(mx - 4 * u - 5 * v, my - 4 * v + 5 * u); g.lineTo(mx - 4 * u + 5 * v, my - 4 * v - 5 * u); g.fill();
                    g.font = 'bold 12px system-ui, sans-serif'; var tx = x + (X - x) * 0.4, ty = y + (Y - y) * 0.4 - gr / 2 - 8, s = f[i] + ' de ' + t[2] + (q && q[1] < 0 ? ' (devuelve)' : '');
                    g.lineWidth = 4; g.strokeStyle = '#fff'; g.strokeText(s, tx, ty); g.fillStyle = cuello ? c.rojo : c.texto; g.fillText(s, tx, ty);
                });
                P.forEach(function (p, i) { g.beginPath(); g.arc(p[0] * ancho, p[1] * alto, 13, 0, 7); g.fillStyle = c.acento; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 2; g.stroke(); g.fillStyle = '#fff'; g.fillText(R[cual].n[i], p[0] * ancho, p[1] * alto + 0.5); });
            },
            info: function () {
                return 'De la fuente (F) a la ciudad (X) llegan <b>' + total() + '</b> litros por segundo. ' + (!acabado ? 'En fuerte, el último camino.' : devolver ? 'No cabe más: en rojo, el cuello de botella.' : 'No queda ningún camino libre, y sin devolver agua no se puede seguir.') + '<br>Pulsa en un tubo para ensancharlo un litro.';
            },
            pulsar: function (x, y) {
                var P = R[cual].p, d = 16, i = -1; T.forEach(function (t, k) { var a = P[t[0]], b = P[t[1]], ax = a[0] * w, ay = a[1] * H, bx = b[0] * w, by = b[1] * H, L = Math.pow(bx - ax, 2) + Math.pow(by - ay, 2), q = Math.max(0, Math.min(1, ((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / L)), r = Math.hypot(ax + q * (bx - ax) - x, ay + q * (by - ay) - y); if (r < d) { d = r; i = k; } });
                if (i >= 0) { T[i][2]++; cero(); while (paso()) { } }
            },
            botones: [['Un camino más', paso], ['Hasta el final', function () { while (paso()) { } }], ['Vaciar', cero],
                ['Sin devolver', function (b) { devolver = !devolver; b.textContent = devolver ? 'Sin devolver' : 'Pudiendo devolver'; cero(); while (paso()) { } }],
                ['Otra red', function () { cual = 1 - cual; abrir(); while (paso()) { } }]]
        });
        mesa.dibujar();
    });
})();
