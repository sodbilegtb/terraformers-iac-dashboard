# Containerized IaC Dashboard mit Terraform, EC2, ECR, S3, ALB und GitLab CI/CD

**Team Terraformers** · Modul Cloud Computing · Deep Dive Practical Task

| Name | Matrikelnummer |
|---|---|
| Sodbilegt Barsbold | 585235 |
| Tumennast Tumurbaatar | 588437 |


## 1. Projektübersicht 

Dieses Projekt zeigt, wie eine komplette Cloud-Infrastruktur ohne einen einzigen Klick in der AWS Console entsteht. Alles wird als Code beschrieben (Terraform) und über GitLab CI/CD automatisiert deployed.

Die sichtbare Demo ist ein kleines Dashboard im Browser. Die App selbst ist bewusst einfach gehalten – sie ist nur der Beweis, dass die Infrastruktur funktioniert. Das eigentliche Thema ist **Infrastructure as Code**.

Was passiert bei einem Push ins Repository:

1. Terraform wird validiert.
2. Das ECR Repository wird erstellt (falls es noch nicht existiert).
3. Ein Docker-Image der App wird gebaut und nach Amazon ECR gepusht.
4. Terraform plant und erstellt die komplette Infrastruktur: VPC, Subnets, Security Groups, IAM, S3, zwei EC2-Instanzen, Application Load Balancer und ein CloudWatch Dashboard.
5. Ein Smoke Test prüft, ob `/health` über den Load Balancer erreichbar ist.
6. Nach der Demo räumt `terraform destroy` alles wieder auf.

## 2. Architektur

```text
Developer Push
     |
     v
GitLab CI/CD Pipeline
     |
     |-- Terraform validate
     |-- ECR bootstrap
     |-- Docker image build + push to ECR
     |-- Terraform plan
     |-- Terraform apply (manuell)
     |-- Smoke test
     |
     v
AWS Cloud (eu-central-1)
     |
     |-- VPC (10.0.0.0/16)
     |-- 2 Public Subnets (2 AZs)
     |-- Internet Gateway + Route Table
     |-- Security Groups (ALB: 80 offen, EC2: 80 nur vom ALB)
     |-- Application Load Balancer + Target Group (/health)
     |-- 2 EC2 Instances (t3.micro, Docker via User Data)
     |-- Amazon ECR (Docker Image)
     |-- S3 Bucket (config.json)
     |-- IAM Role / Instance Profile (minimale Rechte)
     |-- CloudWatch Dashboard
     |
     v
Browser: http://<alb-dns-name>
```

**Traffic-Fluss:** Browser → ALB (Port 80) → EC2-Instanzen (Port 80) → Docker-Container (Port 3000).

**Beim EC2-Start (User Data):** Docker installieren → `config.json` aus S3 laden → bei ECR anmelden → Image pullen → Container mit Instance-Metadaten als Environment Variables starten.

Details und Begründungen der technischen Entscheidungen: [docs/architecture.md](docs/architecture.md)

## 3. Warum passt das zu Infrastructure as Code?

Jede einzelne AWS-Ressource in diesem Projekt existiert nur, weil sie in einer `.tf`-Datei beschrieben ist. Das bringt drei konkrete Vorteile, die wir in der Demo auch zeigen können:

**Reproduzierbarkeit:** `terraform apply` baut die identische Umgebung jederzeit neu auf – bei uns in unter 7 Minuten. Kein "bei mir hat es funktioniert", keine vergessenen Klicks.

**Versionierbarkeit:** Die Infrastruktur liegt in Git. Jede Änderung (z. B. eine neue Security-Group-Regel) ist ein Commit mit Diff, Review und Historie.

**Aufräumbarkeit:** `terraform destroy` entfernt alles rückstandslos. Ohne IaC müsste man jede Ressource einzeln in der Console suchen und löschen – und würde garantiert etwas vergessen (= Kosten).

## 4. Repository-Struktur

```text
group05/
├── README.md
├── .gitlab-ci.yml              # CI/CD Pipeline
├── app/                        # Dashboard Web-App (Node.js/Express)
│   ├── Dockerfile
│   ├── package.json
│   └── src/server.js
├── infra/
│   ├── bootstrap/ecr/          # Schritt 1: nur ECR (muss vor dem Image-Push existieren)
│   └── platform/               # Schritt 2: VPC, EC2, ALB, S3, IAM, CloudWatch
└── docs/
    ├── architecture.md         # Architektur + Begründung der Entscheidungen
    ├── screenshots/            # Nachweise für die Abgabe
    └── presentation-notes.md   # 5–10 Minuten Präsentationsleitfaden
```

