# Team Terraform – Cloud Infografik Projekt

**Teammitglieder:** Sodbilegt Barsbold, Tumennast Tumurbaatar
**Thema:** Infrastructure as Code (IaC) mit Terraform
**Modul:** Cloud Computing – Projektarbeit Infografik

# Begleitdokument zur Infografik „Cloud Automation & Infrastructure as Code (IaC)"

**Kurs:** Cloud Computing · **Team:** Terraform · **Abgabe:** 17.Juli 2026

**Teammitglieder:** Tumenast Tumurbaatar, Sodbilegt Barsbold

---

## 1. Thema & Kurzbeschreibung der Infografik

Die Infografik erklärt, wie Cloud-Infrastruktur mittels Infrastructure as Code (IaC)
automatisiert, reproduzierbar und versioniert bereitgestellt wird. Sie beantwortet zwei
Leitfragen: (1) Wie wird Infrastruktur automatisiert bereitgestellt — deklarativer vs.
imperativer Ansatz, der vollständige Lebenszyklus (Write → Plan → Apply → Betrieb →
Destroy), Idempotenz, Versionierung, CI/CD-Integration und GitOps? (2) Welche Tools
kommen zum Einsatz?
Terraform dient als zentrales Beispiel (HCL, Provider, State-Management, plan/apply),
ergänzt um einen kompakten Vergleich mit AWS CloudFormation sowie eine Einordnung von
OpenTofu, Pulumi und Ansible. Die icon-gestützte Darstellung kombiniert ein
Workflow-Diagramm, ein kommentiertes HCL-Codebeispiel, belegte Nutzenaussagen mit
Adoptionsstatistiken und eine Quellenleiste (Icons: Lucide, ISC-Lizenz). Zielgruppe sind Informatik-Studierende mit Cloud-Grundkenntnissen sowie
Fachpublikum. Ziel ist die schnelle, fundierte Vermittlung eines komplexen DevOps-Themas
auf einer einzigen, visuell klar strukturierten Seite.

---

## 2. Aufgabe #1 — Was ist eine Infografik?

**Definition.** Eine Infografik ist eine visuelle Darstellung von Informationen, Daten oder Wissen, die darauf abzielt, komplexe Inhalte leicht verständlich und ansprechend zu präsentieren. Der Begriff setzt sich aus „Information“ und „Grafik“ zusammen und beschreibt das Ziel, Inhalte durch minimalen Texteinsatz und maximalen visuellem Fokus zu vermitteln. Infografiken werden häufig verwendet, um Daten zu visualisieren, Trends aufzuzeigen oder komplexe Zusammenhänge zu erklären. Sie finden Anwendung in nahezu allen Bereichen, von Bildung und Journalismus bis hin zu Marketing und Unternehmenskommunikation. Sie ermöglichen es dem Betrachter, Informationen schnell zu erfassen und zu verarbeiten, wodurch sie zu einem wertvollen Kommunikationsmittel geworden sind, insbesondere in der digitalen Welt.

**Abgrenzung.**

- *Poster:* Ein wissenschaftliches Poster ist meist textlastiger und dient als Hintergrund
  für eine mündliche Präsentation auf Tagungen; die Infografik ist stärker visuell
  verdichtet und funktioniert eigenständig.
- *Präsentation:* verläuft linear über mehrere Folien und wird vorgetragen; die Infografik
  fasst die Kernaussage auf einer Fläche zusammen, die „auf einen Blick" erfassbar ist.
- *Reine Datenvisualisierung:* zeigt primär Daten (z. B. ein einzelnes Diagramm) zur
  Exploration/Analyse; eine Infografik bettet Datenvisualisierungen in eine erklärende,
  narrative Struktur ein und ergänzt Kontext und Text. Eine Datenvisualisierung kann Teil
  einer Infografik sein, aber nicht umgekehrt.

