/* La pieza «disfraz»: tres problemas que son el mismo (capítulo «El mismo problema, disfrazado»).

       :::pieza disfraz

   Se eligen lugares pulsando en ellos. Los botones cambian la historia que se cuenta: el grupo sin roces, los vigilantes (los
   que NO se han elegido) o el grupo de amistades (en la red contraria). La elección es siempre la misma.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('disfraz', function (div) {
        var N = 9, azar = window.mesaDeCuentas.fijo(3), E, S, modo = 0, w = 600, H = 240;
        function otra() { E = []; for (var i = 0; i < N; i++) { for (var j = i + 1; j < N; j++) { if (j === i + 1 ? azar() < 0.75 : azar() < 0.33) { E.push([i, j]); } } } S = {}; }
        function lugar(i) { var t = 2 * Math.PI * i / N - Math.PI / 2; return [w / 2 + Math.min(150, w / 2 - 24) * Math.cos(t), H / 2 + 98 * Math.sin(t)]; }
        function hay(i, j) { return E.some(function (e) { return e[0] === i && e[1] === j; }); }
        function mejor() {
            for (var m = 0, k = 0; k < 1 << N; k++) { var L = []; for (var i = 0; i < N; i++) { if (k >> i & 1) { L.push(i); } } if (L.length > m && !L.some(function (a, x) { return L.slice(x + 1).some(function (b) { return hay(a, b); }); })) { m = L.length; } }
            return m;
        }
        otra(); S = {0: 1, 3: 1};
        var mesa = window.mesaDeCuentas(div, {
            alto: function (a) { w = a; return H; },
            dibujar: function (g, ancho, alto, c) {
                for (var i = 0; i < N; i++) {
                    for (var j = i + 1; j < N; j++) {
                        var e = hay(i, j); if (modo === 2 ? e : !e) { continue; }
                        var a = lugar(i), b = lugar(j), dos = S[i] && S[j], mal = modo !== 2 && dos, bien = modo === 2 && dos;
                        g.strokeStyle = mal ? c.rojo : bien ? c.acento : '#b9c0ca'; g.lineWidth = mal || bien ? 3 : 1.3; g.beginPath(); g.moveTo(a[0], a[1]); g.lineTo(b[0], b[1]); g.stroke();
                    }
                }
                for (i = 0; i < N; i++) { var p = lugar(i), en = modo === 1 ? !S[i] : S[i]; g.beginPath(); g.arc(p[0], p[1], 12, 0, 7); g.fillStyle = en ? c.acento : '#fff'; g.fill(); g.strokeStyle = c.acento; g.lineWidth = 2; g.stroke(); g.fillStyle = en ? '#fff' : c.acento; g.fillText(String.fromCharCode(65 + i), p[0], p[1] + 0.5); }
            },
            info: function () {
                var L = Object.keys(S).map(Number), roces = 0, m = mejor(); L.forEach(function (a) { L.forEach(function (b) { if (a < b && hay(a, b)) { roces++; } }); });
                var s = roces === 1 ? '' : 's';
                return [ 'Las líneas unen a quienes se llevan mal. Invitar a los más posibles <b>sin que haya roces</b>: ' + L.length + ' invitados y <b>' + roces + '</b> roce' + s + '. Lo mejor posible: ' + m + '.',
                    'Las líneas son pasillos entre salas. Poner <b>los menos vigilantes</b> posibles para verlos todos: ' + (N - L.length) + ' vigilantes y <b>' + roces + '</b> pasillo' + s + ' sin vigilar. Lo mejor posible: ' + (N - m) + '.',
                    'Las líneas unen a quienes se conocen. Encontrar el mayor grupo en que <b>se conozcan todos</b>: ' + L.length + ' personas y <b>' + roces + '</b> pareja' + s + ' sin conocerse. Lo mejor posible: ' + m + '.'][modo] + '<br>Pulsa en un lugar para cambiarlo.';
            },
            pulsar: function (x, y) { for (var i = 0; i < N; i++) { var p = lugar(i); if (Math.hypot(p[0] - x, p[1] - y) < 20) { if (S[i]) { delete S[i]; } else { S[i] = 1; } } } },
            botones: [['La fiesta', function () { modo = 0; }], ['El museo', function () { modo = 1; }], ['Las amistades', function () { modo = 2; }], ['Otra red', otra]]
        });
        mesa.dibujar();
    });
})();
