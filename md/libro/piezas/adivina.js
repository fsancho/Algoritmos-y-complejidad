/* La pieza «adivina»: encontrar un número del 1 al 1000 preguntando «¿es mayor que…?» (capítulo «Adivinar un número»).

       :::pieza adivina

   Se pulsa en la barra para preguntar por ese lugar. Con «Hacer trampa», la máquina no ha pensado ningún número: contesta
   siempre lo que deja más posibles. Empieza con tres preguntas hechas (es lo que se imprime).  */
(function () {
    'use strict';
    window.libroPiezas.registrar('adivina', function (div) {
        var N = 1000, secreto, trampa = false, a, b, hechas;
        function nueva(s) { secreto = s || 1 + Math.floor(Math.random() * N); a = 1; b = N; hechas = []; }
        function preguntar(x) {
            if (a === b) { return; }
            x = Math.max(a, Math.min(b - 1, x));
            var mayor = trampa ? (b - x > x - a + 1) : secreto > x;
            hechas.push([x, mayor, a, b]);
            if (mayor) { a = x + 1; } else { b = x; }
        }
        var M = 14, mesa = window.mesaDeCuentas(div, {
            alto: function () { return 52 + 17 * Math.max(11, hechas.length + 1); },
            dibujar: function (g, ancho, alto, c) {
                var X = function (k) { return M + (ancho - 2 * M) * (k - 0.5) / N; };
                g.fillStyle = c.gris; g.fillRect(X(1), 24, X(N) - X(1), 16);
                g.fillStyle = c.acento; g.fillRect(X(a) - 1, 24, Math.max(3, X(b) - X(a) + 2), 16);
                g.fillStyle = c.texto; g.fillText('1', X(1) + 3, 12); g.fillText('1000', X(N) - 10, 12);
                hechas.forEach(function (h, i) {
                    var y = 58 + 17 * i;
                    g.fillStyle = c.gris; g.fillRect(X(h[2]), y - 2, Math.max(2, X(h[3]) - X(h[2])), 4);
                    g.strokeStyle = c.rojo; g.lineWidth = 2; g.beginPath(); g.moveTo(X(h[0]), y - 6); g.lineTo(X(h[0]), y + 6); g.stroke();
                    var izq = X(h[0]) > ancho / 2; g.textAlign = izq ? 'right' : 'left'; g.fillStyle = c.texto;
                    var dice = '¿mayor que ' + h[0] + '? ' + (h[1] ? 'sí' : 'no'), x = X(h[0]) + (izq ? -7 : 7);
                    g.lineWidth = 5; g.strokeStyle = '#fff'; g.strokeText(dice, x, y); g.fillText(dice, x, y);
                });
                g.textAlign = 'center';
            },
            info: function () {
                var q = hechas.length, t = q === 1 ? 'Llevas <b>1</b> pregunta. ' : 'Llevas <b>' + q + '</b> preguntas. ';
                return (a === b ? '¡Encontrado! Es el <b>' + a + '</b>, con <b>' + q + '</b> preguntas.' : t + 'Quedan <b>' + (b - a + 1) + '</b> números posibles, del ' + a + ' al ' + b + '. Pulsa en la barra para preguntar.') +
                    (trampa ? '<br>La máquina hace trampa: contesta lo que más te perjudica, sin contradecirse nunca.' : '');
            },
            pulsar: function (x) { var ancho = mesa.lienzo.clientWidth || 600; preguntar(Math.round((x - M) / (ancho - 2 * M) * N + 0.5)); },
            botones: [
                ['Preguntar por la mitad', function () { preguntar(Math.floor((a + b) / 2)); }],
                ['Preguntar al azar', function () { preguntar(a + Math.floor(Math.random() * (b - a))); }],
                ['Otro número', function () { nueva(); }],
                ['Hacer trampa: no', function (t) { trampa = !trampa; t.textContent = 'Hacer trampa: ' + (trampa ? 'sí' : 'no'); nueva(); }]
            ]
        });
        nueva(687); [300, 800, 550].forEach(preguntar); mesa.dibujar();
    });
})();
