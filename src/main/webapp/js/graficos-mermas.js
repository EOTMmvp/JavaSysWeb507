/* JavaSysWeb 507 — Análisis visual de mermas.
   Consume exclusivamente las filas que el servidor ya recuperó de SQL Server.
   Los gráficos se recalculan al usar la búsqueda de texto; no hay llamadas externas. */
(function () {
    'use strict';

    const tabla = document.getElementById('tablaReporte');
    const dona = document.getElementById('graficoDona');
    const total = document.getElementById('totalDona');
    const leyenda = document.getElementById('leyendaMotivos');
    const barras = document.getElementById('barrasCostos');
    const temporal = document.getElementById('graficoTemporal');
    if (!tabla || !dona || !total || !leyenda || !barras || !temporal) return;

    const tipos = [
        { codigo:'ROTURA', nombre:'Rotura', color:'#6b3392' },
        { codigo:'VENCIMIENTO', nombre:'Vencimiento', color:'#c79b35' },
        { codigo:'DETERIORO', nombre:'Deterioro', color:'#a66fc0' },
        { codigo:'PERDIDA', nombre:'Pérdida', color:'#d18045' },
        { codigo:'OTRO', nombre:'Otro', color:'#9c92a9' }
    ];
    const formatoDinero = v => 'B/. ' + Number(v || 0).toLocaleString('en-US', {
        minimumFractionDigits:2, maximumFractionDigits:2
    });

    function elemento(tipo, clase, texto) {
        const e = document.createElement(tipo);
        if (clase) e.className = clase;
        if (texto !== undefined) e.textContent = texto;
        return e;
    }
    function visibles() {
        return [...tabla.querySelectorAll('tbody tr.fila-merma')]
            .filter(fila => fila.style.display !== 'none')
            .map(fila => ({
                motivo: fila.dataset.motivo || 'OTRO',
                costo: Math.max(0, Number(fila.dataset.costo) || 0),
                dia: fila.dataset.dia || ''
            }));
    }

    function svgNodo(tipo, atributos, texto) {
        const el = document.createElementNS('http://www.w3.org/2000/svg',tipo);
        Object.entries(atributos || {}).forEach(([key,val]) => el.setAttribute(key,String(val)));
        if (texto !== undefined) el.textContent = texto;
        return el;
    }

    function dibujarTiempo(datos) {
        temporal.replaceChildren();
        const porDia = new Map();
        for (const item of datos) {
            if (!/^\d{4}-\d{2}-\d{2}$/.test(item.dia)) continue;
            porDia.set(item.dia, (porDia.get(item.dia) || 0) + item.costo);
        }
        const fechas = [...porDia.keys()].sort().slice(-7);
        if (!fechas.length) {
            temporal.append(elemento('div','grafico-sin-datos','Sin movimientos para representar en este período.'));
            return;
        }
        const W=860, H=230, L=65, R=20, T=20, B=47;
        const max = Math.max(0.01, ...fechas.map(f=>porDia.get(f)));
        const base = H-B;
        const x = idx => fechas.length === 1 ? (W+L-R)/2 : L+(W-L-R)*idx/(fechas.length-1);
        const y = valor => base - (valor/max)*(base-T);
        const svg = svgNodo('svg', {viewBox:`0 0 ${W} ${H}`, role:'img', 'aria-label':'Evolución del costo de mermas por fecha'});
        for(let i=0;i<=4;i++) {
            const val=max*i/4, pos=y(val);
            svg.append(svgNodo('line',{x1:L,y1:pos,x2:W-R,y2:pos,stroke:'#e9dff1','stroke-width':1}));
            svg.append(svgNodo('text',{x:L-10,y:pos+4,'text-anchor':'end',fill:'#796c87','font-size':11},formatoDinero(val)));
        }
        const puntos=fechas.map((f,i)=>({x:x(i),y:y(porDia.get(f)), costo:porDia.get(f)}));
        if (puntos.length>1) svg.append(svgNodo('polyline',{
            points:puntos.map(p=>`${p.x},${p.y}`).join(' '),fill:'none',stroke:'#68358c','stroke-width':3,
            'stroke-linecap':'round','stroke-linejoin':'round'
        }));
        puntos.forEach((p,i)=>{
            svg.append(svgNodo('circle',{cx:p.x,cy:p.y,r:6,fill:'#c79b35',stroke:'#fff','stroke-width':2}));
            svg.append(svgNodo('text',{x:p.x,y:H-21,'text-anchor':'middle',fill:'#625571','font-size':11},
                fechas[i].slice(8,10)+'/'+fechas[i].slice(5,7)));
            if (puntos.length<=4) svg.append(svgNodo('text',{x:p.x,y:Math.max(13,p.y-13),'text-anchor':'middle',fill:'#39214e','font-size':12,'font-weight':700},formatoDinero(p.costo)));
        });
        temporal.append(svg);
    }

    function actualizar() {
        const datos=visibles();
        const grupos=new Map(tipos.map(t=>[t.codigo,{n:0,costo:0}]));
        for (const item of datos) {
            const clave=grupos.has(item.motivo) ? item.motivo : 'OTRO';
            grupos.get(clave).n++;
            grupos.get(clave).costo+=item.costo;
        }
        total.textContent=String(datos.length);
        let inicio=0;
        const segmentos=[];
        tipos.forEach(t=>{
            const n=grupos.get(t.codigo).n;
            if(n>0 && datos.length>0) {
                const final=inicio+100*n/datos.length;
                segmentos.push(`${t.color} ${inicio.toFixed(3)}% ${final.toFixed(3)}%`);
                inicio=final;
            }
        });
        dona.style.background=segmentos.length ? `conic-gradient(${segmentos.join(',')})` : '#e9dff1';
        leyenda.replaceChildren();
        tipos.forEach(t=>{
            const fila=elemento('div','leyenda-item');
            const etiqueta=elemento('span','leyenda-etiqueta');
            const punto=elemento('span','leyenda-punto'); punto.style.background=t.color;
            etiqueta.append(punto,document.createTextNode(t.nombre));
            fila.append(etiqueta,elemento('span','dato',String(grupos.get(t.codigo).n)));
            leyenda.append(fila);
        });
        barras.replaceChildren();
        const max=Math.max(0,...tipos.map(t=>grupos.get(t.codigo).costo));
        if (!datos.length) barras.append(elemento('div','grafico-sin-datos','No hay costos para los filtros seleccionados.'));
        else tipos.forEach(t=>{
            const costo=grupos.get(t.codigo).costo;
            const fila=elemento('div','fila-costo');
            const cab=elemento('div','fila-costo-superior');
            cab.append(elemento('span','',t.nombre),elemento('strong','',formatoDinero(costo)));
            const pista=elemento('div','pista-costos');
            const relleno=elemento('div','relleno-costos');
            relleno.style.width=max>0 ? (costo/max*100).toFixed(2)+'%' : '0%';
            relleno.style.background=t.color;
            pista.append(relleno); fila.append(cab,pista); barras.append(fila);
        });
        dibujarTiempo(datos);
    }
    actualizar();
    const busqueda=document.getElementById('buscarResultados');
    if (busqueda) busqueda.addEventListener('input',actualizar);
}());
