/* La pieza «poda»: el árbol de decisiones de una mochila (capítulo «Buscar sin mirarlo todo»).

       :::pieza poda

   Cada nivel es un objeto: a la izquierda, se mete; a la derecha, no. En color, lo que se mira; en gris, lo que se ha
   ahorrado; en rojo, el camino de la mejor solución.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('poda', function (div) {
        var N = 6, azar = window.mesaDeCuentas.fijo(19), O, cabe, modo = 2, ordenados = true, vistos, mejor, camino;
        function otra() { O = []; var s = 0; for (var i = 0; i < N; i++) { var p = 2 + Math.floor(azar() * 9), v = Math.max(1, Math.round(p * (0.6 + 1.3 * azar()))); O.push([p, v]); s += p; } cabe = Math.round(s * 0.5); }
        function buscar() {
            var L = O.slice(); if (ordenados) { L.sort(function (a, b) { return b[1] / b[0] - a[1] / a[0]; }); }
            var porKilo = L.map(function (o, i) { return i; }).sort(function (i, j) { return L[j][1] / L[j][0] - L[i][1] / L[i][0]; });
            vistos = {}; mejor = -1; camino = '';
            function cota(k, q) { var t = 0; for (var z = 0; z < N; z++) { var i = porKilo[z]; if (i < k) { continue; } if (L[i][0] <= q) { t += L[i][1]; q -= L[i][0]; } else { return t + L[i][1] * q / L[i][0]; } } return t; }
            (function ve(k, p, v, c) {
                vistos[c] = p > cabe ? 2 : 1; if (modo > 0 && p > cabe) { return; }
                if (p <= cabe && v > mejor) { mejor = v; camino = c; }
                if (k === N || (modo === 2 && v + cota(k, cabe - p) <= mejor)) { return; }
                ve(k + 1, p + L[k][0], v + L[k][1], c + '1'); ve(k + 1, p, v, c + '0');
            })(0, 0, 0, '');
            return L;
        }
        otra();
        var mesa = window.mesaDeCuentas(div, {
            alto: function () { return 7 * 32 + 8; },
            dibujar: function (g, ancho, alto, c) {
                var L = buscar(), x0 = 78, w = ancho - x0 - 6;
                function X(s) { var a = 0, b = 1; for (var i = 0; i < s.length; i++) { var m = (a + b) / 2; if (s[i] === '1') { b = m; } else { a = m; } } return x0 + w * (a + b) / 2; }
                function Y(s) { return 14 + 32 * s.length; }
                function linea(s, col, gr) { if (s) { var q = s.slice(0, -1); g.strokeStyle = col; g.lineWidth = gr; g.beginPath(); g.moveTo(X(q), Y(q)); g.lineTo(X(s), Y(s)); g.stroke(); } }
                for (var n = 1; n <= N; n++) { for (var k = 0; k < 1 << n; k++) { var s = (k + (1 << n)).toString(2).slice(1); if (!vistos[s]) { linea(s, '#eceef1', 1); } } }
                Object.keys(vistos).forEach(function (s) { linea(s, vistos[s] === 2 ? '#c9b9b6' : c.acento, 1.4); });
                for (n = 1; n <= camino.length; n++) { linea(camino.slice(0, n), c.rojo, 3); }
                Object.keys(vistos).forEach(function (s) { g.beginPath(); g.arc(X(s), Y(s), s.length > 4 ? 2 : 3.2, 0, 7); g.fillStyle = vistos[s] === 2 ? '#c9b9b6' : camino.indexOf(s) === 0 ? c.rojo : c.acento; g.fill(); });
                g.textAlign = 'left'; g.fillStyle = c.texto; L.forEach(function (o, i) { g.fillText(o[0] + ' kg, ' + o[1] + ' €', 4, 14 + 32 * i + 16); });
            },
            info: function () {
                var t = Math.pow(2, N + 1) - 1, v = Object.keys(vistos).length;
                return 'Caben ' + cabe + ' kg, y lo mejor vale <b>' + mejor + ' €</b>. ' + ['Sin podar', 'Podando lo que no cabe', 'Podando también lo que no puede mejorar'][modo] + ', se miran <b>' + v + '</b> de ' + t + ' casos.';
            },
            botones: [['Sin podar', function () { modo = 0; }], ['Podar lo que no cabe', function () { modo = 1; }], ['Podar con cota', function () { modo = 2; }], ['En otro orden', function (b) { ordenados = !ordenados; b.textContent = ordenados ? 'En otro orden' : 'Por valor de cada kilo'; }], ['Otra mochila', otra]]
        });
        mesa.dibujar();
    });
})();
