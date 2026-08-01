-- Agrega el rol COORDINADOR a vendedores.
--
-- Hallazgo (2026-07-31): SGI trae un campo SUPERVISOR (GERSON RAUL RAMIREZ
-- CARRILLO en el alcance CENTRO) que no es lo mismo que el ASM de sell-out
-- (ANGELA CASTRO). Confirmado con el usuario: Gerson es coordinador de toda
-- la zona (un nivel arriba, cargo general), Angela sigue siendo la ASM
-- vigente de esa zona especifica. Jerarquia real:
--   MERCAIMPULSADOR -> ASM (Angela) -> COORDINADOR (Gerson)
-- El CHECK original solo admitia ASM/MERCAIMPULSADOR y forzaba a Gerson
-- dentro de ASM, lo cual era semanticamente incorrecto.

alter table vendedores drop constraint vendedores_rol_check;
alter table vendedores add constraint vendedores_rol_check
  check (rol in ('ASM', 'MERCAIMPULSADOR', 'COORDINADOR'));
