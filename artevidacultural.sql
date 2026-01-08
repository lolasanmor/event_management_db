/* --------------------------------------------------------------------------
Base de datos: artevidacultural
---------------------------------------------------------------------------*/

drop database if exists artevidacultural;
create database artevidacultural;
use artevidacultural;

/* --------------------------------------------------------------------------
Definición de tablas
---------------------------------------------------------------------------*/
create table Ubicacion (
   IdUbicacion int auto_increment primary key, 
   NombreU     varchar(100) not null,
   Direccion   varchar(150) not null,
   Caracteristica text,
   Localidad   varchar(40) not null,
   Aforo       int not null check (Aforo > 0),
   Alquiler    decimal(10,2) not null check (Alquiler >= 0)
);

create table Actividad (
   IdActividad int auto_increment primary key,
   NombreAc    varchar(80) not null,
   TipoAc      enum('Concierto','Exposicion','Teatro','Conferencia','Otros') not null,
   CosteAc     decimal(10,2) default 0
);

create table Evento (
   IdEvento    int auto_increment primary key,
   NombreE     varchar(120) not null,
   DescripcionE text,
   FechaE      date not null,
   HoraE       time not null,
   PrecioE     decimal(8,2) not null check (PrecioE >= 0),
   IdUbicacion int not null,
   IdActividad int not null,
	foreign key (IdUbicacion) references Ubicacion(IdUbicacion) on update cascade on delete restrict,
   foreign key (IdActividad) references Actividad(IdActividad) on update cascade on delete restrict,
   
   -- restricción para que no haya más de un evento en la misma ubicacion, fecha y hora
   unique (IdUbicacion, FechaE, HoraE)
);

create table Asistente (
   IdAsistente int auto_increment primary key,
   NomAs   varchar(60) not null,
   Ape1As  varchar(60) not null,
   Ape2As  varchar(60) not null,
   Email   varchar(100) check (Email regexp '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$')
);

create table Telefono (
   NumTel  varchar(12) not null check (NumTel regexp '^[0-9]{9}$'),
   IdAsistente int,
   primary key (NumTel, IdAsistente),
   foreign key (IdAsistente) references Asistente(IdAsistente) on delete cascade on update cascade
);

create table Artista (
   IdArtista int auto_increment primary key,
   NomAr   varchar(60) not null,
   Ape1Ar  varchar(60),
   Ape2Ar  varchar(60),
   Biografia text
);

create table Participa (
   IdActividad int,
   IdArtista   int,
   Cache       decimal(10,2) check (Cache >= 0),
   primary key (IdActividad, IdArtista),
   foreign key (IdActividad) references Actividad(IdActividad) on delete cascade on update cascade,
   foreign key (IdArtista)   references Artista(IdArtista) on delete cascade on update cascade
);

create table AsisteEvento (
   IdEvento    int,
   IdAsistente int,
   Valoracion  int check (Valoracion between 0 and 5),
   primary key (IdEvento, IdAsistente),
   foreign key (IdEvento) references Evento(IdEvento) on delete cascade on update cascade,
   foreign key (IdAsistente) references Asistente(IdAsistente) on delete cascade on update cascade
);

/* --------------------------------------------------------------------------
Triggers
---------------------------------------------------------------------------*/
delimiter //

-- controlar que no se supere el aforo
create trigger ControlAforo
before insert on AsisteEvento
for each row
begin
    declare total int;
    declare maxAforo int;
    select count(*) into total
      from AsisteEvento where IdEvento = new.IdEvento;
    select u.Aforo into maxAforo
      from Evento e join Ubicacion u on e.IdUbicacion = u.IdUbicacion
      where e.IdEvento = new.IdEvento;
    if total >= maxAforo 
    then signal sqlstate '45000' set message_text = 'Aforo completo para este evento';
    end if;
end//

-- calcular el coste de actividad como la suma de cachés
create trigger CalcularCosteAI
after insert on Participa
for each row
begin
    update Actividad
       set CosteAc = (select ifnull(sum(Cache),0)
                      from Participa
                      where IdActividad = new.IdActividad)
     where IdActividad = new.IdActividad;
end//

create trigger CalcularCosteAD
after delete on Participa
for each row
begin
    update Actividad
       set CosteAc = (select ifnull(sum(Cache),0)
                      from Participa
                      where IdActividad = old.IdActividad)
     where IdActividad = old.IdActividad;
end//
delimiter ;


