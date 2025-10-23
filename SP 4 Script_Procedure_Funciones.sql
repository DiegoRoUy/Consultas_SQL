-- se pide 4
/*a.
Escribir un procedimiento almacenado que dado un tipo de riesgo ('Bajo','Medio','Alto'),
muestre los datos de las violaciones (violCodigo, violDescrip) para dicho tipo, no devolver datos repetidos.*/

create procedure DadoRiesgoObtTipoViolacion (@TipoRiesgo varchar(8)) 
as
begin
select distinct TV.violCodigo,TV.violDescrip    --el Distinct para que no me retorne datos repetidos  
from Inspecciones I
Inner Join TipoViolacion TV ON i.violCodigo = tv.violCodigo
where i.inspRiesgo = @tipoRiesgo
end

--Ejecucion del procedure 
/*Exec DadoRiesgoObtTipoViolacion 'Alto'; --retorna los riesgos altos
Exec DadoRiesgoObtTipoViolacion 'Bajo';-- retorna los riesgos bajos*/



/*b. Mediante una función que reciba un código de violación, devolver cuantos establecimientos 
con licencia vencida y nunca renovada tuvieron dicha violación.*/

create function CodigoViolDevuelveCantEstabConLicVencida (@violCodigo int) returns int 
as
begin
declare @CantEstConLicVenYNuncaRenovada int	
select @CantEstConLicVenYNuncaRenovada=count( distinct E.estNumero) 
from Establecimientos E 
inner join Licencias l on l.estNumero = E.estNumero
inner join Inspecciones I on I.estNumero= E.estNumero 
where l.licFchVto < GetDate() and licStatus='REV' and i.violCodigo= @violCodigo
return @CantEstConLicVenYNuncaRenovada;	
end 

--Ejecucion:
/*SELECT dbo.CodigoViolDevuelveCantEstabConLicVencida(8) AS CantidadEstablecimientos;--Resultado 1
SELECT dbo.CodigoViolDevuelveCantEstabConLicVencida(9) AS CantidadEstablecimientos;-- Resultado 0*/

/*c. Escribir un procedimiento almacenado que dado un rango de fechas, retorne por parámetros 
de salida la cantidad de inspecciones que tuvieron un resultado 'Oficina no encontrada' y la 
cantidad de inspecciones que no tienen comentarios.*/

create procedure RangoDeFechaRetornoCantidadInspYCom (@fechaInicio Date, @fechaFin Date, @cantOfNoEncontrada int out, @cantInspSinComentario int out) 
as
begin
set nocount on;
select @cantOfNoEncontrada= count(*)--Cuento la cantidad de tuplas que tengan el resultado de la inspeccion solicitada con el rango de fecha dado por el usuario
from inspecciones
where inspFecha between @fechaInicio and @fechaFin and inspResultado= 'Oficina no encontrada';--y le paso las condiciones  de las fechas y el tipo de inspeccion
select @cantInspSinComentario= count(*)--en este select declaro en la variable la cantidad de inspecciones sin comentarios
from Inspecciones
where inspFecha between @fechaInicio and @fechaFin and inspComents is null or inspComents='';-- le paso el rango de las fechas solicitadas y la condiciones que el comentario sea null o vacio
end;

--Ejecucion
/*declare @CantidadOficinaNoEncontrada int;
declare @CantidadSinComentarios int;

exec RangoDeFechaRetornoCantidadInspYCom '2020-01-01', '2027-06-01', @CantidadOficinaNoEncontrada out, @CantidadSinComentarios out;

Print 'Cantidad de inspecciones con resultado "Oficina no encontrada": ' + cast(@CantidadOficinaNoEncontrada as VARCHAR);
print 'Cantidad de inspecciones sin comentarios: ' + Cast(@CantidadSinComentarios as varchar);*/
