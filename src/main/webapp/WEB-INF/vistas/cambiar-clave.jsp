<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cambiar contraseña | JavaSysWeb 507</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/panel.css">
    <!-- Tema común JavaSysWeb 507: morado y dorado -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tema507.css?v=507-final">
</head>
<body class="pg-body">
<div class="pg-app">
    <header class="pg-header">
        <div class="pg-container pg-header-content">
            <div class="pg-brand">
                <span class="pg-brand-icon" aria-hidden="true">🛒</span>
                <span><strong>JavaSys<span>Web</span></strong><small>La mejor tienda de Panamá 507 🇵🇦</small></span>
            </div>
            <span class="pg-auth-header-note">🔒 Protección de tu cuenta</span>
        </div>
    </header>

    <main class="pg-container pg-auth-main">
        <div class="pg-auth-layout">
            <aside class="pg-auth-story">
                <span class="pg-auth-kicker">SEGURIDAD JAVASYSWEB</span>
                <div class="pg-auth-art" aria-hidden="true">🦜 <span>🌿</span> 🦥</div>
                <h1>Un acceso más seguro para tu tienda.</h1>
                <p>Antes de continuar, establece una contraseña personal para proteger la información del inventario.</p>
                <div class="pg-auth-benefits"><span>✓ Contraseña protegida con BCrypt</span><span>✓ Acceso mediante sesión</span><span>✓ Datos gestionados en SQL Server</span></div>
            </aside>

            <section class="pg-auth-card" aria-labelledby="titulo-cambio">
                <div class="pg-auth-lock" aria-hidden="true">🔐</div>
                <span class="pg-eyebrow">CAMBIO OBLIGATORIO</span>
                <h2 id="titulo-cambio">Crea tu nueva contraseña</h2>
                <p class="pg-auth-intro">Escribe una contraseña diferente de la temporal y confírmala para continuar.</p>

                <% if (request.getAttribute("error") != null) { %>
                    <div class="pg-alert-error" role="alert"><%= request.getAttribute("error") %></div>
                <% } %>

                <form id="formCambioClave" action="${pageContext.request.contextPath}/cambiar-clave" method="post">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfCambioClave}">
                    <div class="pg-form-field">
                        <label for="nuevaClave">Nueva contraseña</label>
                        <div class="pg-password-wrap">
                            <input type="password" id="nuevaClave" name="nuevaClave" minlength="10" autocomplete="new-password" placeholder="Mínimo 10 caracteres" required>
                            <button type="button" class="pg-eye-btn" data-toggle="nuevaClave" aria-label="Mostrar nueva contraseña" aria-pressed="false">👁️</button>
                        </div>
                    </div>
                    <div class="pg-form-field">
                        <label for="confirmarClave">Confirmar contraseña</label>
                        <div class="pg-password-wrap">
                            <input type="password" id="confirmarClave" name="confirmarClave" minlength="10" autocomplete="new-password" placeholder="Repite la nueva contraseña" required>
                            <button type="button" class="pg-eye-btn" data-toggle="confirmarClave" aria-label="Mostrar confirmación" aria-pressed="false">👁️</button>
                        </div>
                    </div>
                    <p class="pg-password-hint">🛡️ Usa al menos 10 caracteres. No reutilices tu contraseña anterior.</p>
                    <button type="submit" class="pg-primary-button">Actualizar contraseña <span aria-hidden="true">→</span></button>
                </form>
                <p class="pg-auth-bottom">Al finalizar, volverás al inicio de sesión para entrar con tu nueva contraseña.</p>
            </section>
        </div>
    </main>

    <footer class="pg-footer"><div class="pg-container pg-footer-content"><span>© 2026 JavaSysWeb · Tienda Panamá 507</span><span>Protegemos tu cuenta 🛡️</span></div></footer>
</div>
<script>
    document.querySelectorAll('[data-toggle]').forEach(function (boton) {
        boton.addEventListener('click', function () {
            const campo = document.getElementById(boton.dataset.toggle);
            const mostrar = campo.type === 'password';
            campo.type = mostrar ? 'text' : 'password';
            boton.textContent = mostrar ? '🙈' : '👁️';
            boton.setAttribute('aria-pressed', String(mostrar));
            boton.setAttribute('aria-label', mostrar ? 'Ocultar contraseña' : 'Mostrar contraseña');
        });
    });
    const formulario = document.getElementById('formCambioClave');
    const nuevaClave = document.getElementById('nuevaClave');
    const confirmarClave = document.getElementById('confirmarClave');
    confirmarClave.addEventListener('input', function () { confirmarClave.setCustomValidity(''); });
    formulario.addEventListener('submit', function (evento) {
        if (nuevaClave.value !== confirmarClave.value) {
            confirmarClave.setCustomValidity('Las contraseñas no coinciden.');
            confirmarClave.reportValidity();
            evento.preventDefault();
        }
    });
</script>
</body>
</html>
