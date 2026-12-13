// Giữ Swagger trong một tài liệu HTML riêng để CSS của Todart và Swagger không ảnh hưởng nhau.
export function GET() {
  return new Response(`<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Todart · Swagger UI</title>
  <link rel="stylesheet" href="/swagger/ui.css">
  <style>
    body { margin:0; background:#fafbff }
    header { display:flex; align-items:center; gap:20px; flex-wrap:wrap; padding:16px max(20px,calc((100% - 1420px)/2)); background:#28263d; font:14px system-ui; color:white }
    header a { color:#efeaff }
    header strong { font-size:19px; margin-right:auto }
    .swagger-ui .info { margin:28px 0 16px }
    .swagger-ui .info .title { font-size:30px }
    .swagger-ui .scheme-container { padding:14px 0 }
    .swagger-ui .opblock { border-radius:9px; box-shadow:none }
  </style>
</head>
<body>
  <header>
    <strong>Todart / Swagger</strong>
    <a href="/" target="_blank" rel="noopener">Mở Todart</a>
    <a href="/api/openapi.json">OpenAPI JSON</a>
  </header>
  <div id="swagger-ui"></div>
  <script src="/swagger/ui.js"></script>
  <script>
    const ui = SwaggerUIBundle({
      dom_id: "#swagger-ui",
      url: "/api/openapi.json",
      validatorUrl: null,
      queryConfigEnabled: false,
      persistAuthorization: false,
      deepLinking: true,
      filter: true,
      tryItOutEnabled: true,
      defaultModelsExpandDepth: -1,
      // Chỉ nhận token từ endpoint đăng nhập cùng origin. Không lưu JWT vào localStorage.
      responseInterceptor(response) {
        const url = new URL(response.url, location.origin);
        if (response.status === 200 && url.origin === location.origin) {
          const data = response.obj?.data;
          if (["/api/v1/auth/login", "/api/v1/auth/register", "/api/v1/auth/google"].includes(url.pathname)) {
            if (data?.accessToken) ui.preauthorizeApiKey("bearerAuth", data.accessToken);
            else if (data?.user) ui.authActions.logout(["bearerAuth"]);
          }
          if (url.pathname === "/api/v1/auth/logout" && data?.loggedOut) {
            ui.authActions.logout(["bearerAuth"]);
          }
        }
        return response;
      }
    });
  </script>
</body>
</html>`, { headers: {
    "Content-Type": "text/html; charset=utf-8",
    "Content-Security-Policy": "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'",
    "Referrer-Policy": "no-referrer",
  } });
}
