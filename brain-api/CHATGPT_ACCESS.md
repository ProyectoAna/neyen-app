# Acceso de ChatGPT al NEYĒN Brain (solo lectura) · v2.4 borrador r3

Estado: **BORRADOR. No desplegado ni activado.** Perplexity (revisión r2, 8 dic): *GO condicionado para pasar a pruebas, NO-GO para activar o conectar ChatGPT*. Cada paso de activación necesita el sí de Ana, uno a uno.

## Qué podrá y qué no
- Podrá: buscar y leer entradas e hilos del cerebro, con su identificador, estado y fuente.
- No podrá: escribir, proponer, aprobar ni rechazar en el cerebro; ver lo sensible o archivado; entrar en la página de aprobación.
- No podrá usar su permiso contra la base de datos (perfil, diario, ajustes…): su permiso lleva el rol `oauth_reader`, sin acceso a ninguna tabla. *Pendiente de probar*, y antes hay que cerrar las funciones abiertas a todos (ver abajo).

## Antes de nada: funciones abiertas a cualquiera (hallazgo del 8 dic, independiente de ChatGPT)
19 funciones antiguas de `public` se ejecutan con permisos de administrador y **cualquiera con la clave pública** puede llamarlas hoy. Hay que cerrarlas (con el sí de Ana) antes de activar el rol `oauth_reader`, que también podría llamarlas.
- Escriben datos: `increment_xp` (cambia la puntuación de cualquier perfil) y `backfill_link_snapshots`.
- Leen la memoria antigua (metadata, tag_audit): `weekly_anchor_snapshot`, `weekly_digest`, `search_entries`, `graph_data`, `get_history`, `anchor_trend`, `compare_nodes`, `declining_nodes`, `leaderboard`, `orphaned_nodes`, `role_distribution`, `slowest_growing`, `top_node_spotlight`, `trend_sparkline`.
- Solo de disparadores (no se pueden llamar directamente; se dejan): `handle_new_user`, `snapshot_link_count`, `rls_auto_enable`.
- Tablas abiertas a todos: ninguna. Otros esquemas (storage, realtime, graphql, extensions): sin acceso para `PUBLIC`.

## Cómo retirar el acceso
1. **Corte inmediato (lo puede hacer Ana sola):** Supabase → SQL Editor → pegar y pulsar Run:
   `update public.brainapi_oauth_clients set revoked_at = now() where label = 'chatgpt';`
   La siguiente consulta de ChatGPT falla. Para devolver el acceso: lo mismo con `revoked_at = null`.
2. **Supabase → Authentication → OAuth Apps:** borrar la app «ChatGPT · NEYĒN Brain».
3. **Supabase → Authentication → Users → tu usuario → cerrar sesiones** (si no, el permiso emitido caduca en ~1 hora; por confirmar).
4. **ChatGPT → Ajustes → Apps:** desconectar o borrar la app.

Pulsar «Salir» en la página de aprobación **no** retira el acceso de ChatGPT.

## Si la página de aprobación se bloquea tras el cambio
La página rechaza cualquier sesión que no reconozca (falla cerrada). Si te dice «Esta cuenta no puede aprobar» después de desplegar: avisa a Claude o a Perplexity; se vuelve a la versión 2.3.1 (redeploy) en minutos. Tus datos no se tocan. Si el problema es el hook: Supabase → Authentication → Hooks → desactivar «Customize Access Token».

## Orden de pruebas (Perplexity, r2)
1. **Sin riesgo, ya:** comprobación automática del código (Deno check y lint, en GitHub) y consultas de solo lectura de permisos. *Hechas las consultas; resultado arriba.*
2. **Con tu sí:** cerrar las funciones abiertas y crear la tabla del corte inmediato.
3. **Con tu sí:** aplicar el rol `oauth_reader` y activar el hook. Comprobar enseguida que tu código por email y la página de aprobación siguen funcionando, y que el rollback del hook funciona.
4. **Con una app de prueba de usar y tirar (no ChatGPT):** decodificar un token real (`client_id`, `role = oauth_reader`), refrescarlo (sigue `oauth_reader`), y probar con él:
   - REST, Storage, Realtime y GraphQL: todo **denegado**.
   - `/ana/pending` y `/ana/items/…/decide`: **403**.
   - `/mcp`: solo 6 herramientas de lectura; escrituras rechazadas; un fallo de auditoría corta la lectura.
   - Otro `client_id`, otro usuario, token caducado, tras cerrar sesiones, tras `revoked_at`: **401**.
   - Borrar la app de prueba → refrescar → **falla**.
   Después se borra la app de prueba.
5. **Solo entonces:** registrar ChatGPT, comprobar que encuentra el inicio de sesión por sí solo, y la prueba final de la lente TVÖ (identificador y fuente correctos).
