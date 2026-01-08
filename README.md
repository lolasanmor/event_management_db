# 🎭 Base de Datos para Gestión de Eventos Culturales

Este repositorio contiene el **script SQL completo** para el **análisis, diseño e implementación de una base de datos relacional** destinada a una empresa dedicada a la **organización de eventos culturales**, como conciertos, exposiciones, obras de teatro y conferencias.

La base de datos permite gestionar de forma estructurada la información relacionada con eventos, actividades, artistas, ubicaciones y asistentes, garantizando la integridad de los datos y facilitando el análisis posterior mediante consultas avanzadas.

---

## 🏢 Contexto del proyecto

La empresa **ArteVida Cultural** organiza eventos culturales de diversa tipología, cada uno asociado a:
- Una actividad concreta
- Una ubicación con aforo limitado
- Artistas participantes
- Asistentes que adquieren entradas y valoran los eventos

El sistema debe permitir:
- Controlar el aforo de los eventos
- Calcular automáticamente los costes de las actividades
- Analizar estadísticas y métricas relevantes para la toma de decisiones

---

## 🗂️ Estructura de la base de datos

La base de datos está compuesta por las siguientes entidades principales:

- **Evento**: información general del evento (nombre, fecha, hora, precio, descripción).
- **Actividad**: tipo de actividad cultural (concierto, exposición, teatro, conferencia, etc.).
- **Artista**: artistas participantes en las actividades.
- **Ubicación**: espacios donde se celebran los eventos, con control de aforo.
- **Asistente**: personas que asisten a los eventos.
- **Relaciones intermedias**:
  - Participación de artistas en actividades.
  - Asistencia de personas a eventos con valoración.

El diseño sigue un **modelo relacional normalizado**, derivado de un análisis previo mediante un modelo entidad–relación.

---

## ⚙️ Contenido del script SQL

El script incluye:

### 🔹 Definición de la estructura
- Creación de la base de datos
- Definición de tablas
- Claves primarias y foráneas
- Restricciones de integridad
- Reglas de dominio y validaciones

### 🔹 Triggers
- **Control de aforo**: impide superar la capacidad máxima de una ubicación.
- **Cálculo automático de costes**: actualiza el coste total de una actividad en función del caché de los artistas.

### 🔹 Datos de ejemplo
- Inserción de datos representativos para:
  - Ubicaciones
  - Actividades
  - Artistas
  - Eventos
  - Asistentes
  - Asistencias y valoraciones

### 🔹 Consultas y vistas
Incluye consultas de análisis como:
- Número de eventos por tipo de actividad
- Fechas y localidades con mayor número de eventos
- Actividades con un único artista
- Eventos con peor valoración media
- Ingresos y número de asistentes por evento
- Asistentes más activos y valoraciones medias

También se define al menos una **vista** para facilitar el análisis de datos.

---

## 🛠️ Tecnologías utilizadas

- **MySQL**
- SQL estándar (DDL, DML, DCL)
- Triggers y vistas

---

## ▶️ Cómo utilizar el script

1. Abrir MySQL o MySQL Workbench.
2. Ejecutar el script completo en un entorno MySQL compatible.
3. Verificar la creación de tablas, inserción de datos y ejecución correcta de triggers y consultas.
4. Utilizar las consultas incluidas como base para análisis adicionales.