/* --------------------------------------------------------------------------
Datos de prueba 
---------------------------------------------------------------------------*/
-- Ubicaciones 
insert into Ubicacion (NombreU,Direccion,Caracteristica,Localidad,Aforo,Alquiler) values
('Teatro Central','Calle Luna 15','Teatro histórico','Valencia',300,1500),
('Sala Jazz','Av. del Río 22','Acústica excelente','Madrid',120,800),
('Museo Moderno','Plaza Arte 5','Espacio exposiciones','Madrid',200,1200),
('Plaza Mayor','Centro','Espacio al aire libre','Madrid',500,500),
('Centro Cultural Norte','C/ Pinos 8','Sala multiusos','Barcelona',150,600),
('Auditorio Sur','Av. Costa 33','Gran acústica','Sevilla',400,1800),
('Parque del Lago','Zona Verde 9','Escenario al aire libre','Zaragoza',600,700);

-- Actividades 
insert into Actividad (NombreAc,TipoAc) values
('Concierto de Jazz','Concierto'),
('Expo Vanguardista','Exposicion'),
('Obra Clásica','Teatro'),
('Conferencia Historia','Conferencia'),
('Festival Rock','Concierto'),
('Ciclo de Cine','Otros'),
('Concierto de Jazz','Concierto'), 
('Festival Rock','Concierto');      

-- Artistas 
insert into Artista (NomAr,Ape1Ar,Ape2Ar,Biografia) values
('Miguel','Torres','Ramírez','Saxofonista internacional'),
('Laura','García','Morales','Pintora contemporánea'),
('Compañía Nacional','','','Elenco de teatro clásico'),
('Pedro','López','Vela','Historiador experto'),
('Banda Rockers','','','Grupo de rock alternativo'),
('Sofía','Martín','Sánchez','Violinista clásica'),
('Carlos','Vega','Díaz','Guitarrista de blues'),
('Ana','Reyes','Periñán','Escultora moderna'),
('Marta','Campos','Ruiz','Cantante pop'),
('Jorge','Navarro','Gil','Fotógrafo artístico');

-- Participaciones 
insert into Participa values
(1,1,2000), (1,7,1200),       
(2,2,1500),
(3,3,2500),
(4,4,800),
(5,5,3000), (5,7,1000), (5,9,800), 
(6,10,700),
(7,1,2200), (7,6,1500),       
(8,5,2800), (8,7,900);        

-- Eventos 
insert into Evento (NombreE,DescripcionE,FechaE,HoraE,PrecioE,IdUbicacion,IdActividad) values
('Noche de Jazz','Gran concierto de jazz','2024-06-15','21:00',30,2,1),
('Arte Futuro','Exposición de arte moderno','2024-07-20','10:00',15,3,2),
('Hamlet','Obra clásica de Shakespeare','2024-09-05','19:30',40,1,3),
('Historia Local','Charla de historia','2024-06-15','18:00',10,5,4),
('Rock en la Plaza','Festival de rock al aire libre','2024-08-22','22:00',25,4,5),
('Jazz Sunset','Sesión de jazz','2025-10-12','20:00',35,2,1),
('Noche Clásica','Concierto de música clásica','2025-11-15','19:00',45,1,3),
('Jazz Reencuentro','Segunda edición jazz','2026-05-10','21:00',38,2,7), 
('Rock Revival','Edición 2026 del festival','2026-06-30','22:30',28,4,8), 
('Cine al Aire','Ciclo de cine nocturno','2025-08-05','22:00',12,7,6),
('Expo Vanguardista 2025','Nueva edición','2025-09-12','10:00',18,3,2);

-- Asistentes 
insert into Asistente (NomAs,Ape1As,Ape2As,Email) values
('Lucia','Martín','Gómez','lucia.mg@example.com'),
('Carlos','Pérez','Sanz','carlos.pz@example.com'),
('Ana','Ruiz','Martínez','ana.ruiz@example.com'),
('Javier','Moreno','Lopez','javier.m@example.com'),
('Elena','Santos','Vega','elena.sv@example.com'),
('Mario','Diaz','Herrera','mario.dz@example.com'),
('Sara','Jiménez','Ramos','sara.j@example.com'),
('Raúl','Nieto','Cano','raul.n@example.com'),
('Clara','Suarez','Diaz','clara.s@example.com'),
('Luis','García','García','luis.g@example.com'),
('Paula','Navarro','Ortiz','paula.n@example.com'),
('Miguel','Fernández','Lozano','miguel.f@example.com'),
('Teresa','Romero','Pascual','teresa.r@example.com'),
('Andrés','López','Castro','andres.l@example.com'),
('Rosa','Méndez','Prieto','rosa.m@example.com'),
('Pablo','Iglesias','Rico','pablo.i@example.com'),
('Carmen','Alonso','Serrano','carmen.a@example.com'),
('Isabel','Fuentes','Gil','isabel.f@example.com'),
('Óscar','Blanco','Ruiz','oscar.b@example.com'),
('Beatriz','Marín','Camacho','beatriz.m@example.com');

-- Teléfonos 
insert into Telefono values
('600111111',1),('600111112',2),('600111113',3),('600111114',4),
('600111115',5),('600111116',6),('600111117',7),('600111118',8),
('600111119',9),('600111120',10),('600111121',11),('600111122',12),
('600111123',13),('600111124',14),('600111125',15),('600111126',16),
('600111127',17),('600111128',18),('600111129',19),('600111130',20);

