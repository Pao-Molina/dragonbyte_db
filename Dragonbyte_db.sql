create database Dragonbyte_db
use Dragonbyte_db

create table userInfo(
	userName varchar (25) not null primary key,
	name varchar (50) not null, 
	lastname varchar (50) not null, 
	gender varchar (10),
	age int not null check (age >= 0), 
	birthday date not null,
	email varchar (100) not null unique, 
	password varchar (255) not null, 
)

create table roleInfo(
    codeRole varchar (1) not null primary key, 
    nameRole varchar (20) not null unique 
)

create table userRole(
    userName varchar (25) not null,
    codeRole varchar (1) not null,
    primary key (userName, codeRole),
    constraint fk_userRole_userInfo foreign key (userName) references userInfo(userName),
    constraint fk_userRole_roleInfo foreign key (codeRole) references roleInfo(codeRole)
)


-- Tablas para los Cursos

create table curses(
    codeCurse varchar (4) not null primary key, 
    curseName varchar (100) not null, 
    descriptionCurse varchar (255) not null, 
    levelsCurse int not null check (levelsCurse > 0) 
)

create table userCurse(
    username varchar (25) not null,
    codeCurse varchar (4) not null,
    primary key (username, codeCurse),
    constraint fk_userCurse_userInfo foreign key (username) references userInfo(userName),
    constraint fk_userCurse_curses foreign key (codeCurse) references curses(codeCurse)
)


-- Competiciones/Juegos

create table competitions(
    codeCompetition varchar (4) not null primary key, 
    competitionName varchar (100) not null, 
    competitionReward varchar (100) not null 
)

create table userCompetition(
    username varchar (25) not null,
    codeCompetition varchar (4) not null,
    primary key (username, codeCompetition),
    constraint fk_userCompetition_userInfo foreign key (username) references userInfo(userName),
    constraint fk_userCompetition_competitions foreign key (codeCompetition) references competitions(codeCompetition)
)

/*INGRESO DE DATOS*/

-- Creamos Los Roles
insert into roleInfo (codeRole, nameRole) values
('P', 'Player'),
('A', 'Admin');

--Ingresamos Usuarios
insert into userInfo (userName, name, lastname, gender, age, birthday, email, password) values
('juancr', 'Juan', 'Cruz Rojas', 'Male', 25, '1999-05-15', 'juan.cruz@mail.com', 'hasheado123'),
('marial', 'Maria', 'López García', 'Female', 19, '2005-11-20', 'maria.lopez@mail.com', 'hasheado456'),
('pedroe', 'Pedro', 'Espinoza Díaz', 'Male', 30, '1994-01-01', 'pedro.e@mail.com', 'hasheado789'),
('anagut', 'Ana', 'Gutierrez Silva', 'Female', 22, '2002-08-10', 'ana.guti@mail.com', 'hasheadoxya'),
('danielf', 'Daniel', 'Fernández Mora', 'Male', 27, '1997-03-25', 'daniel.f@mail.com', 'hasheadobcd');

--Asigmanos roles a los usuarios
insert into userRole (userName, codeRole) values
('juancr', 'P'),
('marial', 'P'),
('pedroe', 'A'),
('anagut', 'P'),
('danielf', 'P');

-- Ingresamos cursos y nivleles
insert into curses (codeCurse, curseName, descriptionCurse, levelsCurse) values
('PRO1', 'Programación desde Cero', 'Aprende lógica y sintaxis básica.', 10),
('WEB1', 'JavaScript', 'Lenguaje de programación.', 8),
('HAB5', 'Gestión del Tiempo', 'Técnicas para optimizar tu estudio.', 5);

--Inscribimos a los usuarios en cursos
insert into userCurse (username, codeCurse) values
('juancr', 'PRO1'),
('juancr', 'HAB5'), 
('marial', 'WEB1'),
('marial', 'HAB5'), 
('anagut', 'PRO1');

-- Ingresamos competencias
insert into competitions (codeCompetition, competitionName, competitionReward) values
('QUIZ', 'Reto Diario de SQL', 'Insignia de Oro'),
('MARA', 'Maratón de Lógica', '50 Puntos de Experiencia'),
('SPEK', 'Conocimiento de Inglés técnico', 'Acceso Premium por un mes a Platzi');

--Asignamos competencias a los usuarios
insert into userCompetition (username, codeCompetition) values
('juancr', 'QUIZ'),
('marial', 'QUIZ'),
('marial', 'MARA'),
('anagut', 'SPEK'),
('danielf', 'MARA');



/*GENERACIÓN DE CONSULTAS*/

--Consulta con un Campo Calculado
/*Mostramos el nombre completo (NombreCompleto) de todos los usuarios*/

select
    userName,
    concat(name, ' ', lastname) as NombreCompleto,
    email
from
    userInfo;

--Consulta con un Campo Condicional
/*Mostramos el estado del usuario basado en su edad, utilizando un condicional*/

select
    userName,age,
    case
        when age < 20 then 'Alpha'
        when age >= 20 and age < 28 then 'Betha'
        else 'Gamma'
    end as CategoriaEdad
from
    userInfo;


--Consulta con al menos 2 Filtros (WHERE)
/*Mostramos los usuarios que son mujeres y tienen más de 20 años*/

select
    userName,
    name,
    age,
    gender
from
    userInfo
where
    gender = 'Female'
    and age > 20;


--Consulta con INNER JOIN de al menos 3 Tablas
/*Mostramos el Nombre del Curso y el Nombre del usuario para todos los inscritos*/

select
    u.userName,
    concat(u.name, ' ', u.lastname) as fullname,
    c.curseName as curse 
from
    userInfo u
inner join
    userCurse uc on u.userName = uc.username
inner join
    curses c on uc.codeCurse = c.codeCurse
order by
    curse, fullname;


--Consulta con Función Agregada y GROUP BY
/*Contamos la cantidad total de usuarios inscritos en cada curso*/

select
    c.curseName as curse,
    count(uc.username) as totalUsers
from
    curses c
inner join
    userCurse uc on c.codeCurse = uc.codeCurse
group by
    c.curseName
order by
    totalUsers desc;

--Consulta con al menos 1 Subconsulta
/*Mostramos la información de los usuarios que están registrados como 'Admin'*/

select
    userName,
    name,
    email
from
    userInfo
where
    userName in (
        
        select
            userName
        from
            userRole
        where
            codeRole = 'A'
    );


/*Procedimiento almacenado para ingresar un nuevo usuario*/

create procedure newUser
    @P_username varchar (25),
    @P_name varchar (50),
    @P_lastname varchar (50),
    @P_gender varchar (10),
    @P_age int,
    @P_birthday DATE,
    @P_email varchar (100),
    @P_password varchar (255)
as
begin
    insert into userInfo (userName, name, lastname, gender, age, birthday, email, password)
    values (
        @P_username, 
        @P_name, 
        @P_lastname, 
        @P_gender, 
        @P_age, 
        @P_birthday, 
        @P_email, 
        @P_PASSWORD
    )
end
go

--Ejecución 
/*Agregamos al usuario "NelsonRay"*/

execute newUser 
    'NelsonRay',                
    'Nelson',                 
    'Rayo',                
    'Male',                
     28,                       
    '1997-01-20',              
    'nelsonray.c@mail.com',    
    'hasheadoxyz'      

--Verificamos que en Almacenamiento funcione

select * from userInfo 
where userName = 'NelsonRay';