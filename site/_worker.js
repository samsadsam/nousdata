// Cloudflare Pages advanced-mode Worker — makes `curl -fsSL https://kelam.sh | sh` work.
//
// All requests hit this Worker. For the site root (/) requested by a command-line client
// (curl/wget/etc., or any request that doesn't want HTML) we return install.sh as a shell
// script. Browsers asking for HTML, and every other path, fall through to the static assets.
export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (url.pathname === "/" && request.method === "GET") {
      const ua = (request.headers.get("user-agent") || "").toLowerCase();
      const accept = (request.headers.get("accept") || "").toLowerCase();
      const isCli =
        /\b(curl|wget|fetch|libfetch|httpie|powershell|python-requests)\b/.test(ua) ||
        !accept.includes("text/html");

      if (isCli) {
        const res = await env.ASSETS.fetch(new URL("/install.sh", url));
        return new Response(res.body, {
          status: 200,
          headers: {
            "content-type": "text/x-shellscript; charset=utf-8",
            "cache-control": "no-cache",
          },
        });
      }
    }

    return env.ASSETS.fetch(request);
  },
};
