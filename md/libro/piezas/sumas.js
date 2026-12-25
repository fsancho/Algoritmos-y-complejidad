/* La pieza «sumas»: repartir una herencia a partes iguales (capítulo «Fácil de comprobar»).

       :::pieza sumas

   Cada objeto es una barra con su valor. Al pulsarlo cambia de lado. Dice la diferencia, y cuántos repartos hay.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('sumas', function (div) {
        var azar = window.mesaDeCuentas.fijo(41), n = 10, V, L, vistos = null, sitios = [];
        function otra() {
            var s; do { V = []; s = 0; for (var i = 0; i < n; i++) { var v = 11 + Math.floor(azar() * 88); V.push(v); s += v; } } while (s % 2 || !cuantos());
            V.sort(function (a, b) { return b - a; }); L = V.map(function () { return 0; }); vistos = null;
        }
        function cuantos() { var s = V.reduce(function (a, b) { return a + b; }, 0), P = [1]; for (var k = 1; k <= s / 2; k++) { P.push(0); } V.forEach(function (v) { for (k = s / 2; k >= v; k--) { P[k] += P[k - v]; } }); return P[s / 2] / 2; }
        function suma(q) { return V.reduce(function (a, v, i) { return a + (L[i] === q ? v : 0); }, 0); }
        otra(); V.forEach(function (_, i) { L[i] = i % 2; });
        var mesa = window.mesaDeCuentas(div, {
            alto: function () { return 128; },
            dibujar: function (g, ancho, alto, c) {
                var total = suma(0) + suma(1), k = (ancho - 20 - 3 * n) / total, medio = 10 + (total / 2) * k + 1.5 * n; sitios = [];
                [0, 1].forEach(function (q) {
                    var x = 10, y = 24 + 50 * q;
                    g.textAlign = 'left'; g.fillStyle = c.texto; g.fillText((q ? 'Para la segunda persona: ' : 'Para la primera persona: ') + suma(q), 10, y - 11); g.textAlign = 'center';
                    V.forEach(function (v, i) { if (L[i] !== q) { return; } var w = v * k; g.fillStyle = q ? c.rojo : c.acento; g.fillRect(x, y, w, 26); if (w > 13) { g.fillStyle = '#fff'; g.fillText(v, x + w / 2, y + 13.5); } sitios.push([x, y, w, i]); x += w + 3; });
                });
                g.strokeStyle = c.texto; g.setLineDash([4, 4]); g.lineWidth = 1; g.beginPath(); g.moveTo(medio, 18); g.lineTo(medio, 106); g.stroke(); g.setLineDash([]); g.fillStyle = c.texto; g.fillText('la mitad', medio, 116);
            },
            info: function () {
                var d = Math.abs(suma(0) - suma(1));
                return (d ? 'Diferencia: <b>' + d + '</b>.' : '<b>Reparto justo.</b> Comprobarlo ha sido sumar.') + ' Con ' + n + ' objetos hay <b>' + Math.pow(2, n - 1).toLocaleString('es') + '</b> repartos distintos' + (vistos === null ? '.' : ', y son justos <b>' + vistos.toLocaleString('es') + '</b>.') + '<br>Pulsa en un objeto para cambiarlo de lado.';
            },
            pulsar: function (x, y) { sitios.forEach(function (s) { if (x >= s[0] && x <= s[0] + s[2] && y >= s[1] - 4 && y <= s[1] + 30) { L[s[3]] = 1 - L[s[3]]; } }); },
            botones: [['Otra herencia', function () { otra(); }], ['Dos objetos más', function () { n = Math.min(24, n + 2); otra(); }], ['Dos menos', function () { n = Math.max(6, n - 2); otra(); }], ['¿Cuántos son justos?', function () { vistos = cuantos(); }]]
        });
        mesa.dibujar();
    });
})();
