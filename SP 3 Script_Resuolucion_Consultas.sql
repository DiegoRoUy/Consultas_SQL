--Se Pide 3

/*a.
Mostrar nombre, dirección y teléfono de los establecimientos que tuvieron la inspección fallida más reciente.*/
select distinct E.estNombre as Nombre, E.estDireccion as Dirección, E.estTelefono as Teléfono_establecimiento
from Establecimientos E
inner join Inspecciones I on I.estNumero= E.estNumero
where I.inspResultado ='Falla' and inspFecha=(select max(inspFecha)from Inspecciones);

go
/*b.
Mostrar los 5 tipos de violaciones mas comunes, el informe debe mostrar código y descripción de la violación y cantidad de inspecciones en el año presente.*/
select top 5 TV.violCodigo as Código, TV.ViolDescrip as Descripción_violacion, count(I.ViolCodigo)as Cantidad_inspecciones
from TipoViolacion TV
Inner join Inspecciones I on I.violCodigo = TV.violCodigo
where year(I.inspFecha) = year(GETDATE())--Igualo el año de la tabla con el año del GetDate() (getDat() es el dia de hoy)
group by TV.violCodigo, TV.ViolDescrip
order by Cantidad_inspecciones desc; --Orden en forma desc para conseguir el top 5 de los tipo mas comunes

go

/*c.
Mostrar número y nombre de los establecimientos que cometieron todos los tipos de violación que existen.*/
select E.estNumero as Número, E.EstNombre as Nombre_establecimiento
from Establecimientos E
inner join Inspecciones I on I.estNumero=E.estNumero
inner join TipoViolacion TV on Tv.violCodigo = I.violCodigo
group by E.estNumero, e.EstNombre
having count(Distinct I.violCodigo)= (select count(violCodigo) from TipoViolacion);-- Se cuenta cuantos violCodigos distintos tiene y se iguala con el (conteo) de los violCodigo de la tabla tipoViolacion

go
/*d.
Mostrar el porcentaje de inspecciones reprobadas por cada establecimiento, incluir dentro de la reprobación las categorías 'Falla', 'Pasa con condiciones'.*/
select estNumero as Establecimiento, (avg( --Para calcular el promedio hacemos un case y si el inspResultado es falla o pasa con condiciones toma el valor 1.0 (para que se vea el porcentaje) y por cada uno que haya se va a sumar 1 y luego divide el total
case 
when inspResultado= 'Falla'then 1.0
when inspResultado='Pasa con condiciones' then 1.0 
when inspResultado ='Pasa' then 0 
when inspResultado ='Oficina no encontrada' then 0
end))as Promedio
from inspecciones
group by estNumero

go


/*e.
Mostrar el ranking de inspecciones de establecimientos, dicho ranking debe mostrar número y nombre del establecimiento,
total de inspecciones, total de inspecciones aprobadas ('Pasa'),
porcentaje de dichas inspecciones aprobadas, total de inspecciones reprobadas ('Falla', 'Pasa con condiciones') y
porcentaje de dichas inspecciones reprobadas, solo tener en cuenta establecimientos cuyo status de licencia es APR.*/
select E.EstNumero as Número, E.EstNombre as Nombre_Establecimiento, count(i.estNumero) as Total_de_Inspecciones, count(case when I.inspresultado = 'Pasa' then 1 end)as Total_Inspecciones_Aprobadas,
(Avg(case when I.inspresultado = 'Pasa' then 1.0 when i.inspresultado='falla' then 0 when I.inspResultado='pasa con condiciones' then 0 when I.inspResultado='Oficina no encontrada' then 0 end))as Porcentaje_aprobadas,
count(case when I.inspresultado = 'Falla'then 1 when i.inspresultado ='Pasa con condiciones' then 1 end) as Inspecciones_reprobadas,
AVG(case when I.inspresultado = 'Falla'then 1.0 when i.inspresultado ='Pasa con condiciones' then 1.0 when i.inspresultado ='Pasa'then 0  when I.inspResultado='Oficina no encontrada' then 0 end) as Promedio_reprobadas
from establecimientos E
inner join inspecciones I on I.estNumero= E.estNumero
where I.estNumero in (select l.estNumero from licencias l where l.licStatus ='APR' and I.estNumero = L.estNumero)
group by E.EstNumero, E.EstNombre;

go

/*f. Mostrar la diferencia de días en que cada establecimiento renovó su licencia.(pregunta corregida)*/
--La diferencia es entre la fecha de emision de una con la fecha de emision de otra (del mismo establecimiento)
--El resultado muestra la diferencia de emision entre cada fecha de emision de las licencias de cada establecimiento
select distinct L.EstNumero, datediff(day,(L.licFchEmision),(li.licFchEmision)) as Resultado
from licencias L
inner join licencias li on li.estNumero = L.estNumero
where  (L.licFchEmision)<(li.licFchEmision)