// Pruebas de la app: osascript -l JavaScript probar.js <carpeta> <csv de la hoja>
ObjC.import('Foundation');
function leer(p){return ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(p,4,null));}
function run(a){
  var idx=leer(a[0]+'/index.html'),rut=leer(a[0]+'/ruta.html'),t=leer(a[1]);
  var sacar=function(h,n){var m=h.match(new RegExp('function '+n+'\\([\\s\\S]*?\\n}\\n'));if(!m)throw 'falta '+n;return m[0];};
  if(sacar(idx,'rutaDe')!==sacar(rut,'rutaDe'))throw 'rutaDe es distinta en index.html y ruta.html';
  // Todos los scripts deben compilar y la página debe saber encontrar su propia versión (si no, no se actualiza sola).
  [idx,rut].forEach(function(h,i){
    var ss=h.match(/<script>[\s\S]*?<\/script>/g);
    ss.forEach(function(x){new Function(x.slice(8,-9));});
    var re=h.match(/t\.match\((\/var VERSION=.*?\/)\)/),v=h.match(/^var VERSION="([^"]+)";$/m);
    if(!re||!v)throw 'falta la versión en la página '+i;
    var m=h.match(eval(re[1]));
    if(!m||m[1]!==v[1]||(a[2]&&v[1]!==a[2]))throw 'la página '+i+' no reconoce su versión';
  });
  var rutaDe=eval('('+sacar(idx,'rutaDe').trim()+')');
  var csv=eval('('+idx.match(/function csv\(t\)\{[\s\S]*?return rows;\}/)[0]+')');
  [['CENTRO','005','05'],['GUSTAVO VEGA - CENTRO','010',null],['GUSTAVO VEGA - CENTRO','',null],['CENTRO','010','xx'],
   ['CENTRO COMERCIAL','','xx'],['FILANDIA','001','01'],['SALENTO','004','02'],['POPULAR','003','04'],['CENTRO','5','05'],
   ['RUTA NUEVA','016','xx'],['CENTRO','','05'],['','','xx']].forEach(function(p){
    var r=rutaDe(p[0],p[1]);if(r!==p[2])throw p.join('|')+' dio '+r;});
  // Datos reales: cada ruta debe traer un solo nombre y nada de Gustavo.
  var filas=csv(t).slice(1),nom={},raras={},n=0;
  if(filas.length<1000)throw 'la hoja llegó incompleta';
  filas.forEach(function(c){var r=rutaDe(c[4],c[10]);if(r===null)return;
    if(r==='xx'){raras[c[4]+' '+c[10]]=1;return}(nom[r]=nom[r]||{})[c[4]]=1;n++;});
  ['01','02','04','05'].forEach(function(r){var k=Object.keys(nom[r]||{});if(k.length!==1)throw 'ruta '+r+' mezcla: '+k.join(', ');});
  return 'BIEN: '+n+' facturas de Hugo, '+JSON.stringify(nom)+(Object.keys(raras).length?' | DESCONOCIDAS: '+Object.keys(raras).join(', '):'');
}
