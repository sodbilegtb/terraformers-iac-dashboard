// Team Terraformers - Dashboard App
// Die App ist bewusst einfach: Sie dient nur als sichtbarer Nachweis,
// dass die Terraform-Infrastruktur (EC2, ECR, S3, ALB) funktioniert.

const express = require("express");
const app = express();

const PORT = process.env.PORT || 3000;

// Diese Werte werden von EC2 User Data beim "docker run" gesetzt
const INSTANCE_ID = process.env.INSTANCE_ID || "unbekannt";
const AVAILABILITY_ZONE = process.env.AVAILABILITY_ZONE || "unbekannt";
const IMAGE_TAG = process.env.IMAGE_TAG || "latest";

// Config aus S3 (wird von User Data als JSON-String übergeben)
let configMessage = "Keine Config aus S3 geladen";
try {
  if (process.env.CONFIG_JSON) {
    const parsed = JSON.parse(process.env.CONFIG_JSON);
    configMessage = parsed.message || JSON.stringify(parsed);
  }
} catch (err) {
  configMessage = "Config aus S3 konnte nicht geparst werden";
}

// Health Check fuer ALB Target Group und Pipeline Smoke Test
app.get("/health", (req, res) => {
  res.json({
    status: "ok",
    service: "terraformers-dashboard",
    managed_by: "terraform",
  });
});

// Browser-Dashboard
app.get("/", (req, res) => {
  const now = new Date().toISOString();
  res.send(`<!DOCTYPE html>
<html lang="de">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Team Terraformers – IaC Dashboard</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: 'Segoe UI', system-ui, sans-serif;
      background: linear-gradient(135deg, #0f172a 0%, #1e293b 60%, #4c1d95 100%);
      color: #e2e8f0;
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      padding: 40px 20px;
    }
    h1 { font-size: 2rem; margin-bottom: 4px; }
    h1 span { color: #a78bfa; }
    .subtitle { color: #94a3b8; margin-bottom: 30px; }
    .status {
      background: #16a34a; color: white; padding: 6px 18px;
      border-radius: 999px; font-weight: 600; margin-bottom: 30px;
    }
    .grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
      gap: 16px; width: 100%; max-width: 900px;
    }
    .card {
      background: rgba(255,255,255,0.06);
      border: 1px solid rgba(255,255,255,0.12);
      border-radius: 12px; padding: 20px;
    }
    .card .label {
      font-size: 0.75rem; text-transform: uppercase;
      letter-spacing: 1px; color: #a78bfa; margin-bottom: 8px;
    }
    .card .value { font-size: 1.05rem; word-break: break-all; }
    .footer { margin-top: 30px; color: #64748b; font-size: 0.85rem; }
  </style>
</head>
<body>
  <h1><span>Team Terraformers</span></h1>
  <p class="subtitle">Containerized IaC Dashboard mit Terraform, EC2, ECR, S3, ALB &amp; GitLab CI/CD</p>
  <div class="status">Status: OK</div>
  <div class="grid">
    <div class="card"><div class="label">Instance ID</div><div class="value">${INSTANCE_ID}</div></div>
    <div class="card"><div class="label">Availability Zone</div><div class="value">${AVAILABILITY_ZONE}</div></div>
    <div class="card"><div class="label">Container Image Tag</div><div class="value">${IMAGE_TAG}</div></div>
    <div class="card"><div class="label">Config aus S3</div><div class="value">${configMessage}</div></div>
    <div class="card"><div class="label">Infrastruktur</div><div class="value">Managed by Terraform</div></div>
    <div class="card"><div class="label">Deployment</div><div class="value">Deployed via GitLab CI/CD</div></div>
  </div>
  <p class="footer">Timestamp: ${now} &middot; Hochschulprojekt Cloud Computing</p>
</body>
</html>`);
});

app.listen(PORT, () => {
  console.log(`terraformers-dashboard laeuft auf Port ${PORT}`);
});
