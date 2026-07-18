// Minimal static file server for the built web shell (dev + E2E only).
// Usage: node scripts/serve.js [port] [dir]
const http = require("http");
const fs = require("fs");
const path = require("path");

const port = Number(process.argv[2] || 8177);
const dir = path.resolve(process.argv[3] || path.join(__dirname, "..", "www"));

const mime = {
	".html": "text/html",
	".js": "text/javascript",
	".css": "text/css",
	".png": "image/png",
	".mp3": "audio/mpeg",
	".map": "application/json",
};

http
	.createServer((req, res) => {
		const rel = decodeURIComponent(req.url.split("?")[0]);
		const file = rel === "/" ? "/index.html" : rel;
		const full = path.join(dir, path.normalize(file));
		if (!full.startsWith(dir)) {
			res.writeHead(403);
			return res.end("forbidden");
		}
		fs.readFile(full, (err, data) => {
			if (err) {
				res.writeHead(404);
				return res.end("not found");
			}
			res.writeHead(200, { "Content-Type": mime[path.extname(full)] || "application/octet-stream" });
			res.end(data);
		});
	})
	.listen(port, () => console.log(`serving ${dir} on http://localhost:${port}`));
