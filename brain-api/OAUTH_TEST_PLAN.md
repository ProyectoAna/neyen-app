# Prueba con app temporal · acceso OAuth de solo lectura (plan, 8 dic 2026)

**Entorno:** el proyecto real **neyen-mvp**. Es el único que hay: un entorno de pruebas separado (branching de Supabase) es de pago.
Para compensar:
- cada paso llega apagado o sin efecto hasta el siguiente;
- cada paso tiene vuelta atrás escrita;
- la app de prueba es de usar y tirar y solo puede leer el cerebro;
- ChatGPT no interviene.

Cada número de la tabla es un sí separado de Ana. Al final se limpia todo.

| # | Cambio | Quién | Efecto | Vuelta atrás |
|---|---|---|---|---|
| 1 | Crear el rol `oauth_reader`, sin permisos, y permitir que la API lo use (`grant oauth_reader to authenticator`) | Claude | Ninguno: ningún permiso lo usa todavía | `revoke oauth_reader from authenticator; drop role oauth_reader;` |
| 2 | Crear la función del hook (`custom_access_token_hook`), sin activarla, y probarla en SQL con dos eventos de ejemplo (con y sin `client_id`) | Claude | Ninguno: Supabase no la llama mientras el hook esté apagado | `drop function public.custom_access_token_hook(jsonb);` |
| 3 | Activar el hook: Authentication → Hooks | Ana | Todos los permisos nuevos pasan por la función. Justo después: entrar con código en aprobar.thespiralwithin.ai y simulacro de desactivar y volver a activar | Desactivar el hook en el panel |
| 4 | Activar el servidor OAuth (Authentication → OAuth Server: ruta `/oauth/consent/`, registro dinámico **apagado**). Comprobar que la Site URL es `https://aprobar.thespiralwithin.ai`. Registrar la app «NEYĒN · prueba temporal» (pública, PKCE) con redirección a `https://aprobar.thespiralwithin.ai/oauth/test/` | Ana, guiada | Ninguno mientras nadie inicie el flujo | Borrar la app y desactivar OAuth Server |
| 5 | Crear el participante `oauth-test` (kind `ai`) y su fila en `brainapi_oauth_clients` (label `oauth-test`) | Claude, con el OK de Perplexity para el participante | Ninguno sin el paso 6 | Borrar la fila y el participante |
| 6 | Desplegar brain-api v2.4 con el secreto `CHATGPT_OAUTH_CLIENT_ID` = id de la app de prueba (antes: revisión de Perplexity de r3 y de la página de prueba). Justo después: comprobar que la página de aprobación sigue funcionando | Claude | El cerebro acepta permisos de esa app, solo lectura | Volver a desplegar 2.3.1 (aprox. 1 min) |
| 7 | Publicar la página de permiso y la página de prueba `/oauth/test/` en aprobar.thespiralwithin.ai | Claude | Se puede iniciar el flujo | Quitar las páginas (merge de vuelta) |
| 8 | Prueba (ver abajo) | Ana en su navegador, Claude revisa el registro | — | — |
| 9 | Limpieza: borrar app, fila, participante y página de prueba; quitar el secreto (OAuth apagado) | Ana y Claude | Vuelve al estado anterior; quedan el rol y el hook, inofensivos | — |

## Qué hace la página de prueba (paso 8)
- Todo ocurre en el navegador de Ana. El permiso **nunca se muestra ni se copia en ningún chat**: la página solo enseña ✓/✗.
- Inicia el flujo con PKCE → Ana entra con su código → permite → la página recibe el permiso y comprueba:
  1. el permiso lleva `client_id` de la app de prueba y `role = oauth_reader`;
  2. **base de datos (REST)**: `profiles`, `journal_entries`, `user_settings` → denegado; **Storage** y **GraphQL** → sin acceso; **Realtime** → sin datos;
  3. `/ana/pending` y `/ana/items/…/decide` → 403;
  4. `/mcp`: 6 herramientas de lectura; `get_item` de la entrada c92d5b60 → contenido, identificador y fuente; `add_item` → rechazado;
  5. refrescar el permiso → sigue `oauth_reader`;
  6. **corte**: Ana ejecuta en su panel `update … set revoked_at = now() where label = 'oauth-test'` → `/mcp` da 401; restablece → vuelve a funcionar; borrar la fila → 401;
  7. cerrar sesiones de Ana → el permiso deja de valer; borrar la app → refrescar falla.
- Claude contrasta cada paso con el registro de auditoría.

## Si el hook falla: cómo recupera Ana su acceso por código
- El acceso al **panel de Supabase** (supabase.com) usa la cuenta de Supabase de Ana, no este proyecto: **no le afecta el hook**.
- Recuperación: supabase.com → proyecto neyen-mvp → **Authentication → Hooks** → desactivar «Customize Access Token (JWT) Claims» → volver a pedir el código en aprobar.thespiralwithin.ai.
- Si Ana no pudiera hacerlo: Claude puede reemplazar la función por una que devuelva el evento sin cambios (con su conector), mientras ella desactiva el hook.
- La página de aprobación (v2.3.1 o v2.4) no guarda nada: no hay datos que recuperar, solo volver a entrar.