-- Asistencias 
insert into AsisteEvento values
(1,1,5),(1,2,4),(2,3,3),(3,1,5),(3,4,4),
(4,5,5),(4,6,3),(5,7,4),(5,8,5),(5,9,5),
(6,1,4),(6,2,5),(6,3,4),(7,4,3),(7,5,5),
(7,6,4),(7,7,5),(7,8,4),
(8,1,5),(8,2,4),(8,11,4),(8,12,3),
(9,7,5),(9,8,4),(9,13,4),(9,14,3),
(10,15,4),(10,16,5),(10,17,5),
(11,18,4),(11,19,3),(11,20,5),
(5,1,4),(9,1,5),(3,2,4);

/* --------------------------------------------------------------------------
Consultas, modificaciones, borrados y vistas 
---------------------------------------------------------------------------*/

-- 1. Número de eventos por tipo de actividad
select a.TipoAc, count(*)as NumEventos 
from Evento e inner join Actividad a on e.IdActividad=a.IdActividad
group by a.TipoAc;

-- 2. Fecha con más eventos
select FechaE, Total
from (
    select FechaE, count(*) as Total
    from Evento
    group by FechaE
) as sub
where Total = (
    select max(Total)
    from (
        select count(*) as Total
        from Evento
        group by FechaE
    ) as submax
);

-- 3. Localidad con más eventos
select Localidad, Total from (
  select u.Localidad, count(*) as Total
  from Evento e inner join Ubicacion u on e.IdUbicacion = u.IdUbicacion
  group by u.Localidad
) s
where Total = (
  select max(Total) from (
    select count(*) as Total
    from Evento e2 inner join Ubicacion u2 on e2.IdUbicacion = u2.IdUbicacion
    group by u2.Localidad
  ) t
);

-- 4. Actividades con un único artista
select a.NombreAc
from Actividad a inner join Participa p on a.IdActividad=p.IdActividad
group by a.IdActividad
having count(p.IdArtista)=1;

-- 5. Localidades solo con eventos de teatro
select u.Localidad
from Ubicacion u inner join Evento e on u.IdUbicacion = e.IdUbicacion
inner join Actividad a on e.IdActividad = a.IdActividad
group by u.Localidad
having count(*) = sum(a.TipoAc = 'Teatro');

-- 6. Evento con la valoración media más baja
select e.NombreE, avg(ae.Valoracion) as MediaValoracion
from Evento e inner join AsisteEvento ae on e.IdEvento = ae.IdEvento
group by e.IdEvento
order by MediaValoracion ASC, e.IdEvento
limit 1;

-- 7. Total de asistentes e ingresos por evento
select e.NombreE,
       count(ae.IdAsistente) as NumAsistentes,
       e.PrecioE * count(ae.IdAsistente) as Ingresos
from Evento e left join AsisteEvento ae on e.IdEvento=ae.IdEvento
group by e.IdEvento;

-- 8. Artistas con el total de actividades en las que participan
select ar.NomAr,ar.Ape1Ar, ar.Ape2Ar, count(p.IdActividad) as NumActividades
from Artista ar left join Participa p on ar.IdArtista=p.IdArtista
group by ar.IdArtista;

-- 9. Asistentes que han valorado con 5 todos los eventos a los que asistieron
select a.NomAs, a.Ape1As, a.Ape2As
from Asistente a
where not exists (
    select 1 from AsisteEvento ae
    where ae.IdAsistente = a.IdAsistente and ae.Valoracion < 5
);

-- 10. Vista de la media de valoracion que pone cada asistente
create or replace view ValoracionAsistentes as
select a.NomAs, a.Ape1As, Ape2As, count(ae.IdEvento) as EventosAsistidos,
       avg(ae.Valoracion) as MediaValoracion
from Asistente a left join AsisteEvento ae on a.IdAsistente=ae.IdAsistente
group by a.IdAsistente;

-- 11. Asistentes con la valoracion media más baja
select NomAs, Ape1As, Ape2As, MediaValoracion
from ValoracionAsistentes
where MediaValoracion = (select min(MediaValoracion) from ValoracionAsistentes);

-- 12. Asistentes que han asistido al menos a 3 eventos
select NomAs, Ape1As, Ape2As, EventosAsistidos
from ValoracionAsistentes
where EventosAsistidos >= 3
order by EventosAsistidos desc;

-- 13. Borrado de asistentes que no han asistido a ningún evento
set SQL_SAFE_UPDATES = 0;

delete a
from Asistente a left join AsisteEvento ae on a.IdAsistente = ae.IdAsistente
where ae.IdAsistente is null;

set SQL_SAFE_UPDATES = 1;
