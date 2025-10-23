--Se pide 5

/*a. Cada vez que se crea un nuevo establecimiento, se debe crear una licencia de aprobación 
con vencimiento 90 días, el disparador debe ser escrito teniendo en cuenta la posibilidad de 
ingresos múltiples.*/
create trigger  TRCreaLicenciaCadaNuevoEstabl on Establecimientos
after insert  -- es after ya que se tiene que ejecutar luego de la accion
as
begin
set nocount on;
insert into Licencias (estNumero, licFchEmision, licFchVto, licStatus) -- Por cada estab nuevo, genera la licencia para el mismo
select inserted.estNumero, getdate() as licFchEmision, dateadd(day, 90, getdate()) as licFchVto, 'APR' as Estado
from inserted;
end;


/*b. No permitir que se ingresen inspecciones de establecimientos cuya licencia está próxima a 
vencer, se entiende por próxima a vencer a todas aquellas cuyo vencimiento esté dentro de 
los siguientes 5 días, el disparador debe tener en cuenta la posibilidad de registros 
múltiples.*/
create trigger PrevInspNoVencida
on Inspecciones
instead of insert--Instead of insert es para que se dispare antes de la accion
as
begin    
if exists (select* from inserted i -- Verificar si hay inspecciones que intentan insertarse para establecimientos con licencia próxima a vencer
inner join Licencias l on i.estNumero = l.estNumero
where datediff(day, getDate(), l.licFchVto) <= 5)
begin
        -- Lanzar un error utilizando THROW
throw 51000, 'No se pueden ingresar inspecciones para establecimientos con licencia próxima a vencer.', 1;-- 51000 y 1 son simplemente clasificaciones de errores 
end
else
begin
        -- Permite la inserción de las inspecciones si falta menos de 5 dias o estan vencidas
insert into Inspecciones (inspFecha, estNumero, inspRiesgo, inspResultado, violCodigo, inspComents)
select inspFecha, estNumero, inspRiesgo, inspResultado, violCodigo, inspComents
from inserted;
end
end

/*Prueba del disparador 
intento agregar un insert y no me permite xq no cumple 
insert into Inspecciones (inspFecha, estNumero, inspRiesgo, inspResultado, violCodigo, inspComents)
values ('2024-06-30', 2, 'Bajo', 'Pasa', 1, 'prueba ');
 Agrego una licencia que me permita correr el insert anterior
insert into Licencias (estNumero, licFchEmision, licFchVto, licStatus) values
(2,'2024-04-16', '2024-06-16', 'APR'),	

select*
from licencias
where estNumero=2*/