# Guía de instalación — Gestor Fútbol Sala + Supabase

Tiempo estimado: **15-20 minutos**. Sólo se hace una vez.

Al terminar tendrás:

- La app **subida a GitHub Pages** (lo que ya tenías).
- Una **base de datos en Supabase** (gratis, aguanta muchísimo más que 10 personas).
- **Login con email + contraseña** y **confirmación por correo** para quien se registre.
- Sólo **tú** puedes crear/editar/borrar. Los demás pueden mirar todo.
- Los cambios se ven **en tiempo real** en el móvil de todos.

---

## 1. Crea la cuenta de Supabase

1. Entra en <https://supabase.com> y pulsa **Start your project**.
2. Regístrate con tu cuenta de GitHub (lo más cómodo) o con email.
3. En el dashboard, pulsa **New project**.

## 2. Crea el proyecto

- **Name**: `futsal-atletico-parquet` (o el nombre que quieras).
- **Database Password**: pon una contraseña **fuerte y guárdala** en tu gestor de contraseñas (no la vas a usar tú, la usa Supabase por dentro).
- **Region**: la más cercana → **West EU (London)** o **Central EU (Frankfurt)**.
- **Pricing Plan**: **Free**.

Pulsa **Create new project**. Tarda unos 2 minutos en aprovisionarse.

## 3. Copia las dos claves de tu proyecto

Cuando esté listo, ve a: **Project Settings** (rueda dentada, abajo a la izquierda) → **API**.

Copia estos dos valores:

| Etiqueta en Supabase | Cómo se llama en `index.html` |
|---|---|
| **Project URL** (empieza por `https://xxxx.supabase.co`) | `SUPABASE_URL` |
| **Project API keys → anon / public** (una cadena `eyJhbGci...` larguísima) | `SUPABASE_ANON_KEY` |

> ⚠️ La `anon key` es pública **por diseño**. Va incrustada en el HTML — no pasa nada, la seguridad la ponen las políticas RLS que instalamos en el paso siguiente.
>
> La otra clave (**service_role**) **no la uses jamás** en el navegador. Ignórala.

## 4. Pega las claves en `index.html`

Abre `index.html` y busca al principio del `<script>` estas dos líneas:

```js
const SUPABASE_URL      = "REPLACE_WITH_YOUR_SUPABASE_URL";
const SUPABASE_ANON_KEY = "REPLACE_WITH_YOUR_SUPABASE_ANON_KEY";
```

Sustituye por lo que copiaste. Guarda.

## 5. Instala las tablas y las reglas de seguridad

En Supabase: **SQL Editor** (icono `< >` en el menú izquierdo) → **New query**.

1. Abre el archivo `schema.sql` de esta carpeta.
2. **Copia todo el contenido** y pégalo en el editor SQL.
3. **Antes de ejecutar**, busca la línea final:
   ```sql
   insert into public.admins (email) values ('jordiescoda07@gmail.com')
   ```
   Y cámbiala por **tu email real** (el que vas a usar para iniciar sesión como admin).
4. Pulsa **Run** (o Ctrl/Cmd + Enter).

Deberías ver algo como *Success. No rows returned* en verde. ✅

## 6. Configura la autenticación (login por email)

Ve a **Authentication** (icono de la persona) → **Providers** → **Email**.

- **Enable Email provider**: ON.
- **Confirm email**: ✅ **activado** — así todo el que se registre recibe correo de confirmación.
- **Secure email change**: ✅ activado.
- **Minimum password length**: 8 o más.
- Deja el resto por defecto y **Save**.

### 6.1 Añade tu dominio a la lista blanca

**Authentication** → **URL Configuration**:

- **Site URL**: la URL donde has publicado tu web. Ejemplos:
  - Si usas GitHub Pages: `https://jordiescoda07.github.io/nombre-del-repo/`
  - Si es un dominio propio: `https://tu-dominio.com/`
- **Redirect URLs** (añade ambas):
  - `https://jordiescoda07.github.io/nombre-del-repo/**` (con los dos asteriscos al final)
  - `http://localhost:*/**` (opcional, para probar en local abriendo el HTML)

