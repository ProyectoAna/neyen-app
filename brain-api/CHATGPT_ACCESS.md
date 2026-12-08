# Acceso de ChatGPT al NEYĒN Brain (solo lectura) · v2.4 borrador r2

Estado: **BORRADOR. No desplegado ni activado.** Nada de esto funciona hasta que Ana apruebe cada paso de activación.

## Qué podrá y qué no
- Podrá: buscar y leer entradas e hilos del cerebro, con su identificador, estado y fuente.
- No podrá: escribir, proponer, aprobar ni rechazar en el cerebro; ver lo sensible o archivado; entrar en la página de aprobación.
- No podrá usar su permiso contra la base de datos (perfil, diario, ajustes…): su permiso lleva el rol `oauth_reader`, que no tiene acceso a ninguna tabla. *Pendiente de probar antes de activar.*

## Cómo retirar el acceso (de más rápido a más completo)
1. **Cortar el cerebro al instante:** pídeme (o a Perplexity) desactivar el participante `chatgpt`. La siguiente consulta de ChatGPT falla.
2. **Supabase → Authentication → OAuth Apps:** borra la app «ChatGPT · NEYĒN Brain». No se pueden emitir permisos nuevos.
3. **Supabase → Authentication → Users → tu usuario → cerrar sesiones:** invalida el permiso ya emitido (máximo 1 hora si no se hace; por confirmar).
4. **ChatGPT → Ajustes → Apps:** desconecta o borra la app.
5. Opcional, apagado total del código: quitar el secreto `CHATGPT_OAUTH_CLIENT_ID` de la función (puede requerir volver a desplegar).

Pulsar «Salir» en la página de aprobación **no** retira el acceso de ChatGPT (cierra solo esa página).

## Pruebas obligatorias antes de activar (todas deben salir como se indica)
- Deno `check` y `lint` del archivo completo: sin errores.
- Página de aprobación con tu código: sigue funcionando (lista y aprobar) tras desplegar r2.
- Token de ChatGPT: lleva `client_id` y `role = oauth_reader` (decodificar uno real).
- Token de ChatGPT contra la base de datos (REST con la clave pública): **denegado** en `profiles`, `journal_entries`, `user_settings` y cualquier tabla.
- Token de ChatGPT contra `/ana/pending` y `/ana/items/…/decide`: **403**.
- Token de ChatGPT en `/mcp`: lista solo 6 herramientas de lectura; `add_item` y `post_message` rechazados.
- Otro `client_id`, otro usuario, token caducado, token tras cerrar sesiones: **401**.
- ChatGPT descubre el inicio de sesión por sí solo (`WWW-Authenticate` → metadatos → Supabase) y `resource` coincide exactamente con la URL de `/mcp`.
- Funciones abiertas a todos (`PUBLIC`) que `oauth_reader` podría llamar: revisadas y cerradas con tu sí.
- Prueba final: la pregunta de la lente TVÖ devuelve la entrada correcta, su identificador y su fuente.