**Warum zwei Terraform-Bereiche?** Das ECR Repository muss existieren, *bevor* die Pipeline das Docker-Image pushen kann. Und die Plattform (EC2 User Data) braucht wiederum die Image-URI. Deshalb: erst `bootstrap/ecr`, dann Image-Push, dann `platform` mit `-var="image_uri=..."`.

## 5. Voraussetzungen

- AWS Account mit einem IAM User (Access Key) für Terraform/Pipeline
- Terraform >= 1.5
- Docker
- AWS CLI v2 (`aws configure` lokal ausgeführt)
- GitLab-Projekt mit Runner (shared Runner reicht)

**Wichtig: AWS Credentials gehören niemals in den Code!** Lokal kommen sie aus `~/.aws/credentials`, in GitLab aus den CI/CD-Variablen (masked).

## 6. Lokales Deployment (Schritt für Schritt)

### Schritt 1: ECR erstellen

```bash
cd infra/bootstrap/ecr
terraform init
terraform validate
terraform plan
terraform apply
terraform output -raw ecr_repository_url
# z.B. 123456789012.dkr.ecr.eu-central-1.amazonaws.com/terraformers-dashboard
```

### Schritt 2: Docker-Image bauen und pushen

```bash
ECR_URL=$(terraform output -raw ecr_repository_url)

aws ecr get-login-password --region eu-central-1 \
  | docker login --username AWS --password-stdin $ECR_URL

cd ../../..
docker build -t terraformers-dashboard:v1 ./app
docker tag terraformers-dashboard:v1 $ECR_URL:v1
docker push $ECR_URL:v1
```

### Schritt 3: Plattform deployen

```bash
cd infra/platform
terraform init
terraform validate
terraform plan -var="image_uri=$ECR_URL:v1"
terraform apply -var="image_uri=$ECR_URL:v1"
```

Dauert ca. 3–5 Minuten. Danach brauchen die EC2-Instanzen noch 2–3 Minuten zum Booten (Docker-Installation, Image-Pull).

### Schritt 4: Demo öffnen

```bash
terraform output -raw alb_url
```

URL im Browser öffnen. Mehrfach aktualisieren → die Instance ID wechselt, weil der ALB die Anfragen auf beide Instanzen verteilt.

### Schritt 5: Smoke Test

```bash
curl $(terraform output -raw alb_url)/health
# {"status":"ok","service":"terraformers-dashboard","managed_by":"terraform"}
```

### Schritt 6: Aufräumen

```bash
terraform destroy -var="image_uri=$ECR_URL:v1"
cd ../bootstrap/ecr
terraform destroy
```

## 7. GitLab CI/CD

Die Pipeline hat sieben Stages:

```text
validate → bootstrap-ecr → build-image → plan-platform → apply-platform → smoke-test → destroy-platform
```

- `apply-platform` und `destroy-platform` sind **manuelle** Jobs – nichts wird unbeabsichtigt erstellt oder gelöscht.
- Das Image wird mit `$CI_COMMIT_SHORT_SHA` getaggt, nicht nur mit `latest`. So ist nachvollziehbar, welcher Commit deployed ist.
- Der Terraform State liegt im GitLab-managed Terraform State (http backend) – so teilen sich alle Pipeline-Jobs denselben State.

**Benötigte CI/CD-Variablen** (Settings → CI/CD → Variables, alle als *masked* markieren):

| Variable | Wert |
|---|---|
| `AWS_ACCESS_KEY_ID` | Access Key des IAM Users |
| `AWS_SECRET_ACCESS_KEY` | Secret Key des IAM Users |
| `AWS_DEFAULT_REGION` | `eu-central-1` |
| `AWS_ACCOUNT_ID` | optional, nur zur Anzeige |

**Fallback:** Falls der GitLab Runner nicht funktioniert, kann das komplette Deployment lokal durchgeführt werden (Abschnitt 6). Die Pipeline-Datei dokumentiert den Ablauf trotzdem vollständig – Screenshots der lokalen Ausführung dienen dann als Nachweis.

## 8. Wichtige Terraform Outputs

| Output | Bereich | Bedeutung |
|---|---|---|
| `ecr_repository_url` | bootstrap/ecr | Ziel für `docker push` |
| `alb_url` | platform | URL des Browser-Dashboards |
| `cloudwatch_dashboard_name` | platform | Name des Monitoring-Dashboards |
| `s3_config_bucket_name` | platform | Bucket mit der `config.json` |

## 9. Screenshots für die Abgabe

Diese Screenshots legen wir in `docs/screenshots/` ab:

