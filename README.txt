SNOWVERSE v4 — PROTOTIPO WEB

CONTENIDO
- index.html: aplicación web responsive.
- manifest.webmanifest y sw.js: base para instalación tipo PWA y caché offline.

CÓMO PROBAR
1. Descomprime el ZIP.
2. Abre index.html en un navegador moderno.
3. Entra a Snowverse Studio con la contraseña DEMO: snowadmin.
4. Crea un AU, edita sus secciones, guarda, previsualiza y publícalo.
5. Usa Exportar respaldo para guardar los proyectos en un archivo JSON.

IMPORTANTE: LIMITACIONES ACTUALES
- Esta es una demo local. Los proyectos viven en el almacenamiento del navegador/dispositivo donde se crearon.
- La contraseña snowadmin NO es seguridad real y no debe usarse para proteger una web pública.
- Los enlaces ?au=... funcionan en el mismo navegador con los mismos datos, pero no distribuyen datos a otros dispositivos.
- Las acciones de redes, chats, llamadas, mapas, banco y streaming son simulaciones narrativas; no envían mensajes reales, no hacen llamadas ni realizan pagos.
- La PWA requiere alojamiento HTTPS para instalarse de forma fiable.

PARA PUBLICAR LA VERSIÓN REAL
1. Crear un proyecto Supabase.
2. Crear tablas para universes, app_content y assets; activar Row Level Security.
3. Configurar Supabase Auth para un único usuario administrador (la creadora).
4. Crear políticas: solo la administradora puede insertar/editar/borrar; lectura pública únicamente de universos publicados.
5. Subir imágenes a Supabase Storage con políticas equivalentes.
6. Migrar la persistencia local a Supabase (no basta con subir este HTML).
7. Desplegar en Vercel o Netlify y configurar dominio + HTTPS.
8. Probar permisos desde una ventana privada y desde otro dispositivo antes de anunciarlo.

No pongas claves secretas de Supabase (service_role) en el navegador. La web pública solo debe usar la anon/publishable key con RLS correctamente configurado.


ARCHIVO EXTRA
supabase-schema.sql: esquema SQL inicial con tabla universes, RLS para lectura pública de AU publicados y escritura solo de la cuenta propietaria, y políticas de subida de archivos. Revisa el SQL y las políticas con cuidado antes de producción.
snowverse-icon.svg: icono para la instalación PWA.

La conexión real entre esta interfaz y Supabase aún debe programarse; este SQL es la base de backend, no una conexión automática.
