/* La pieza «cajones»: una tabla de dispersión con veinte cajones (capítulo «Encontrar sin buscar»).

       :::pieza cajones

   Se guardan claves con una regla fija (el resto) o con una función elegida al azar; las claves, cualesquiera o puestas
   con mala idea (todas acabadas en 0). En rojo, el cajón más lleno.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('cajones', function (div) {
        var M = 20, p = 2147483647, azar = window.mesaDeCuentas.fijo(5), malas = false, fija = true, a, b, claves = [];
        function otra() { a = 1 + Math.floor(azar() * (p - 1)); b = Math.floor(azar() * p); }
        function cajon(x) { return fija ? x % M : ((a * x + b) % p) % M; }
        function meter(n) { for (var i = 0; i < n && claves.length < 60; i++) { var x; do { x = malas ? 20 * Math.floor(azar() * 500) : Math.floor(azar() * 10000); } while (claves.indexOf(x) >= 0); claves.push(x); } }
        function llenos() { var c = []; for (var i = 0; i < M; i++) { c.push([]); } claves.forEach(function (x) { c[cajon(x)].push(x); }); return c; }
        otra(); meter(40);
        var mesa = window.mesaDeCuentas(div, {
            alto: function () { return 190; },
            dibujar: function (g, ancho, alto, c) {
                var w = (ancho - 16) / M, C = llenos(), max = Math.max.apply(null, C.map(function (x) { return x.length; })), h = Math.min(16, (alto - 26) / Math.max(max, 1));
                g.font = '9px system-ui, sans-serif';
                C.forEach(function (l, i) {
                    var x = 8 + w * i;
                    g.fillStyle = c.gris; g.fillRect(x + 1.5, alto - 18, w - 3, 3);
                    g.fillStyle = c.texto; g.fillText(i, x + w / 2, alto - 7);
                    l.forEach(function (v, k) {
                        g.fillStyle = l.length === max && max > 1 ? c.rojo : c.acento;
                        g.fillRect(x + 1.5, alto - 20 - h * (k + 1), w - 3, h - 1.5);
                        if (w > 25 && h > 10) { g.fillStyle = '#fff'; g.fillText(v, x + w / 2, alto - 20 - h * (k + 0.55)); }
                    });
                });
            },
            info: function () {
                var C = llenos(), n = claves.length, s = 0, max = 0;
                C.forEach(function (l) { s += l.length * (l.length + 1) / 2; max = Math.max(max, l.length); });
                return '<b>' + n + '</b> claves en ' + M + ' cajones, ' + (fija ? 'por el resto de dividir entre 20' : 'con una función elegida al azar') +
                    (n ? '. El más lleno tiene <b>' + max + '</b>. Encontrar una cuesta, de media, <b>' + (s / n).toFixed(1) + '</b> comparaciones.' : '.');
            },
            botones: [['Diez claves más', function () { meter(10); }], ['Vaciar', function () { claves = []; }],
                ['Claves con mala idea', function (x) { var n = claves.length || 20; malas = !malas; x.textContent = malas ? 'Claves cualesquiera' : 'Claves con mala idea'; claves = []; meter(n); }],
                ['Función al azar', function (x) { fija = !fija; otra(); x.textContent = fija ? 'Función al azar' : 'Función fija'; }],
                ['Otra función al azar', function () { if (!fija) { otra(); } }]]
        });
        mesa.dibujar();
    });
})();