1. GitLab Pipeline – alle Stages grün (Übersichtsseite)
2. Job-Log von `build-image` mit erfolgreichem `docker push`
3. Job-Log von `apply-platform` mit `Apply complete!`
4. Job-Log von `smoke-test` mit erfolgreichem Health Check
5. ECR Console – Repository mit Image und Commit-SHA-Tag
6. EC2 Console – zwei laufende Instanzen in zwei AZs
7. Target Group – zwei Targets im Status *healthy*
8. Browser-Dashboard – einmal pro Instance ID (zwei Screenshots, zeigt Load Balancing)
9. `curl .../health` Ausgabe im Terminal
10. S3 Console – Bucket mit `config.json`
11. CloudWatch Dashboard mit Metriken nach ein paar Refreshes
12. Terminal: `terraform destroy` mit `Destroy complete!`

## 10. Troubleshooting

**Targets werden nicht healthy:**
Meist braucht es einfach 2–3 Minuten (Docker-Installation + Image-Pull). Danach prüfen: Läuft der Container? (`/var/log/user-data.log` via EC2 Console → Instanz → Monitoring/Logs bzw. Serial Console). Stimmen Security Group (EC2 erlaubt 80 vom ALB), Target-Group-Port (80) und Health-Check-Pfad (`/health`)?

**EC2 kann Image nicht aus ECR pullen:**
IAM Role prüfen (ECR-Read-Rechte), Internetzugriff prüfen (Public Subnet + IGW + Route), und ob die `image_uri` exakt stimmt (inkl. Tag).

**`docker push` schlägt in der Pipeline fehl:**
Existiert das ECR Repository (lief `bootstrap-ecr`)? Sind die AWS-Variablen in GitLab gesetzt und nicht auf *protected* beschränkt, während der Branch unprotected ist?

**`terraform apply` schlägt mit Namenskonflikt fehl:**
Es existieren noch Ressourcen aus einem früheren Lauf mit anderem State. Alte Ressourcen in der Console löschen oder vorher sauber `terraform destroy` ausführen.

**Dashboard zeigt "Keine Config aus S3 geladen":**
`config.json` existiert im Bucket? IAM Policy erlaubt `s3:GetObject`? Log auf der Instanz prüfen: `/var/log/user-data.log`.

**Smoke Test schlägt fehl, obwohl das Dashboard funktioniert:**
Der Test läuft direkt nach dem Apply – die 30 Versuche à 10 Sekunden sollten reichen, sonst Job einfach mit *Retry* neu starten.

## 11. Kosten und Cleanup

Verwendet werden nur kleine Ressourcen: 2× t3.micro, ein ALB, S3 (wenige Bytes), ECR (ein kleines Image), CloudWatch Dashboard. Läuft die Demo nur wenige Stunden, bleiben die Kosten im Cent-Bereich (der ALB ist mit ~0,03 $/h der größte Posten).

**Wichtig:** Direkt nach der Präsentation aufräumen:

```bash
cd infra/platform
terraform destroy -var="image_uri=<ecr-url>:<tag>"

cd ../bootstrap/ecr
terraform destroy
```

Oder in GitLab den manuellen Job `destroy-platform` starten. Dank `force_destroy` (S3) und `force_delete` (ECR) läuft der Destroy auch mit vorhandenen Objekten/Images sauber durch.

## 12. Reflexion

**Was schwierig war:**
Das Henne-Ei-Problem zwischen ECR und der Plattform hat uns anfangs Kopfzerbrechen bereitet: Das Image muss existieren, bevor EC2 startet, aber ECR muss existieren, bevor das Image gepusht werden kann. Die Aufteilung in zwei Terraform-Bereiche hat das sauber gelöst. Ebenfalls tricky: Die Debugging-Schleife bei User Data ist langsam – jeder Fehler bedeutet Instanz neu erstellen und wieder 2–3 Minuten warten. Das Log unter `/var/log/user-data.log` war dabei unser wichtigstes Werkzeug. Und in der Terraform-Template-Datei mussten wir aufpassen, dass Shell-Variablen nicht mit der `${...}`-Syntax von Terraform kollidieren.

**Was wir gelernt haben:**
Wie viel implizites Wissen in "mal eben in der Console zusammenklicken" steckt – und wie viel davon Terraform explizit und nachvollziehbar macht. Wie IAM Roles, Instance Profiles und minimale Rechte zusammenspielen. Warum ein ALB zwei AZs braucht und wie Health Checks das Routing steuern. Und dass eine CI/CD-Pipeline mit manuellen Gates (apply/destroy) genau die richtige Balance zwischen Automatisierung und Kontrolle ist.

## 13. Team

| | Aufgaben |
|---|---|
| **Sodbilegt** | Terraform-Struktur, VPC/EC2/ALB/IAM, GitLab CI/CD, technische README, Demo-Test |
| **Tumennast** | Dashboard-UI, Architekturdiagramm, Screenshots, Präsentationsstruktur, Reflexion |
| **Gemeinsam** | Testing, Fehleranalyse, Präsentation, Repository-Pflege |
