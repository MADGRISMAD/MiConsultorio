#!/usr/bin/env bash
# Avisa por correo cómo terminó el deploy a producción. Lo llama el workflow "CI" (job notify-deploy).
# Variables: SMTP_USER SMTP_PASS NOTIFY_TO [SMTP_HOST SMTP_PORT MAIL_FROM] RESULT SHA ACTOR AUTHOR COMMIT_MSG RUN_URL
#            REPO BRANCH APP_URL. Con SMTP_INSECURE=1 no exige TLS (solo para pruebas locales).
set -euo pipefail

if [ -z "${SMTP_USER:-}" ] || [ -z "${SMTP_PASS:-}" ] || [ -z "${NOTIFY_TO:-}" ]; then
  echo "Faltan SMTP_USER, SMTP_PASS o DEPLOY_NOTIFY_TO: no se envía correo."
  exit 0
fi

# Las contraseñas de aplicación de Gmail se muestran con espacios; el servidor las quiere juntas.
SMTP_PASS="$(printf '%s' "$SMTP_PASS" | tr -d '[:space:]"'"'")"
SMTP_USER="$(printf '%s' "$SMTP_USER" | tr -d '[:space:]"'"'")"
HOST="${SMTP_HOST:-smtp.gmail.com}"
PORT="${SMTP_PORT:-587}"
FROM="${MAIL_FROM:-Caresia <$SMTP_USER>}"
FROM="$(printf '%s' "$FROM" | tr -d '\r\n')"

# Destinatarios: aceptan comas, espacios o saltos de línea. Nunca van en el cuerpo ni en las cabeceras
# visibles: el mensaje se envía "a" la propia cuenta y los demás reciben copia oculta.
mapfile -t RCPT < <(printf '%s' "$NOTIFY_TO" | tr ',;\r\n' '\n\n\n\n' | tr -d ' "'"'" | sed '/^$/d' | { grep -E '^[^@<>]+@[^@<>]+$' || true; } | awk '!v[tolower($0)]++')
if [ "${#RCPT[@]}" -eq 0 ]; then
  echo "::warning::DEPLOY_NOTIFY_TO no tiene ningún correo válido."
  exit 0
fi

html_escape() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g'; }
MONTHS=(ene feb mar abr may jun jul ago sep oct nov dic)
ts="$(TZ=America/Tijuana date '+%-d|%-m|%Y|%H:%M|')"
IFS='|' read -r d m y hm _ <<<"$ts"
WHEN="$d ${MONTHS[$((m-1))]} $y · $hm h · Tijuana"

APP_URL="${APP_URL:-https://caresia.mx}"
APP="$(printf '%s' "$APP_URL" | html_escape)"
RUN="$(printf '%s' "${RUN_URL:-}" | html_escape)"
btn() { printf '<a href="%s" style="display:inline-block;margin:0 8px 8px 0;padding:13px 24px;border-radius:999px;border:1px solid #0b2540;background:%s;color:%s;font-weight:600;text-decoration:none">%s</a>' "$1" "$2" "$3" "$4"; }

if [ "${RESULT:-}" = "success" ]; then
  SUBJECT="Deploy listo · Caresia"
  TITLE="Caresia ya está publicada"; TITLE_COLOR="#0b2540"
  INTRO="El cambio ya está en línea y el servicio responde."
  BUTTONS="$(btn "$APP" "#0b2540" "#ffffff" "Abrir Caresia")$(btn "$RUN" "#ffffff" "#0b2540" "Ver el registro")"
else
  SUBJECT="Deploy falló · Caresia"
  TITLE="El deploy falló"; TITLE_COLOR="#b8282c"
  INTRO="El cambio no se publicó bien. Abre el registro para ver en qué paso falló."
  BUTTONS="$(btn "$RUN" "#0b2540" "#ffffff" "Ver el registro")"
fi

SHORT="${SHA:0:7}"
CHANGE="$(printf '%s\n' "${COMMIT_MSG:-}" | sed -n 1p)"
row() { printf '<tr><td style="padding:9px 14px 9px 0;border-bottom:1px solid #c9d5df;color:#5a6a7a;vertical-align:top;width:34%%">%s</td><td style="padding:9px 0;border-bottom:1px solid #c9d5df;color:#0b2540;font-weight:600;word-break:break-word">%s</td></tr>' "$1" "$(printf '%s' "$2" | html_escape)"; }
ROWS="$(row Cambio "$CHANGE")$(row Versión "$SHORT")$(row "Lo subió" "${AUTHOR:-${ACTOR:-}}")$(row Fecha "$WHEN")"