Pulsa **Save**.

### 6.2 Traduce los correos al español (opcional pero recomendado)

**Authentication** → **Email Templates**. Hay 3 plantillas que verá el usuario:

**Confirm signup** → asunto y cuerpo:
```
Asunto: Confirma tu correo — Gestor Fútbol Sala

<h2>¡Bienvenido al equipo!</h2>
<p>Pulsa el botón para confirmar tu correo y entrar a la app:</p>
<p><a href="{{ .ConfirmationURL }}">Confirmar mi correo</a></p>
```

**Magic Link** (por si algún día lo activas) — mismo estilo.

**Reset password**:
```
Asunto: Recupera tu contraseña

<h2>Recupera tu contraseña</h2>
<p>Pulsa aquí para elegir una nueva:</p>
<p><a href="{{ .ConfirmationURL }}">Cambiar contraseña</a></p>
```

Guarda cada plantilla.

> 📮 En el plan gratuito Supabase manda los correos desde su servidor. Van bien pero pueden ir a spam la primera vez. Cuando la app esté rodada, si quieres, se puede conectar un SMTP propio (Resend, Postmark…) desde **Authentication → Emails → SMTP Settings**.

## 7. Crea tu cuenta de admin

1. Abre tu web (o el `index.html` en el navegador).
2. Arriba a la derecha verás **Iniciar sesión**.
3. Pincha en la pestaña **Registrarme** y usa **el mismo email que pusiste como admin** en el SQL.
4. Elige una contraseña. Pulsa **Registrarme**.
5. Ve a tu correo, abre el mail de Supabase, pulsa el enlace de confirmación.
6. Vuelve a la web, pulsa **Iniciar sesión**, mete tu email y contraseña.
7. Deberías ver arriba una etiqueta **ADMIN** y todos los botones de "Añadir…" activados. 🎉

## 8. Sube los archivos actualizados al repo de GitHub

Desde la carpeta con `index.html`:

```bash
git add index.html schema.sql SETUP-SUPABASE.md
git commit -m "Migrar a Supabase: auth, admin gating y realtime"
git push
```

Espera 1-2 minutos a que GitHub Pages redeploye. Recarga.

## 9. Comparte con tu equipo

Manda a los del equipo el link de la web. Pueden:

- **Entrar sin cuenta** y ver todo (plantilla, resultados, clasificación, estadísticas).
- **Registrarse** con su email (recibirán confirmación) si quieres tenerlos identificados. Aunque estén logueados **no podrán editar nada** — sólo tú.

## 10. Añadir más admins en el futuro (opcional)

Si algún día quieres que otra persona sea admin:

**SQL Editor → New query:**

```sql
insert into public.admins (email) values ('nuevo-admin@correo.com');
```

Ese email podrá editar en cuanto inicie sesión.

Para quitar un admin:

```sql
delete from public.admins where email = 'nuevo-admin@correo.com';
```

---

## Preguntas frecuentes

**¿Y si me olvido de la contraseña?**
Desde el modal de login, pulsa "¿Olvidaste la contraseña?" — te llega un correo para elegir una nueva.

**¿Qué pasa si el proyecto Supabase se pausa por inactividad?**
El plan gratis pausa proyectos tras 7 días sin actividad. Con 10 personas en temporada no va a pasar. Si pasa, se despausa solo cuando alguien entre (la primera carga tarda ~30 segundos).

**¿Los datos están seguros?**
Sí. Todas las reglas de escritura pasan por `is_admin()` en la propia base de datos. Aunque alguien vea el código y sepa la `anon key`, el servidor le rebota cualquier intento de escribir.

**¿Puedo hacer copia de seguridad?**
Sí, en Ajustes tienes "Exportar datos" (JSON). También puedes ir a Supabase → **Database → Backups** (backups automáticos en el plan gratis).

**¿Cómo veo el historial de cambios?**
En Ajustes → "Historial de cambios" verás las últimas 50 acciones (quién hizo qué y cuándo).