**Wissenschaftliche Merkmale.** Eine Infografik gilt als „wissenschaftlich", wenn sie
(a) datenbasierte, korrekte und langlebige Aussagen trifft, (b) ihre Quellen direkt auf
der Grafik nennt (Nachvollziehbarkeit zu den Grunddaten), (c) ein ausgewogenes
Text-Bild-Verhältnis wahrt und (d) auf handwerkliche Korrektheit achtet (keine verzerrten
Diagramme). Quellen und Daten sind das Fundament der Glaubwürdigkeit.

**Ziel in Informatik/Cloud Computing.** In der Informatik eignen sich Infografiken, um
abstrakte oder prozessuale Konzepte (Workflows, Architekturen, Tool-Vergleiche) greifbar
zu machen. Sie sind das geeignete Medium, wenn ein komplexer Ablauf schnell überblickt,
verglichen oder eingeordnet werden soll — etwa der Provisioning-Workflow von IaC — und
weniger geeignet für vollständige, tiefe technische Referenzen.

*Quellen zu Aufgabe #1:* Study.com, „What is an Infographic?"; MIK Group Glossar,
„Was sind Infografiken"; KTDRR, „Elements of an Infographic or Data Visualization".

---

## 3. Aufgabe #2 — Auswahl & Begründung der Software

**Infrage kommende Tools (Kurzvergleich).**

- *Canva:* große Vorlagenbibliothek, einfache Bedienung, Echtzeit-Kollaboration,
  Export PNG/PDF in Custom-Maßen, kostenlose Education-Lizenz.
- *Figma:* höchste Designfreiheit/Pixelkontrolle, starke Kollaboration, steilere Lernkurve.
- *Piktochart:* auf Infografiken spezialisiert, gute Vorlagen; freie Version eingeschränkt.
- *Miro:* Whiteboard/Diagramme, weniger für druckreife Infografiken.
- *PowerPoint:* verfügbar/vertraut, aber begrenzte Designfreiheit für Infografiken.
- *Tableau:* stark bei interaktiver Datenvisualisierung, kein Infografik-Layout-Tool.

**Begründung der Wahl.** Wir wählen **Canva**. Es ist über die
kostenlose Education-Lizenz für Studierende gratis nutzbar. Echtzeit-Kollaboration
erlaubt gleichzeitiges Arbeiten von 2–3 Personen mit Kommentaren. Der Export liefert
PNG und PDF in frei definierbaren Maßen, sodass exakt 1500 × 2000 px erreichbar sind.
Die große Vorlagen- und Icon-Bibliothek beschleunigt ein professionelles Layout.
Grundlegende Datenvisualisierung (Diagramme) ist integriert. (6) Die flache Lernkurve
passt zum knappen Projektzeitrahmen. Gegenüber Figma sparen wir Einarbeitungszeit,
gegenüber Piktochart gewinnen wir Flexibilität. Für Code-Blöcke setzen wir eine
Monospace-Schrift und ein Codebild ein. Farbschema und Kontraste lassen sich exakt
über Hex-Werte steuern. Damit erfüllt Canva alle Kriterien: Kollaboration, Export,
Vorlagen, Datenintegration, Designfreiheit und Kosten.

**Erwartete Herausforderungen.** Präzises Ausrichten/Abstände können in Canva fummelig
sein; die freie Version hat Limits bei Uploads/Assets; Syntax-Highlighting für Code muss
manuell oder als Bild gelöst werden; versehentliche Layout-Verschiebungen erfordern die
Versionshistorie; einheitliche Typografie/Farben müssen im Team diszipliniert gehalten
werden.

**Organisation der Teamarbeit.**

- *Tumennast — Recherche & Inhalt:* recherchiert Quellen (HashiCorp-Doku, AWS-Whitepaper,
  IEEE/ACM-Paper), verfasst Kerntexte, sichert Zitate/Statistiken.
- *Tumennast  — Grafik/Design:* setzt Layout, Farbschema, Workflow-Diagramm und Codeblock
  um, achtet auf visuelle Hierarchie und Lesbarkeit (Kontrast ≥ 4,5:1).
