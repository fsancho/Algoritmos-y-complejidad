/* La pieza «viaje»: una vuelta por todas las ciudades (capítulo «Casi lo mejor»).

       :::pieza viaje

   Se hace la vuelta pulsando en las ciudades por orden, o con uno de los métodos. Dice lo que mide y cuánto podría sobrarle
   como mucho, comparándola con algo que ninguna vuelta puede bajar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('viaje', function (div) {
        var N = 16, azar = window.mesaDeCuentas.fijo(29), P, R, arbol = [], modo, w = 600, H = 250;
        function d(a, b) { return Math.round(100 * Math.hypot((P[a][0] - P[b][0]) * 2.3, P[a][1] - P[b][1])); }
        function otras() { P = []; for (var k = 0; P.length < N && k < 3000; k++) { var q = [0.04 + 0.92 * azar(), 0.07 + 0.86 * azar()]; if (P.every(function (p) { return Math.hypot((p[0] - q[0]) * 2.3, p[1] - q[1]) > 0.2; })) { P.push(q); } } R = []; arbol = []; modo = ''; }
        function mide(r) { return r.reduce(function (s, a, i) { return s + (i + 1 < r.length || r.length === P.length ? d(a, r[(i + 1) % r.length]) : 0); }, 0); }
        function prim(sin) {
            var A = [], en = {}, ini = sin === 0 ? 1 : 0, faltan = P.length - (sin === undefined ? 1 : 2); en[ini] = 1;
            while (faltan-- > 0) { var m = null; for (var a in en) { for (var b = 0; b < P.length; b++) { if (!en[b] && b !== sin && (!m || d(+a, b) < m[2])) { m = [+a, b, d(+a, b)]; } } } en[m[1]] = 1; A.push(m); }
            return A;
        }
        function suelo() { // quitar una ciudad: el árbol de las demás y sus dos tramos más cortos no miden más que ninguna vuelta
            var M = 0; for (var c = 0; c < P.length; c++) { var s = prim(c).reduce(function (x, e) { return x + e[2]; }, 0), q = P.map(function (_, i) { return i === c ? 1e9 : d(c, i); }).sort(function (x, y) { return x - y; }); M = Math.max(M, s + q[0] + q[1]); } return M;
        }
        function cercano() { R = [0]; while (R.length < P.length) { var u = R[R.length - 1], m = -1; for (var v = 0; v < P.length; v++) { if (R.indexOf(v) < 0 && (m < 0 || d(u, v) < d(u, m))) { m = v; } } R.push(m); } arbol = []; modo = 'Yendo siempre a la más cercana'; }
        function rodear() { arbol = prim(); R = []; (function ve(u) { R.push(u); arbol.forEach(function (e) { if (e[0] === u && R.indexOf(e[1]) < 0) { ve(e[1]); } }); })(0); modo = 'Rodeando el árbol'; }
        function desenredar() { if (R.length < P.length) { return; } arbol = []; for (var i = 0; i < R.length - 1; i++) { for (var j = i + 1; j < R.length; j++) { var a = R[i], b = R[i + 1], c = R[j], e = R[(j + 1) % R.length]; if (d(a, c) + d(b, e) < d(a, b) + d(c, e)) { R = R.slice(0, i + 1).concat(R.slice(i + 1, j + 1).reverse(), R.slice(j + 1)); modo = 'Tras un cambio más'; return; } } } modo = 'Ya no hay ningún cambio de dos tramos que mejore'; }
        otras(); rodear();
        var mesa = window.mesaDeCuentas(div, {
            alto: function (a) { w = a; return H; },
            dibujar: function (g, ancho, alto, c) {
                function X(i) { return P[i][0] * ancho; } function Y(i) { return P[i][1] * alto; }
                arbol.forEach(function (e) { g.strokeStyle = c.gris; g.lineWidth = 9; g.lineCap = 'round'; g.beginPath(); g.moveTo(X(e[0]), Y(e[0])); g.lineTo(X(e[1]), Y(e[1])); g.stroke(); });
                if (R.length) { g.strokeStyle = c.acento; g.lineWidth = 2.5; g.beginPath(); R.forEach(function (v, i) { if (i) { g.lineTo(X(v), Y(v)); } else { g.moveTo(X(v), Y(v)); } }); if (R.length === P.length) { g.closePath(); } g.stroke(); }
                P.forEach(function (_, i) { g.beginPath(); g.arc(X(i), Y(i), 6.5, 0, 7); g.fillStyle = R.indexOf(i) >= 0 ? c.acento : c.rojo; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 2; g.stroke(); });
            },
            info: function () {
                if (R.length < P.length) { return R.length ? 'Llevas <b>' + R.length + '</b> ciudades de ' + P.length + ' y ' + mide(R) + ' km. Pulsa en la siguiente.' : 'Pulsa en las ciudades en el orden en que las visitarías.'; }
                var m = mide(R), s = suelo(); return modo + ': <b>' + m + '</b> km. Ninguna vuelta mide menos de ' + s + ', así que a esta le sobra <b>como mucho un ' + Math.max(0, Math.ceil(100 * (m / s - 1))) + ' %</b>.';
            },
            pulsar: function (x, y) { if (R.length === P.length) { R = []; arbol = []; } P.forEach(function (p, i) { if (Math.hypot(p[0] * w - x, p[1] * H - y) < 18 && R.indexOf(i) < 0) { R.push(i); } }); modo = 'La tuya'; },
            botones: [['A la más cercana', cercano], ['Por el árbol', rodear], ['Desenredar', desenredar], ['A mano', function () { R = []; arbol = []; }], ['Otras ciudades', function () { otras(); cercano(); }]]
        });
        mesa.dibujar();
    });
})();
