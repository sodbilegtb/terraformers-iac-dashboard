# Präsentationsleitfaden (5–10 Minuten)

**Vorbereitung (wichtig!):** Infrastruktur ca. 30 Minuten vor der Präsentation deployen. Live nur zeigen, nicht live von Null aufbauen (Risiko 2: ALB/EC2 brauchen Zeit). Browser-Tabs vorbereiten: GitLab Pipeline, ALB-URL, AWS Console (EC2, Target Group, ECR, S3, CloudWatch).

## Ablauf

### 1. Problem (≈1 Min.)
Manuelle Cloud-Konfiguration: fehleranfällig, nicht reproduzierbar, nicht versionierbar, schwer aufzuräumen. "Wer hat vor drei Wochen diese Security Group angelegt – und warum?"

### 2. Lösung (≈1 Min.)
Infrastructure as Code mit Terraform: Infrastruktur als versionierter, reviewbarer Code. GitLab CI/CD automatisiert Build und Deployment. Ein Befehl baut alles auf, ein Befehl räumt alles weg.

### 3. Architektur (≈1,5 Min.)
Diagramm zeigen (docs/architecture.md):
GitLab → ECR → EC2 → ALB → Browser, S3 liefert Config, CloudWatch überwacht, Terraform erstellt alles.
Kurz das Henne-Ei-Problem erklären: erst ECR (bootstrap), dann Image, dann Plattform.

### 4. Terraform-Code (≈1 Min.)
Kurz `infra/platform/` zeigen – ein File pro Thema (vpc.tf, alb.tf, ...). Eine Datei exemplarisch öffnen (z. B. alb.tf): "Das hier IST unser Load Balancer."

### 5. Pipeline (≈1 Min.)
GitLab Pipeline zeigen: validate ✓, bootstrap-ecr ✓, build-image ✓, plan ✓, apply ✓, smoke-test ✓. Auf manuelle Gates hinweisen (apply/destroy).

### 6. Live-Demo (≈2 Min.)
- ALB-URL im Browser öffnen → Dashboard zeigen (Instance ID, AZ, Image Tag, S3-Config, Timestamp)
- **Mehrfach refreshen** → Instance ID wechselt → Load Balancing sichtbar!
- `curl <alb-url>/health` im Terminal

### 7. AWS Console (≈1,5 Min.) – zügig durchklicken
- EC2: zwei laufende Instanzen
- Target Group: 2/2 healthy
- ECR: Image mit Commit-SHA-Tag
- S3: config.json
- CloudWatch: Dashboard mit Request Count / CPU

### 8. Cleanup + Fazit (≈1 Min.)
`terraform destroy` erklären (nicht live ausführen, dauert zu lange – Screenshot zeigen oder danach ausführen). Fazit: gesamte Infrastruktur = Code = reproduzierbar, versioniert, löschbar.

## Mögliche Fragen & Antworten

- **Warum kein Kubernetes?** Overkill für zwei Container; EC2+Docker ist transparenter und schneller deployed.
- **Warum zwei Terraform-Bereiche?** ECR muss vor dem Image-Push existieren, das Image vor dem EC2-Start.
- **Wie kommen Secrets in die Pipeline?** GitLab CI/CD-Variablen (masked). Keine Credentials im Code.
- **Was kostet das?** Cent-Bereich für die Demo-Dauer; ALB ist der größte Posten (~0,03 $/h).
- **Wie skaliert das?** Nächster Schritt wäre eine Auto Scaling Group statt fester Instanzen.