# Mismo diseño que los correos de la app (backend/internal/api/emails.go, layout).
HTML="$(cat <<EOF
<!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="light"></head><body style="margin:0;background:#eef3f7;font-family:'Instrument Sans','Segoe UI',Helvetica,Arial,sans-serif;color:#0b2540">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#eef3f7"><tr><td align="center" style="padding:28px 12px 32px">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:560px;background:#ffffff;border:1px solid #0b2540;text-align:left">
<tr><td style="padding:22px 28px 18px"><table role="presentation" cellpadding="0" cellspacing="0"><tr>
<td style="padding:0 12px 0 0;vertical-align:middle"><img src="https://caresia.mx/apple-touch-icon.png" width="40" height="40" alt="" style="display:block;border:0"></td>
<td style="vertical-align:middle;font-family:'STIX Two Text',Georgia,'Times New Roman',serif;font-size:26px;line-height:1;color:#0b2540">Caresia</td></tr></table></td></tr>
<tr><td style="padding:0 28px"><div style="border-top:3px solid #0b2540;border-bottom:1px solid #0b2540;height:3px;font-size:0;line-height:0">&nbsp;</div></td></tr>
<tr><td style="padding:26px 28px 12px;font-family:'STIX Two Text',Georgia,'Times New Roman',serif;font-size:29px;line-height:1.2;color:${TITLE_COLOR}">${TITLE}</td></tr>
<tr><td style="padding:0 28px 26px;font-size:16px;line-height:1.6;color:#425468"><p style="margin:0 0 14px">${INTRO}</p>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="margin:8px 0 24px;border-collapse:collapse;border-top:1px solid #0b2540;font-size:15px;line-height:1.45">${ROWS}</table>
${BUTTONS}</td></tr>
</table>
<p style="margin:18px 0 0;font-size:12px;line-height:1.5;color:#5a6a7a">Aviso automático para el equipo de Caresia.</p>
<p style="margin:22px 0 0;font-size:12px;line-height:1.5;color:#5a6a7a">Un producto de</p>
<p style="margin:4px 0 0"><a href="https://www.hyperionmkt.com" style="color:#5a6a7a;font-size:15px;font-weight:700;text-decoration:none"><img src="https://www.hyperionmkt.com/brand/hyperion-correo.png" width="104" height="27" alt="Hyperion" style="display:inline-block;border:0"></a></p>
</td></tr></table></body></html>
EOF
)"

TEXT="${TITLE}

${INTRO}

Cambio: ${CHANGE}
Versión: ${SHORT}
Lo subió: ${AUTHOR:-${ACTOR:-}}
Fecha: ${WHEN}

Sitio: ${APP_URL}
Registro: ${RUN_URL:-}
"

b64() { base64 -w0 | fold -w 76; }
BOUNDARY="caresia-$(date +%s)-$RANDOM"
SUBJECT_B64="=?UTF-8?B?$(printf '%s' "$SUBJECT" | base64 -w0)?="
FROM_NAME="${FROM%%<*}"; FROM_ADDR="$(printf '%s' "$FROM" | sed -n 's/.*<\(.*\)>.*/\1/p')"; FROM_ADDR="${FROM_ADDR:-$FROM}"
if [ -n "$(printf '%s' "$FROM_NAME" | tr -d '[:space:]')" ] && [ "$FROM_NAME" != "$FROM" ]; then
  FROM_HDR="=?UTF-8?B?$(printf '%s' "$FROM_NAME" | sed 's/[[:space:]]*$//' | base64 -w0)?= <${FROM_ADDR}>"
else
  FROM_HDR="$FROM_ADDR"
fi

{
  printf 'From: %s\r\n' "$FROM_HDR"
  printf 'To: %s\r\n' "$FROM_ADDR"            # los destinatarios reales van en copia oculta
  printf 'Subject: %s\r\n' "$SUBJECT_B64"
  printf 'MIME-Version: 1.0\r\n'
  printf 'Content-Type: multipart/alternative; boundary="%s"\r\n\r\n' "$BOUNDARY"
  printf -- '--%s\r\nContent-Type: text/plain; charset=UTF-8\r\nContent-Transfer-Encoding: base64\r\n\r\n%s\r\n' "$BOUNDARY" "$(printf '%s' "$TEXT" | b64)"
  printf -- '--%s\r\nContent-Type: text/html; charset=UTF-8\r\nContent-Transfer-Encoding: base64\r\n\r\n%s\r\n' "$BOUNDARY" "$(printf '%s' "$HTML" | b64)"
  printf -- '--%s--\r\n' "$BOUNDARY"
} > mail.eml

args=(--url "smtp://$HOST:$PORT" --mail-from "$SMTP_USER" --upload-file mail.eml -sS -f)
[ "${SMTP_INSECURE:-}" = "1" ] || args+=(--ssl-reqd --user "$SMTP_USER:$SMTP_PASS")
for r in "${RCPT[@]}"; do args+=(--mail-rcpt "$r"); done

if ! curl "${args[@]}"; then
  echo "::warning title=No se pudo enviar el correo del deploy::El servidor SMTP rechazó el acceso o la conexión. Revisa SMTP_USER (correo completo) y SMTP_PASS (contraseña de APLICACIÓN de Gmail, no la normal). El deploy en sí no se afectó."
  exit 1
fi
echo "Correo enviado a ${#RCPT[@]} destinatario(s)."
