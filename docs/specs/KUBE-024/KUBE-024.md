---
id: KUBE-024
title: "Caddy: cabeceras de seguridad en todas las rutas"
url:
status: todo
depends_on: []
---

# Caddy: cabeceras de seguridad en todas las rutas

## Description

`source/caddy.py` no escribe ninguna cabecera hoy. Agregar un snippet común a todas las rutas generadas.

## Requirements

- En `Caddy.caddy_header`, agregar el snippet `(security)` al principio del archivo generado.
- En el bucle de rutas, escribir `import security` justo después de abrir cada bloque de sitio.
- Cuidar que `Caddy.clean()` no borre ni duplique el snippet.
- No poner `X-Frame-Options` ni una `Content-Security-Policy` global, rompen servicios embebidos y cada app necesita la suya.
- No repetir `Strict-Transport-Security`, ya está en Cloudflare.

## Acceptance criteria

- [ ] `python3 init.py` regenera los `host/*/caddyfile` con el diff esperado.
- [ ] `caddy validate` pasa sobre el Caddyfile generado.
- [ ] `curl -sI https://dagu.iardo.live | grep -iE "x-content-type|referrer|server"` muestra las cabeceras tras el deploy.

## Related specs

- KUBE-018

## Notes

Snippet propuesto:

```
(security) {
	header {
		X-Content-Type-Options nosniff
		Referrer-Policy strict-origin-when-cross-origin
		-Server
	}
}
```

Validar antes de desplegar:

```bash
docker run --rm -v "$PWD/caddyfile:/etc/caddy/Caddyfile:ro" caddy:2.10.2 caddy validate --config /etc/caddy/Caddyfile
```

Si se quiere protección contra clickjacking, `X-Frame-Options` va por servicio, solo en los que no se embeben.