- *Tumennast — Text/Präsentation & QA:* redigiert Texte, erstellt Sprechernotizen,
  koordiniert Feedback, prüft Quellen und Konsistenz.

**GitLab-Workflow.** Repository mit `README.md`, Ordner `/assets` (Exporte) und `/notes`.
Arbeit in Feature-Branches (z. B. `feature/workflow-diagramm`), Änderungen über
**Merge Requests** mit mindestens einem Review; `main` ist geschützt (nur via MR).
Issues bilden Aufgaben ab; die Historie dient als Audit-Trail.

---

## 4. Verwendete Quellen

1. Bissantz – **Was ist eine Infografik?**  
   https://www.bissantz.de/lexikon/was-ist-eine-infografik/

2. HashiCorp Developer – **Overview of the Core Terraform Workflow**  
   https://developer.hashicorp.com/terraform/intro/core-workflow

3. HashiCorp Developer – **Backend Type: s3**  
   https://developer.hashicorp.com/terraform/language/backend/s3

4. Amazon Web Services – **What is Infrastructure as Code?**  
   https://aws.amazon.com/what-is/iac/

5. AWS Prescriptive Guidance – **Using Terraform as an Infrastructure as Code Tool for AWS**  
   https://docs.aws.amazon.com/prescriptive-guidance/latest/choose-iac-tool/terraform.html

6. Artac, M.; Borovsak, T.; Di Nitto, E.; Guerriero, M.; Tamburri, D. A. (2017).  
   **DevOps: Introducing Infrastructure-as-Code.**  
   2017 IEEE/ACM 39th International Conference on Software Engineering Companion (ICSE-C).  
   DOI: https://doi.org/10.1109/ICSE-C.2017.162

7. Rahman, A.; Mahdavi-Hezaveh, R.; Williams, L. (2019).  
   **A Systematic Mapping Study of Infrastructure as Code Research.**  
   Information and Software Technology, Volume 108.  
   DOI: https://doi.org/10.1016/j.infsof.2018.12.006

8. Cloud Native Computing Foundation (CNCF) – **Annual Survey Reports**  
   https://www.cncf.io/reports/cncf-annual-survey-2024/

---

## 5. Aufgabenverteilung im Team

| Rolle | Verantwortlich |
|---|---|
| Recherche & wissenschaftliche Quellen | Sodbilegt Basbold & Tumennast Tumurbaatar|
| Grafische Umsetzung der Infografik | Tumennast Tumurbaatar |
| Begleittext & Präsentation |  Sodbilegt Basbold & Tumennast Tumurbaatar (gemeinsam) |
| GitLab-Workflow & Repository-Pflege | Tumennast Tumurbaatar |
---

## 6. Kurze Reflexion

**Was war herausfordernd?** Die größte Herausforderung war die Reduktion: ein komplexes,
mehrschichtiges Thema (deklarativer Workflow, State, Idempotenz, GitOps, Tool-Vergleich)
auf eine einzige, „auf einen Blick" lesbare Seite zu verdichten, ohne fachliche Korrektheit
zu verlieren. Ebenso anspruchsvoll waren das ausgewogene Text-Bild-Verhältnis und die
lesbare Darstellung von HCL-Code innerhalb eines Grafik-Layouts.

**Was haben wir über Cloud Computing gelernt?** Moderne Cloud-Infrastruktur wird nicht
mehr manuell „geklickt", sondern als Code beschrieben, versioniert und automatisiert
bereitgestellt. Besonders eingeprägt haben sich der deklarative Zielzustands-Ansatz, die
Rolle des State bei der Drift-Erkennung, das Prinzip der Idempotenz sowie die Einbettung
in GitOps/CI/CD. Der Vergleich Terraform vs. CloudFormation hat den Trade-off zwischen
Multi-Cloud-Flexibilität und tiefer Anbieter-Integration verdeutlicht.


