/* La pieza «parejas»: dos cartas que sumen cien, buscadas de dos maneras (Introducción).

       :::pieza parejas

   Las cartas están ordenadas. «Todas con todas» prueba cada pareja; «Por los extremos» suma la menor y la mayor y retira
   una de las dos cada vez.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('parejas', function (div) {
        var N = 14, META = 100, azar = window.mesaDeCuentas.fijo(3), C, i, j, metodo, sumas, final, pareja, retiradas, hechas = {}, reloj = null;
        function repartir() {
            var s = {}; C = []; while (C.length < N) { var v = 2 + Math.floor(azar() * 94); if (!s[v] && v !== 50) { s[v] = 1; C.push(v); } } C.sort(function (a, b) { return a - b; });
            hechas = {}; empezar(metodo === undefined ? 0 : metodo);
        }
        function empezar(m) { metodo = m; i = 0; j = m ? N - 1 : 1; sumas = 0; final = false; pareja = null; retiradas = {}; }
        function paso() {
            if (final) { return; }
            sumas++; var s = C[i] + C[j];
            if (s === META) { final = true; pareja = [i, j]; }
            else if (metodo) { if (s < META) { retiradas[i++] = 1; } else { retiradas[j--] = 1; } if (i >= j) { final = true; } }
            else { if (++j >= N) { i++; j = i + 1; } if (i >= N - 1) { final = true; } }
            if (final) { hechas[metodo] = sumas; parar(); }
        }
        function parar() { if (reloj) { clearInterval(reloj); reloj = null; } }
        function correr(m) { parar(); empezar(m); reloj = setInterval(function () { paso(); mesa.dibujar(); }, m ? 420 : 110); }
        repartir();
        var mesa = window.mesaDeCuentas(div, {
            alto: function (a) { return a < 480 ? 150 : 92; },
            dibujar: function (g, ancho, alto, c) {
                var filas = ancho < 480 ? 2 : 1, F = N / filas, w = ancho / F, h = 58;
                g.textAlign = 'center'; g.textBaseline = 'middle';
                C.forEach(function (v, k) {
                    var x = (k % F) * w + 3, y = 12 + Math.floor(k / F) * 70, mira = !final && (k === i || k === j), bien = pareja && pareja.indexOf(k) >= 0;
                    if (mira || bien) { y -= 7; }
                    g.fillStyle = bien ? c.rojo : mira ? c.acento : retiradas[k] ? '#eef0f2' : '#fff'; g.strokeStyle = retiradas[k] ? '#dfe2e6' : c.gris; g.lineWidth = 1.3;
                    g.beginPath(); g.rect(x, y, w - 6, h); g.fill(); g.stroke();
                    g.font = '600 ' + (w > 34 ? 16 : 13) + 'px sans-serif'; g.fillStyle = mira || bien ? '#fff' : retiradas[k] ? '#b5bac1' : c.texto; g.fillText(v, x + (w - 6) / 2, y + h / 2);
                });
            },
            info: function () {
                if (!sumas && !reloj) { return 'Elige una manera de buscar dos cartas que sumen <b>100</b>.'; }
                var t = pareja ? '<b>' + C[pareja[0]] + ' + ' + C[pareja[1]] + ' = 100</b>, con ' + sumas + ' sumas.' : final ? '<b>No hay ninguna</b>: seguro, tras ' + sumas + ' sumas.' : C[i] + ' + ' + C[j] + ' = ' + (C[i] + C[j]) + (C[i] + C[j] === META ? '' : C[i] + C[j] < META ? ', falta' : ', sobra') + '. Sumas hechas: ' + sumas + '.';
                if (hechas[0] && hechas[1]) { t += ' Todas con todas, <b>' + hechas[0] + '</b>; por los extremos, <b>' + hechas[1] + '</b>.'; }
                return t;
            },
            botones: [['Todas con todas', function () { correr(0); }], ['Por los extremos', function () { correr(1); }], ['Un paso', function () { parar(); paso(); }], ['Otras cartas', function () { parar(); repartir(); }]]
        });
        mesa.dibujar();
    });
})();
