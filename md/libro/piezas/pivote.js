/* La pieza «pivote»: la ordenación rápida, por niveles (capítulo «Un pivote al azar»).

       :::pieza pivote

   Cada fila es la lista tras un nivel más: en cada trozo se ha elegido un pivote (en rojo) y se han separado los menores
   de los mayores. El tono de cada casilla es su valor. Se elige cómo se toma el pivote y cómo viene la lista.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('pivote', function (div) {
        var N = 40, azar = window.mesaDeCuentas.fijo(23), alAzar = true, ordenada = false, filas, cuenta;
        function empezar() {
            var l = []; for (var i = 1; i <= N; i++) { l.push(i); }
            if (!ordenada) { for (i = N - 1; i > 0; i--) { var k = Math.floor(azar() * (i + 1)), x = l[i]; l[i] = l[k]; l[k] = x; } }
            filas = [{v: l, fijo: l.map(function () { return false; }), trozos: [[0, N]]}]; cuenta = 0;
        }
        function nivel() {
            var f = filas[filas.length - 1], v = f.v.slice(), fijo = f.fijo.slice(), T = [];
            if (!f.trozos.length) { return false; }
            f.trozos.forEach(function (t) {
                var trozo = f.v.slice(t[0], t[1]), n = trozo.length, p = trozo[alAzar ? Math.floor(azar() * n) : 0];
                var a = trozo.filter(function (x) { return x < p; }), b = trozo.filter(function (x) { return x > p; });
                a.concat([p], b).forEach(function (x, i) { v[t[0] + i] = x; });
                cuenta += n - 1; fijo[t[0] + a.length] = true;
                if (a.length > 1) { T.push([t[0], t[0] + a.length]); } else if (a.length) { fijo[t[0]] = true; }
                if (b.length > 1) { T.push([t[0] + a.length + 1, t[1]]); } else if (b.length) { fijo[t[1] - 1] = true; }
            });
            filas.push({v: v, fijo: fijo, trozos: T}); return true;
        }
        empezar(); for (var z = 0; z < 5; z++) { nivel(); }
        var F = 14, mesa = window.mesaDeCuentas(div, {
            alto: function () { return F * 15 + 6; },
            dibujar: function (g, ancho, alto, c) {
                var w = Math.min(16, (ancho - 10) / N), x0 = (ancho - w * N) / 2, d = Math.max(0, filas.length - F);
                filas.slice(d).forEach(function (f, k) {
                    f.v.forEach(function (x, i) {
                        g.globalAlpha = f.fijo[i] ? 1 : 0.12 + 0.75 * x / N;
                        g.fillStyle = f.fijo[i] ? c.rojo : c.acento;
                        g.fillRect(x0 + w * i + 0.5, 4 + 15 * k, w - 1, 12);
                    });
                });
                g.globalAlpha = 1;
            },
            info: function () {
                var fin = !filas[filas.length - 1].trozos.length;
                return N + ' números, ' + (ordenada ? 'ya ordenados' : 'desordenados') + '; el pivote, ' + (alAzar ? 'al azar' : 'el primero de cada trozo') + '. <b>' + (filas.length - 1) + '</b> niveles y <b>' + cuenta + '</b> comparaciones' + (fin ? ': está ordenada.' : '.') +
                    '<br>En rojo, los que ya están en su sitio.';
            },
            botones: [['Un nivel más', nivel], ['Hasta el final', function () { while (nivel()) { } }], ['Otra vez', empezar],
                ['Pivote: el primero', function (b) { alAzar = !alAzar; b.textContent = alAzar ? 'Pivote: el primero' : 'Pivote: al azar'; empezar(); }],
                ['Lista ya ordenada', function (b) { ordenada = !ordenada; b.textContent = ordenada ? 'Lista desordenada' : 'Lista ya ordenada'; empezar(); }]]
        });
        mesa.dibujar();
    });
})();
