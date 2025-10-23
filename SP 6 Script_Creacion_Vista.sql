/*6. Escribir una vista que muestre todos los datos de las licencias vigentes y los días que faltan para 
el vencimiento de cada una de ellas.*/

create view LicenciasVigentes
as
select licNumero, estNumero, licFchEmision, licFchVto, licStatus, dateDiff(day,getDate(),licFchVto)as Dias_de_vigencia
from licencias
where licFchVto>getDate();